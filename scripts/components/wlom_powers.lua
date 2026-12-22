local DRIFT_SCAN_INTERVAL = 0.25
local DRIFT_HOVER_Y = 0.55
local EXORCISM_TAGS = {
    "shadow",
    "shadowcreature",
    "ghost",
    "nightmarecreature",
}

local function HasAnyTag(target, tags)
    for _, tag in ipairs(tags) do
        if target:HasTag(tag) then
            return true
        end
    end
    return false
end

local function ClearExorcismStun(target)
    if target == nil or not target:IsValid() then
        return
    end
    if target._wlom_stun_task ~= nil then
        target._wlom_stun_task:Cancel()
        target._wlom_stun_task = nil
    end
    if target._wlom_stun_cleanup ~= nil then
        target:RemoveEventCallback("death", target._wlom_stun_cleanup)
        target:RemoveEventCallback("onremove", target._wlom_stun_cleanup)
        target._wlom_stun_cleanup = nil
    end
    if target.AnimState ~= nil and target._wlom_stun_prev_mult ~= nil then
        target.AnimState:SetAddColour(0, 0, 0, 0)
        target.AnimState:SetMultColour(unpack(target._wlom_stun_prev_mult))
        target._wlom_stun_prev_mult = nil
    end
    if target.components.health == nil or not target.components.health:IsDead() then
        target:RestartBrain()
    end
end

local function IsPlayerFollower(target)
    if target.components.follower == nil then
        return false
    end
    local leader = target.components.follower:GetLeader()
    return leader ~= nil and leader:HasTag("player")
end

local function CanDriftPickup(inv, item)
    if inv == nil or item == nil or not item:IsValid() then
        return false
    end
    if not inv:Has(item.prefab, 1) then
        return false
    end
    if inv.CanAcceptCount ~= nil then
        return inv:CanAcceptCount(item, 1) > 0
    end
    return not inv:IsFull()
end

local function IsItemBurning(item)
    if item:HasTag("fire") or item:HasTag("smolder") then
        return true
    end
    if item.components.burnable ~= nil then
        return item.components.burnable:IsBurning() or item.components.burnable:IsSmoldering()
    end
    return false
end

local function ApplyDriftTint(item, entry)
    if item == nil or not item:IsValid() or item.AnimState == nil then
        return
    end
    if entry.prev_mult == nil then
        local r, g, b, a = item.AnimState:GetMultColour()
        entry.prev_mult = { r or 1, g or 1, b or 1, a or 1 }
    end
    local a = entry.prev_mult[4] or 1
    item.AnimState:SetMultColour(0.75, 0.45, 0.95, a)
    item.AnimState:SetAddColour(0.26, 0.07, 0.44, 0)
end

local function RestoreDriftTint(item, entry)
    if item == nil or not item:IsValid() or item.AnimState == nil then
        return
    end
    item.AnimState:SetAddColour(0, 0, 0, 0)
    if entry ~= nil and entry.prev_mult ~= nil then
        item.AnimState:SetMultColour(unpack(entry.prev_mult))
    else
        item.AnimState:SetMultColour(1, 1, 1, 1)
    end
end

local function ReleaseDriftItem(item, entry)
    RestoreDriftTint(item, entry)
    if item == nil or not item:IsValid() or item:IsInLimbo() then
        return
    end
    if item.components.inventoryitem ~= nil and item.components.inventoryitem:IsHeld() then
        return
    end
    local ix, _, iz = item.Transform:GetWorldPosition()
    if item.Physics ~= nil then
        item.Physics:SetActive(true)
        item.Physics:Teleport(ix, 0, iz)
    else
        item.Transform:SetPosition(ix, 0, iz)
    end
end

