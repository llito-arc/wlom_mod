local function Lerp(a, b, t)
    return a + (b - a) * t
end

local function IsPlayerFollower(target)
    if target.components.follower == nil then
        return false
    end
    local leader = target.components.follower:GetLeader()
    return leader ~= nil and leader:HasTag("player")
end

local function IsAllyEntity(target)
    return target:HasTag("companion")
        or target:HasTag("shadowminion")
        or IsPlayerFollower(target)
end

local function HasAnyTag(target, tags)
    for _, tag in ipairs(tags) do
        if target:HasTag(tag) then
            return true
        end
    end
    return false
end

local WlomTelekinesis = Class(function(self, inst)
    self.inst = inst
    self.target = nil
    self.mode = nil -- "item", "heavy", "structure", "mob", 
    self.cursor_x = nil
    self.cursor_z = nil
    self.anchor_x = nil
    self.anchor_z = nil
    self.task = nil
    self._empowered = false
    self._prev_mult = nil

    self._on_target_invalid = function()
        self:Stop()
    end
end)

function WlomTelekinesis:GetEmpoweredStaff()
    if WLOM_TELESTAFF ~= nil and WLOM_TELESTAFF.HasEmpoweredStaff ~= nil then
        return WLOM_TELESTAFF.HasEmpoweredStaff(self.inst)
    end
    return nil
end

function WlomTelekinesis:GetModeStats(mode, empowered)
    local base = TUNING.WLOM_TK_MODES[mode] or TUNING.WLOM_TK_MODES.item
    local buffs = (empowered and WLOM_TELESTAFF ~= nil and WLOM_TELESTAFF.TK_BUFFS) or nil
    if buffs == nil then
        return base.max_range, base.drag_range, base.lerp_speed, base.sanity_drain, base.move_mult, base.hover_y
    end

    local base_move = base.move_mult or 1.0
    local move_mult = base_move < 1.0
        and (1.0 - (1.0 - base_move) * (buffs.move_penalty_mult or 1.0))
        or base_move

    return
        base.max_range * (buffs.max_range or 1.0),
        base.drag_range * (buffs.drag_range or 1.0),
        base.lerp_speed * (buffs.lerp_speed or 1.0),
        base.sanity_drain * (buffs.sanity_drain or 1.0),
        move_mult,
        base.hover_y
end

function WlomTelekinesis:ApplyTargetTint(target, empowered)
    if target == nil or not target:IsValid() or target.AnimState == nil then
        return
    end
    local a = (self._prev_mult ~= nil and self._prev_mult[4]) or 1

    if empowered then
        target.AnimState:SetMultColour(0.80, 0.45, 1.0, a)
        target.AnimState:SetAddColour(0.35, 0.10, 0.55, 0)
    else
        target.AnimState:SetMultColour(0.70, 0.45, 0.85, a)
        target.AnimState:SetAddColour(0.24, 0.055, 0.39, 0)
    end
end

function WlomTelekinesis:SyncEmpowermentState(empowered)
    if self._empowered == empowered then
        return
    end
    self._empowered = empowered

    local _, _, _, sanity_drain, move_mult = self:GetModeStats(self.mode, empowered)
    if self.inst.components.sanity ~= nil and self.inst.components.sanity.externalmodifiers ~= nil then
        self.inst.components.sanity.externalmodifiers:SetModifier(self.inst, -sanity_drain, "wlom_tk_drain")
    end

    if self.inst.components.locomotor ~= nil then
        if move_mult ~= 1.0 then
            self.inst.components.locomotor:SetExternalSpeedMultiplier(self.inst, "wlom_tk_move", move_mult)
        else
            self.inst.components.locomotor:RemoveExternalSpeedMultiplier(self.inst, "wlom_tk_move")
        end
    end

    if self.target ~= nil and self.target:IsValid() then
        self:ApplyTargetTint(self.target, empowered)
    end
end