local function ClearMentalFX(target)
    if target == nil or not target:IsValid() then
        return
    end
    if target._wlom_mental_task ~= nil then
        target._wlom_mental_task:Cancel()
        target._wlom_mental_task = nil
    end
    if target._wlom_mental_flee_task ~= nil then
        target._wlom_mental_flee_task:Cancel()
        target._wlom_mental_flee_task = nil
    end
    if target.AnimState ~= nil and target._wlom_mental_prev_mult ~= nil then
        target.AnimState:SetAddColour(0, 0, 0, 0)
        target.AnimState:SetMultColour(unpack(target._wlom_mental_prev_mult))
        target._wlom_mental_prev_mult = nil
    end
    if target._wlom_mental_cleanup ~= nil then
        target:RemoveEventCallback("death", target._wlom_mental_cleanup)
        target:RemoveEventCallback("onremove", target._wlom_mental_cleanup)
        target._wlom_mental_cleanup = nil
    end
end

local WlomPowers = Class(function(self, inst)
    self.inst = inst
    self.active_power = (TUNING.WLOM_POWERS and TUNING.WLOM_POWERS.NONE) or 0
    self.drift_active = false
    self.drift_scan_task = nil
    self.drift_move_task = nil
    self._drift_targets = {}
    self._last_drift_empowered = nil
end)

function WlomPowers:GetEmpoweredStaff()
    if WLOM_TELESTAFF ~= nil and WLOM_TELESTAFF.HasEmpoweredStaff ~= nil then
        return WLOM_TELESTAFF.HasEmpoweredStaff(self.inst)
    end
    return nil
end

-- ==========================================
-- PODER ACTIVO (Menú Radial)
-- ==========================================
function WlomPowers:SetActivePower(power_id)
    local POWERS = TUNING.WLOM_POWERS or {
        NONE = 0,
        TELEKINESIS = 1,
        SHIELD = 2,
        SLOW = 3,
        MENTAL = 4,
        PACIFY = 5,
    }
    if type(power_id) ~= "number" or power_id < POWERS.NONE or power_id > POWERS.PACIFY then
        return
    end

    self.active_power = power_id

    if self.inst._net_active_power ~= nil then
        self.inst._net_active_power:set(power_id)
    end
end

function WlomPowers:GetActivePower()
    return self.active_power
end

-- ==========================================
-- ATAQUE MENTAL (Pánico en cadena)
-- ==========================================
function WlomPowers:IsValidMentalTarget(target)
    if target == nil or not target:IsValid() or target == self.inst or target:IsInLimbo() then
        return false
    end
    if target:HasTag("player") or target:HasTag("playerghost") or target:HasTag("companion")
        or target:HasTag("shadowminion") or target:HasTag("wall") or target:HasTag("epic")
    then
        return false
    end
    if IsPlayerFollower(target) then
        return false
    end
    if target.components.combat == nil or target.components.locomotor == nil then
        return false
    end
    if target.components.health ~= nil and target.components.health:IsDead() then
        return false
    end
    return true
end

function WlomPowers:ApplyPanic(target, duration)
    if target == nil or not target:IsValid() then
        return
    end

    if target._wlom_mental_task ~= nil then
        target._wlom_mental_task:Cancel()
        target._wlom_mental_task = nil
    end
    if target._wlom_mental_flee_task ~= nil then
        target._wlom_mental_flee_task:Cancel()
        target._wlom_mental_flee_task = nil
    end

    if target.components.combat ~= nil then
        target.components.combat:DropTarget()
    end

    if target.components.hauntable ~= nil then
        target.components.hauntable:Panic(duration)
    else
        target._wlom_mental_flee_task = target:DoPeriodicTask(0.25, function(ent)
            if not ent:IsValid() or ent.components.locomotor == nil
                or (ent.components.health ~= nil and ent.components.health:IsDead())
            then
                ClearMentalFX(ent)
                return
            end
            if self.inst:IsValid() then
                local px, _, pz = self.inst.Transform:GetWorldPosition()
                local ex, _, ez = ent.Transform:GetWorldPosition()
                local angle = math.atan2(ez - pz, ex - px) * RADIANS
                ent.components.locomotor:RunInDirection(angle)
            end
        end)
    end

    if target.AnimState ~= nil then
        if target._wlom_mental_prev_mult == nil then
            local r, g, b, a = target.AnimState:GetMultColour()
            target._wlom_mental_prev_mult = { r or 1, g or 1, b or 1, a or 1 }
        end
        local a = target._wlom_mental_prev_mult[4] or 1
        target.AnimState:SetMultColour(0.75, 0.35, 0.90, a)
        target.AnimState:SetAddColour(0.28, 0.06, 0.36, 0)
    end

    local fx = SpawnPrefab("statue_transition_2")
    if fx ~= nil then
        local x, y, z = target.Transform:GetWorldPosition()
        fx.Transform:SetPosition(x, y, z)
    end

    if target._wlom_mental_cleanup == nil then
        target._wlom_mental_cleanup = function()
            ClearMentalFX(target)
        end
        target:ListenForEvent("death", target._wlom_mental_cleanup)
        target:ListenForEvent("onremove", target._wlom_mental_cleanup)
    end

    target._wlom_mental_task = target:DoTaskInTime(duration, function(ent)
        ClearMentalFX(ent)
    end)
end

function WlomPowers:CastMentalAttack(target)
    if not self:IsValidMentalTarget(target) then
        return false, "CANT_AFFECT"
    end

    if self.inst.components.timer ~= nil and self.inst.components.timer:TimerExists("wlom_mental_cd") then
        return false, "ON_COOLDOWN"
    end

    local staff = self:GetEmpoweredStaff()
    local buffs = (staff ~= nil and WLOM_TELESTAFF ~= nil and WLOM_TELESTAFF.MENTAL_BUFFS) or nil

    local cost_mult = (buffs ~= nil and buffs.cost_mult) or 1.0
    local range = (TUNING.WLOM_MENTAL_RANGE or 12) * ((buffs ~= nil and buffs.range_mult) or 1.0)
    local spread_radius = (TUNING.WLOM_MENTAL_SPREAD_RADIUS or 7) * ((buffs ~= nil and buffs.spread_radius_mult) or 1.0)
    local duration = (TUNING.WLOM_MENTAL_DURATION or 6) * ((buffs ~= nil and buffs.duration_mult) or 1.0)
    local main_cost = math.ceil((TUNING.WLOM_MENTAL_SANITY_COST or 15) * cost_mult)
    local spread_cost = math.ceil((TUNING.WLOM_MENTAL_SPREAD_COST or 5) * cost_mult)
    local min_sanity = TUNING.WLOM_MENTAL_MIN_SANITY or 20

    local px, _, pz = self.inst.Transform:GetWorldPosition()
    local tx, _, tz = target.Transform:GetWorldPosition()
    local dx, dz = tx - px, tz - pz
    if (dx * dx + dz * dz) > (range * range) then
        return false, "TOO_FAR"
    end

    local sanity = self.inst.components.sanity
    if sanity == nil or sanity.current < min_sanity or sanity.current < main_cost then
        return false, "NO_SANITY"
    end

    sanity:DoDelta(-main_cost)
    self:ApplyPanic(target, duration)
    local affected = 1

    local candidates = {}
    local nearby = TheSim:FindEntities(
        tx, 0, tz, spread_radius,
        { "_combat" },
        { "INLIMBO", "playerghost", "companion", "wall", "epic" }
    )
    for _, ent in ipairs(nearby) do
        if ent ~= target and self:IsValidMentalTarget(ent) then
            local ex, _, ez = ent.Transform:GetWorldPosition()
            local dsq = (ex - tx) * (ex - tx) + (ez - tz) * (ez - tz)
            table.insert(candidates, { ent = ent, dsq = dsq })
        end
    end
    table.sort(candidates, function(a, b) return a.dsq < b.dsq end)

    for _, entry in ipairs(candidates) do
        if sanity.current < spread_cost then
            break
        end
        sanity:DoDelta(-spread_cost)
        self:ApplyPanic(entry.ent, duration)
        affected = affected + 1
    end

    if staff ~= nil and buffs ~= nil and buffs.staff_drain ~= nil and buffs.staff_drain > 0 then
        WLOM_TELESTAFF.DrainForTelekinesis(staff, buffs.staff_drain)
    end

    if self.inst.components.timer ~= nil then
        self.inst.components.timer:StartTimer("wlom_mental_cd", TUNING.WLOM_MENTAL_COOLDOWN or 8)
    end

    if self.inst.SoundEmitter ~= nil then
        self.inst.SoundEmitter:PlaySound("dontstarve/sanity/creature1/taunt", nil, 0.55)
    end

    return true, affected