function WlomTelekinesis:GetTargetMode(target)
    if target == nil or not target:IsValid() or target == self.inst or target:IsInLimbo() then
        return nil
    end

    -- 1. Objetos del suelo (ligeros o pesados)
    if target.components.inventoryitem ~= nil then
        return target:HasTag("heavy") and "heavy" or "item"
    end

    -- 2. Estructuras permitidas
    if TUNING.WLOM_MOVABLE_STRUCTURES ~= nil and TUNING.WLOM_MOVABLE_STRUCTURES[target.prefab] then
        return "structure"
    end

    -- 3. Aliados (compañeros y seguidores de jugadores; no exige combat)
    if not target:HasTag("player")
        and not target:HasTag("wall")
        and not target:HasTag("epic")
        and target.components.locomotor ~= nil
        and IsAllyEntity(target)
    then
        if target.components.health ~= nil and target.components.health:IsDead() then
            return nil
        end
        return "mob"
    end

    -- 5. Enemigos pequeños/medianos (jefes excluidos)
    if target.components.combat ~= nil and target.components.locomotor ~= nil then
        if target:HasTag("player") and not TheNet:GetPVPEnabled() then
            return nil
        end
        if target:HasTag("wall") or target:HasTag("epic") then
            return nil
        end
        if target.components.health ~= nil and target.components.health:IsDead() then
            return nil
        end
        return "mob"
    end

    return nil
end

function WlomTelekinesis:IsActive()
    return self.target ~= nil and self.target:IsValid()
end

function WlomTelekinesis:SetCursorPos(x, z)
    self.cursor_x = x
    self.cursor_z = z
end

function WlomTelekinesis:Start(target)
    local mode = self:GetTargetMode(target)
    if mode == nil then
        return false, "CANT_MOVE"
    end

    local staff = self:GetEmpoweredStaff()
    local empowered = (staff ~= nil)
    local max_range, _, _, sanity_drain, move_mult, hover_y = self:GetModeStats(mode, empowered)

    local px, _, pz = self.inst.Transform:GetWorldPosition()
    local tx, _, tz = target.Transform:GetWorldPosition()
    local dist_sq = (tx - px) * (tx - px) + (tz - pz) * (tz - pz)
    if dist_sq > (max_range * max_range) then
        return false, "TOO_FAR"
    end

    if self.inst.components.sanity == nil or self.inst.components.sanity.current < (TUNING.WLOM_TK_MIN_SANITY or 20) then
        return false, "NO_SANITY"
    end

    if self:IsActive() then
        self:Stop()
    end

    self.target = target
    self.mode = mode
    self.cursor_x = tx
    self.cursor_z = tz
    self.anchor_x = tx
    self.anchor_z = tz
    self._empowered = empowered

    if target.AnimState ~= nil then
        local r, g, b, a = target.AnimState:GetMultColour()
        self._prev_mult = { r or 1, g or 1, b or 1, a or 1 }
        self:ApplyTargetTint(target, empowered)
    end

    if mode == "item" or mode == "heavy" then
        if target.Physics ~= nil then
            target.Physics:Stop()
            target.Physics:SetActive(false)
        end

    elseif mode == "structure" then
        if target.components.container ~= nil then
            target.components.container:Close()
        end
        if target.Physics ~= nil then
            target.Physics:SetActive(false)
        end

    elseif mode == "mob" then
        target:StopBrain()
        if target.components.locomotor ~= nil then
            target.components.locomotor:Stop()
        end
        if target.sg ~= nil and target.sg:HasState("idle") then
            target.sg:GoToState("idle")
        end
        if target.Physics ~= nil then
            target.Physics:Stop()
        end
    end

    self.inst:ListenForEvent("onremove", self._on_target_invalid, target)
    self.inst:ListenForEvent("death", self._on_target_invalid, target)
    self.inst:ListenForEvent("onputininventory", self._on_target_invalid, target)

    if self.inst.components.locomotor ~= nil and move_mult ~= 1.0 then
        self.inst.components.locomotor:SetExternalSpeedMultiplier(self.inst, "wlom_tk_move", move_mult)
    end

    if self.inst.components.sanity ~= nil and self.inst.components.sanity.externalmodifiers ~= nil then
        self.inst.components.sanity.externalmodifiers:SetModifier(self.inst, -sanity_drain, "wlom_tk_drain")
    end

    if self.inst._net_tk_target ~= nil then
        self.inst._net_tk_target:set(target)
    end
    if self.inst._net_telekinesis ~= nil then
        self.inst._net_telekinesis:set(true)
    end

    if self.inst.SoundEmitter ~= nil then
        self.inst.SoundEmitter:PlaySound("dontstarve/common/together/moonbase/beam_start", nil, empowered and 0.55 or 0.4)
    end

    self.task = self.inst:DoPeriodicTask(FRAMES, function()
        self:OnUpdate(FRAMES)
    end)

    return true
end