end

-- ==========================================
-- EXORCIZACIÓN (Sombras terrestres perseguidoras)
-- ==========================================
function WlomPowers:IsValidExorcismTarget(target)
    if target == nil or not target:IsValid() or target == self.inst or target:IsInLimbo() then
        return false
    end
    if target:HasTag("player") or target:HasTag("playerghost") or target:HasTag("companion")
        or target:HasTag("shadowminion") or target:HasTag("wall") or IsPlayerFollower(target)
    then
        return false
    end
    if target.components.health == nil or target.components.health:IsDead() then
        return false
    end
    if target.components.combat == nil then
        return false
    end
    return HasAnyTag(target, EXORCISM_TAGS)
end

function WlomPowers:ApplyExorcismStun(target, duration)
    if target == nil or not target:IsValid() or target.components.health == nil or target.components.health:IsDead() then
        return
    end

    if target._wlom_stun_task ~= nil then
        target._wlom_stun_task:Cancel()
        target._wlom_stun_task = nil
    end

    target:StopBrain()
    if target.components.combat ~= nil then
        target.components.combat:DropTarget()
    end
    if target.components.locomotor ~= nil then
        target.components.locomotor:Stop()
    end
    if target.sg ~= nil and target.sg:HasState("idle") then
        target.sg:GoToState("idle")
    end

    if target.AnimState ~= nil then
        if target._wlom_stun_prev_mult == nil then
            local r, g, b, a = target.AnimState:GetMultColour()
            target._wlom_stun_prev_mult = { r or 1, g or 1, b or 1, a or 1 }
        end
        local a = target._wlom_stun_prev_mult[4] or 1
        target.AnimState:SetMultColour(0.85, 0.40, 1.0, a)
        target.AnimState:SetAddColour(0.38, 0.08, 0.55, 0)
    end

    if target._wlom_stun_cleanup == nil then
        target._wlom_stun_cleanup = function()
            ClearExorcismStun(target)
        end
        target:ListenForEvent("death", target._wlom_stun_cleanup)
        target:ListenForEvent("onremove", target._wlom_stun_cleanup)
    end

    target._wlom_stun_task = target:DoTaskInTime(duration, function(ent)
        ClearExorcismStun(ent)
    end)
end

function WlomPowers:SpawnExorcismWave(target, damage, stun_duration)
    local wx, _, wz = self.inst.Transform:GetWorldPosition()
    local speed = TUNING.WLOM_EXORCISM_WAVE_SPEED or 14
    local fx_accum = 0
    local elapsed = 0
    local max_time = 3.5

    local wave_task
    wave_task = self.inst:DoPeriodicTask(FRAMES, function()
        elapsed = elapsed + FRAMES
        if elapsed >= max_time
            or not self.inst:IsValid()
            or target == nil
            or not target:IsValid()
            or target:IsInLimbo()
            or (target.components.health ~= nil and target.components.health:IsDead())
        then
            if wave_task ~= nil then
                wave_task:Cancel()
                wave_task = nil
            end
            return
        end

        local tx, _, tz = target.Transform:GetWorldPosition()
        local dx, dz = tx - wx, tz - wz
        local dist_sq = dx * dx + dz * dz

        -- Impacto: 200 de daño (da recompensa de cordura al matar sombras) + stun
        if dist_sq <= (1.25 * 1.25) then
            if wave_task ~= nil then
                wave_task:Cancel()
                wave_task = nil
            end

            local hit_fx = SpawnPrefab("shadow_despawn")
            if hit_fx ~= nil then
                hit_fx.Transform:SetPosition(tx, 0, tz)
            end
            if target.SoundEmitter ~= nil then
                target.SoundEmitter:PlaySound("dontstarve/sanity/creature1/die", nil, 0.6)
            end

            if target.components.combat ~= nil then
                target.components.combat:GetAttacked(self.inst, damage)
            elseif target.components.health ~= nil then
                target.components.health:DoDelta(-damage, false, "wlom_exorcism", nil, self.inst)
            end

            if target:IsValid() and target.components.health ~= nil and not target.components.health:IsDead() then
                self:ApplyExorcismStun(target, stun_duration)
            end
            return
        end

        local dist = math.sqrt(dist_sq)
        local step = math.min(dist, speed * FRAMES)
        wx = wx + (dx / dist) * step
        wz = wz + (dz / dist) * step

        fx_accum = fx_accum + FRAMES
        if fx_accum >= 0.09 then
            fx_accum = 0
            local trail = SpawnPrefab("statue_transition_2")
            if trail ~= nil then
                trail.Transform:SetPosition(wx, 0, wz)
            end
        end
    end)
end

function WlomPowers:CastExorcism()
    if self.inst.components.timer ~= nil and self.inst.components.timer:TimerExists("wlom_exorcism_cd") then
        return false, "ON_COOLDOWN"
    end

    local staff = self:GetEmpoweredStaff()
    local buffs = (staff ~= nil and WLOM_TELESTAFF ~= nil and WLOM_TELESTAFF.EXORCISM_BUFFS) or nil

    local sanity_cost = math.ceil((TUNING.WLOM_EXORCISM_SANITY_COST or 25) * ((buffs ~= nil and buffs.cost_mult) or 1.0))
    local min_sanity = TUNING.WLOM_EXORCISM_MIN_SANITY or 25
    local darkness_cost = TUNING.WLOM_EXORCISM_DARKNESS_COST or 5
    local radius = (TUNING.WLOM_EXORCISM_RADIUS or 16) * ((buffs ~= nil and buffs.radius_mult) or 1.0)
    local max_targets = TUNING.WLOM_EXORCISM_MAX_TARGETS or 3
    local damage = (TUNING.WLOM_EXORCISM_DAMAGE or 200) * ((buffs ~= nil and buffs.damage_mult) or 1.0)
    local stun_duration = (TUNING.WLOM_EXORCISM_STUN_DURATION or 2.5) * ((buffs ~= nil and buffs.stun_mult) or 1.0)

    local sanity = self.inst.components.sanity
    if sanity == nil or sanity.current < min_sanity or sanity.current < sanity_cost then
        return false, "NO_SANITY"
    end

    local inv = self.inst.components.inventory
    if inv == nil or not inv:Has("wlom_darkness", darkness_cost) then
        return false, "NO_DARKNESS"
    end

    local px, _, pz = self.inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(
        px, 0, pz, radius,
        { "_combat" },
        { "INLIMBO", "playerghost", "companion", "wall" }
    )

    local candidates = {}
    for _, ent in ipairs(ents) do
        if self:IsValidExorcismTarget(ent) then
            local ex, _, ez = ent.Transform:GetWorldPosition()
            local dsq = (ex - px) * (ex - px) + (ez - pz) * (ez - pz)
            table.insert(candidates, { ent = ent, dsq = dsq })
        end
    end

    if #candidates == 0 then
        return false, "NO_TARGETS"
    end

    table.sort(candidates, function(a, b) return a.dsq < b.dsq end)

    -- Consumir recursos solo cuando hay objetivos válidos
    sanity:DoDelta(-sanity_cost)
    inv:ConsumeByName("wlom_darkness", darkness_cost)

    if staff ~= nil and buffs ~= nil and buffs.staff_drain ~= nil and buffs.staff_drain > 0 then
        WLOM_TELESTAFF.DrainForTelekinesis(staff, buffs.staff_drain)
    end

    if self.inst.components.timer ~= nil then
        self.inst.components.timer:StartTimer("wlom_exorcism_cd", TUNING.WLOM_EXORCISM_COOLDOWN or 12)
    end

    if self.inst.SoundEmitter ~= nil then
        self.inst.SoundEmitter:PlaySound("dontstarve/common/staff_star_create", nil, 0.55)
    end

    local count = math.min(#candidates, max_targets)
    for i = 1, count do
        self:SpawnExorcismWave(candidates[i].ent, damage, stun_duration)
    end

    return true, count
end

-- ==========================================
-- PACIFICAR (Dormir objetivo y quitar aggro)
-- ==========================================
function WlomPowers:IsValidPacifyTarget(target)
    if target == nil or not target:IsValid() or target == self.inst or target:IsInLimbo() then
        return false
    end
    if target:HasTag("player") or target:HasTag("playerghost") or target:HasTag("companion")
        or target:HasTag("shadowminion") or target:HasTag("wall") or IsPlayerFollower(target)
    then
        return false
    end
    if target.components.health ~= nil and target.components.health:IsDead() then
        return false
    end
    return target.components.sleeper ~= nil
end

function WlomPowers:CastPacify(target)
    if not self:IsValidPacifyTarget(target) then
        return false, "CANT_SLEEP"
    end

    if self.inst.components.timer ~= nil and self.inst.components.timer:TimerExists("wlom_pacify_cd") then
        return false, "ON_COOLDOWN"
    end

    local staff = self:GetEmpoweredStaff()
    local buffs = (staff ~= nil and WLOM_TELESTAFF ~= nil and WLOM_TELESTAFF.PACIFY_BUFFS) or nil

    local sanity_cost = math.ceil((TUNING.WLOM_PACIFY_SANITY_COST or 20) * ((buffs ~= nil and buffs.cost_mult) or 1.0))
    local min_sanity = TUNING.WLOM_PACIFY_MIN_SANITY or 20
    local range = (TUNING.WLOM_PACIFY_RANGE or 12) * ((buffs ~= nil and buffs.range_mult) or 1.0)
    local duration = (TUNING.WLOM_PACIFY_DURATION or 12) * ((buffs ~= nil and buffs.duration_mult) or 1.0)

    local px, _, pz = self.inst.Transform:GetWorldPosition()
    local tx, _, tz = target.Transform:GetWorldPosition()
    if ((tx - px) * (tx - px) + (tz - pz) * (tz - pz)) > (range * range) then
        return false, "TOO_FAR"
    end

    local sanity = self.inst.components.sanity
    if sanity == nil or sanity.current < min_sanity or sanity.current < sanity_cost then
        return false, "NO_SANITY"
    end

    sanity:DoDelta(-sanity_cost)

    if staff ~= nil and buffs ~= nil and buffs.staff_drain ~= nil and buffs.staff_drain > 0 then
        WLOM_TELESTAFF.DrainForTelekinesis(staff, buffs.staff_drain)
    end

    if self.inst.components.timer ~= nil then
        self.inst.components.timer:StartTimer("wlom_pacify_cd", TUNING.WLOM_PACIFY_COOLDOWN or 10)
    end

    if target.components.combat ~= nil then
        target.components.combat:DropTarget()
    end

    target.components.sleeper:AddSleepiness(10, duration)

    local fx = SpawnPrefab("statue_transition_2")
    if fx ~= nil then
        fx.Transform:SetPosition(tx, 0, tz)
    end

    if self.inst.SoundEmitter ~= nil then
        self.inst.SoundEmitter:PlaySound("dontstarve/common/together/moonbase/beam_start", nil, 0.35)
    end

    return true
end

-- ==========================================
-- DERIVA (Atracción automática + tinte morado)
-- ==========================================
function WlomPowers:UpdateDriftUpkeep(empowered)
    if self._last_drift_empowered == empowered then
        return
    end
    self._last_drift_empowered = empowered

    local sanity = self.inst.components.sanity
    if sanity ~= nil and sanity.externalmodifiers ~= nil then
        local buffs = (empowered and WLOM_TELESTAFF ~= nil and WLOM_TELESTAFF.DRIFT_BUFFS) or nil
        local upkeep = (TUNING.WLOM_DRIFT_UPKEEP or (10 / 60)) * ((buffs ~= nil and buffs.upkeep_mult) or 1.0)
        sanity.externalmodifiers:SetModifier(self.inst, -upkeep, "wlom_drift_upkeep")
    end
end

function WlomPowers:IsEligibleDriftItem(item, inv, tk_target)
    if item == nil or not item:IsValid() or item:IsInLimbo() then
        return false
    end
    if item == tk_target then
        return false
    end
    local invitem = item.components.inventoryitem
    if invitem == nil or not invitem.canbepickedup or invitem:IsHeld() then
        return false
    end
    if item:HasTag("heavy") or item.components.trap ~= nil or item.components.mine ~= nil then
        return false
    end
    if IsItemBurning(item) then
        return false
    end
    return CanDriftPickup(inv, item)
end

function WlomPowers:ScanDriftItems()
    if not self.drift_active or self.inst:HasTag("playerghost") then
        self:StopDrift()
        return
    end

    local sanity = self.inst.components.sanity
    local min_pct = TUNING.WLOM_DRIFT_MIN_SANITY_PCT or 0.15
    if sanity == nil or sanity:GetPercent() < min_pct then
        self:StopDrift()
        return
    end

    local staff = self:GetEmpoweredStaff()
    local empowered = (staff ~= nil)
    self:UpdateDriftUpkeep(empowered)

    local buffs = (empowered and WLOM_TELESTAFF ~= nil and WLOM_TELESTAFF.DRIFT_BUFFS) or nil
    local radius = (TUNING.WLOM_DRIFT_RADIUS or 10) * ((buffs ~= nil and buffs.radius_mult) or 1.0)
    local radius_sq = radius * radius

    local inv = self.inst.components.inventory
    local tk = self.inst.components.wlom_telekinesis
    local tk_target = (tk ~= nil and tk:IsActive()) and tk.target or nil
    local px, _, pz = self.inst.Transform:GetWorldPosition()

    for item, entry in pairs(self._drift_targets) do
        local keep = self:IsEligibleDriftItem(item, inv, tk_target)
        if keep then
            local ix, _, iz = item.Transform:GetWorldPosition()
            local dx, dz = ix - px, iz - pz
            keep = (dx * dx + dz * dz) <= (radius_sq * 1.15)
        end
        if not keep then
            self._drift_targets[item] = nil
            ReleaseDriftItem(item, entry)
        end
    end

    local ents = TheSim:FindEntities(
        px, 0, pz, radius,
        { "_inventoryitem" },
        { "INLIMBO", "NOCLICK", "FX", "heavy", "fire", "smolder" }
    )
    for _, item in ipairs(ents) do
        if self._drift_targets[item] == nil and self:IsEligibleDriftItem(item, inv, tk_target) then
            local entry = {}
            self._drift_targets[item] = entry
            ApplyDriftTint(item, entry)
            if item.Physics ~= nil then
                item.Physics:Stop()
                item.Physics:SetActive(false)
            end
        end
    end
end

function WlomPowers:UpdateDriftPull(dt)
    if not self.drift_active or next(self._drift_targets) == nil then
        return
    end

    local staff = self:GetEmpoweredStaff()
    local empowered = (staff ~= nil)
    local buffs = (empowered and WLOM_TELESTAFF ~= nil and WLOM_TELESTAFF.DRIFT_BUFFS) or nil
    local pull_speed = (TUNING.WLOM_DRIFT_PULL_SPEED or 14) * ((buffs ~= nil and buffs.pull_speed_mult) or 1.0)
    local pickup_dist = TUNING.WLOM_DRIFT_PICKUP_DIST or 1.3
    local pickup_dist_sq = pickup_dist * pickup_dist

    local inv = self.inst.components.inventory
    local tk = self.inst.components.wlom_telekinesis
    local tk_target = (tk ~= nil and tk:IsActive()) and tk.target or nil
    local px, _, pz = self.inst.Transform:GetWorldPosition()

    local pulled_any = false
    for item, entry in pairs(self._drift_targets) do
        if not self:IsEligibleDriftItem(item, inv, tk_target) then
            self._drift_targets[item] = nil
            ReleaseDriftItem(item, entry)
        else
            local ix, _, iz = item.Transform:GetWorldPosition()
            local dx, dz = px - ix, pz - iz
            local dist_sq = dx * dx + dz * dz

            if dist_sq <= pickup_dist_sq then
                self._drift_targets[item] = nil
                RestoreDriftTint(item, entry)
                if item.Physics ~= nil then
                    item.Physics:SetActive(true)
                end
                if inv ~= nil then
                    local ok = inv:GiveItem(item, nil, Vector3(ix, 0, iz))
                    if not ok then
                        ReleaseDriftItem(item, entry)
                    end
                else
                    ReleaseDriftItem(item, entry)
                end
            else
                local dist = math.sqrt(dist_sq)
                local step = math.min(dist, pull_speed * dt)
                local nx = ix + (dx / dist) * step
                local nz = iz + (dz / dist) * step
                item.Transform:SetPosition(nx, DRIFT_HOVER_Y, nz)
                pulled_any = true
            end
        end
    end

    if pulled_any and staff ~= nil and buffs ~= nil and buffs.staff_drain ~= nil and buffs.staff_drain > 0 then
        WLOM_TELESTAFF.DrainForTelekinesis(staff, buffs.staff_drain * dt)
    end
end

function WlomPowers:StartDrift()
    if self.inst:HasTag("playerghost") then
        return false, "NO_SANITY"
    end

    local sanity = self.inst.components.sanity
    local min_pct = TUNING.WLOM_DRIFT_MIN_SANITY_PCT or 0.15
    if sanity == nil or sanity:GetPercent() < min_pct then
        return false, "NO_SANITY"
    end

    if self.drift_active then
        return true
    end

    self.drift_active = true
    self._last_drift_empowered = nil
    self:UpdateDriftUpkeep(self:GetEmpoweredStaff() ~= nil)

    if self.inst._net_drift_active ~= nil then
        self.inst._net_drift_active:set(true)
    end

    self.drift_scan_task = self.inst:DoPeriodicTask(DRIFT_SCAN_INTERVAL, function()
        self:ScanDriftItems()
    end, 0)
    self.drift_move_task = self.inst:DoPeriodicTask(FRAMES, function()
        self:UpdateDriftPull(FRAMES)
    end)

    return true
end

function WlomPowers:StopDrift()
    self.drift_active = false
    self._last_drift_empowered = nil

    if self.drift_scan_task ~= nil then
        self.drift_scan_task:Cancel()
        self.drift_scan_task = nil
    end
    if self.drift_move_task ~= nil then
        self.drift_move_task:Cancel()
        self.drift_move_task = nil
    end

    for item, entry in pairs(self._drift_targets) do
        self._drift_targets[item] = nil
        ReleaseDriftItem(item, entry)
    end

    local sanity = self.inst.components.sanity
    if sanity ~= nil and sanity.externalmodifiers ~= nil then
        sanity.externalmodifiers:RemoveModifier(self.inst, "wlom_drift_upkeep")
    end

    if self.inst._net_drift_active ~= nil then
        self.inst._net_drift_active:set(false)
    end
end

function WlomPowers:ToggleDrift(enable)
    if enable == nil then
        enable = not self.drift_active
    end
    if enable then
        return self:StartDrift()
    end
    self:StopDrift()
    return true
end

function WlomPowers:OnSave()
    return {
        active_power = self.active_power,
        drift_active = self.drift_active,
    }
end

function WlomPowers:OnLoad(data)
    if data == nil then
        return
    end
    if data.active_power ~= nil then
        self:SetActivePower(data.active_power)
    end
    if data.drift_active and not self.inst:HasTag("playerghost") then
        self.inst:DoTaskInTime(0, function()
            self:StartDrift()
        end)
    end
end

function WlomPowers:OnRemoveFromEntity()
    self:StopDrift()
end

return WlomPowers