function WlomTelekinesis:OnUpdate(dt)
    local target = self.target
    if target == nil or not target:IsValid() or target:IsInLimbo() or self.inst:HasTag("playerghost") then
        self:Stop()
        return
    end

    if target.components.health ~= nil and target.components.health:IsDead() then
        self:Stop()
        return
    end

    local staff = self:GetEmpoweredStaff()
    local empowered = false
    if staff ~= nil then
        local drains = (WLOM_TELESTAFF ~= nil and WLOM_TELESTAFF.TK_DRAIN) or nil
        local drain_rate = (drains ~= nil and drains[self.mode]) or 0.01
        empowered = WLOM_TELESTAFF.DrainForTelekinesis(staff, drain_rate * dt)
    end
    self:SyncEmpowermentState(empowered)

    local max_range, drag_range, lerp_speed, _, _, hover_y = self:GetModeStats(self.mode, empowered)

    local px, _, pz = self.inst.Transform:GetWorldPosition()
    
    local tx, _, tz = target.Transform:GetWorldPosition()
    local dist_sq = (tx - px) * (tx - px) + (tz - pz) * (tz - pz)

    if dist_sq > (max_range * max_range) then
        self:Stop()
        return
    end

    if self.inst.components.sanity ~= nil and self.inst.components.sanity.current <= 0.5 then
        self:Stop()
        return
    end

    if self.inst.sg ~= nil and self.inst.sg:HasStateTag("wlom_telekinesis") then
        self.inst:ForceFacePoint(tx, 0, tz)
    end

    -- Arrastre hacia el cursor (item, heavy, structure, mob/aliados)
    if self.cursor_x ~= nil and self.cursor_z ~= nil then
        local dx = self.cursor_x - px
        local dz = self.cursor_z - pz
        local d = math.sqrt(dx * dx + dz * dz)
        local dest_x, dest_z = self.cursor_x, self.cursor_z

        if d > drag_range then
            local scale = drag_range / d
            dest_x = px + dx * scale
            dest_z = pz + dz * scale
        end

        local alpha = 1 - math.exp(-lerp_speed * dt)
        local next_x = Lerp(tx, dest_x, alpha)
        local next_z = Lerp(tz, dest_z, alpha)

        if TheWorld.Map:IsPassableAtPoint(next_x, 0, next_z) then
            target.Transform:SetPosition(next_x, hover_y, next_z)
        else
            target.Transform:SetPosition(tx, hover_y, tz)
        end

        if self.mode == "mob" and target.components.locomotor ~= nil then
            target.components.locomotor:Stop()
        end
    end
end

function WlomTelekinesis:Stop()
    if self.task ~= nil then
        self.task:Cancel()
        self.task = nil
    end

    local target = self.target
    local mode = self.mode
    self.target = nil
    self.mode = nil
    self.cursor_x = nil
    self.cursor_z = nil
    self.anchor_x = nil
    self.anchor_z = nil
    self._empowered = false

    local prev_mult = self._prev_mult
    self._prev_mult = nil

    if target ~= nil and target:IsValid() then
        self.inst:RemoveEventCallback("onremove", self._on_target_invalid, target)
        self.inst:RemoveEventCallback("death", self._on_target_invalid, target)
        self.inst:RemoveEventCallback("onputininventory", self._on_target_invalid, target)

        if target.AnimState ~= nil then
            target.AnimState:SetAddColour(0, 0, 0, 0)
            if prev_mult ~= nil then
                target.AnimState:SetMultColour(unpack(prev_mult))
            else
                target.AnimState:SetMultColour(1, 1, 1, 1)
            end
        end

        local tx, _, tz = target.Transform:GetWorldPosition()
        if target.Physics ~= nil then
            target.Physics:SetActive(true)
            target.Physics:Teleport(tx, 0, tz)
        else
            target.Transform:SetPosition(tx, 0, tz)
        end
    end

    if self.inst.components.locomotor ~= nil then
        self.inst.components.locomotor:RemoveExternalSpeedMultiplier(self.inst, "wlom_tk_move")
    end

    if self.inst.components.sanity ~= nil and self.inst.components.sanity.externalmodifiers ~= nil then
        self.inst.components.sanity.externalmodifiers:RemoveModifier(self.inst, "wlom_tk_drain")
    end

    if self.inst._net_tk_target ~= nil then
        self.inst._net_tk_target:set(nil)
    end
    if self.inst._net_telekinesis ~= nil then
        self.inst._net_telekinesis:set(false)
    end

    if self.inst.sg ~= nil and self.inst.sg:HasStateTag("wlom_telekinesis") then
        self.inst.sg:GoToState("wlom_telekinesis_pst")
    end
end

WlomTelekinesis.OnRemoveFromEntity = WlomTelekinesis.Stop

return WlomTelekinesis