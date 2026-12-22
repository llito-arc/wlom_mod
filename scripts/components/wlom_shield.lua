local function IsEnemy(owner, ent)
    if ent == nil or not ent:IsValid() or ent == owner then
        return false
    end
    if ent:HasTag("companion") or ent:HasTag("wall") or ent:HasTag("playerghost") or ent:HasTag("INLIMBO") then
        return false
    end
    if ent:HasTag("player") and not TheNet:GetPVPEnabled() then
        return false
    end
    if ent.components.follower ~= nil then
        local leader = ent.components.follower:GetLeader()
        if leader ~= nil and leader:HasTag("player") then
            return false
        end
    end
    return ent.components.combat ~= nil
end

local function PushEnemyBack(owner, enemy, radius)
    enemy:PushEvent("knockback", {
        knocker = owner,
        radius = radius,
        strengthmult = 1.2,
    })

    if enemy:HasTag("epic") or enemy.components.locomotor == nil then
        return
    end

    local ox, _, oz = owner.Transform:GetWorldPosition()
    local ex, _, ez = enemy.Transform:GetWorldPosition()
    local dx, dz = ex - ox, ez - oz
    local dist = math.sqrt(dx * dx + dz * dz)
    if dist < 0.01 then
        dx, dz, dist = 1, 0, 1
    end
    local nx, nz = dx / dist, dz / dist

    local steps = 6
    local step_dist = 0.55
    for i = 1, steps do
        enemy:DoTaskInTime(i * FRAMES, function(e)
            if e:IsValid() and not e:IsInLimbo() and (e.components.health == nil or not e.components.health:IsDead()) then
                local cx, cy, cz = e.Transform:GetWorldPosition()
                local tx = cx + nx * step_dist
                local tz = cz + nz * step_dist
                if TheWorld.Map:IsPassableAtPoint(tx, 0, tz) then
                    e.Transform:SetPosition(tx, cy, tz)
                end
            end
        end)
    end
end

local function SumIncomingDamage(damage, spdamage)
    local incoming = damage or 0
    if type(spdamage) == "table" then
        for _, v in pairs(spdamage) do
            incoming = incoming + (v or 0)
        end
    end
    return incoming
end

local WlomShield = Class(function(self, inst)
    self.inst = inst
    self.caster = nil
    self.max_hp = TUNING.WLOM_SHIELD_HP or 400
    self.hp = self.max_hp
    self.fx = nil
    self.expire_task = nil
    self.flash_task = nil

    self._old_GetAttacked = nil
    self._old_ApplyDamage = nil
    self._old_DoDelta = nil
    self._old_AddColdness = nil
    self._old_AddGrogginess = nil

    self._on_death = function()
        self:RemoveShield(false)
    end

    self._on_caster_sanity = function(caster)
        if caster == nil or not caster:IsValid() or caster.components.sanity == nil then
            self:RemoveShield(false)
            return
        end
        local min_pct = TUNING.WLOM_SHIELD_MIN_SANITY_PCT or 0.20
        if caster.components.sanity:GetPercent() < min_pct then
            self:RemoveShield(false)
        end
    end
end)


function WlomShield:FlashFX()
    if self.fx ~= nil and self.fx:IsValid() and self.fx.Flash ~= nil then
        self.fx:Flash()
    end
end

function WlomShield:SyncFXHealth()
    if self.fx ~= nil and self.fx:IsValid() and self.fx.SetHealthPercent ~= nil then
        local pct = self.max_hp > 0 and (self.hp / self.max_hp) or 0
        self.fx:SetHealthPercent(pct)
    end
end

function WlomShield:ClearCasterUpkeep()
    if self.caster ~= nil then
        if self.caster:IsValid() then
            if self.caster.components.sanity ~= nil and self.caster.components.sanity.externalmodifiers ~= nil then
                self.caster.components.sanity.externalmodifiers:RemoveModifier(self.inst, "wlom_shield_upkeep")
            end
            self.inst:RemoveEventCallback("sanitydelta", self._on_caster_sanity, self.caster)
            self.inst:RemoveEventCallback("ms_becameghost", self._on_death, self.caster)
            self.inst:RemoveEventCallback("onremove", self._on_death, self.caster)
        end
        self.caster = nil
    end
end

function WlomShield:Activate(duration, caster, empowered)
    self.activated_time = GetTime()
    self:ClearCasterUpkeep()

    local buffs = (empowered and WLOM_TELESTAFF ~= nil) and WLOM_TELESTAFF.SHIELD_BUFFS or nil

    self.caster = caster
    self.max_hp = math.floor((TUNING.WLOM_SHIELD_HP or 400) * (buffs ~= nil and buffs.hp_mult or 1.0))
    self.hp = self.max_hp
    duration = (duration or TUNING.WLOM_SHIELD_DURATION or 30) * (buffs ~= nil and buffs.duration_mult or 1.0)

    self.inst:AddTag("forcefield")
    self.inst:AddTag("wlom_shielded")

    -- Drenaje de mantenimiento en el lanzador y corte si baja del 20%
    if self.caster ~= nil and self.caster:IsValid() then
        local upkeep = (TUNING.WLOM_SHIELD_UPKEEP or (25 / 60)) * (buffs ~= nil and buffs.upkeep_mult or 1.0)
        if self.caster.components.sanity ~= nil and self.caster.components.sanity.externalmodifiers ~= nil then
            self.caster.components.sanity.externalmodifiers:SetModifier(self.inst, -upkeep, "wlom_shield_upkeep")
        end
        self.inst:ListenForEvent("sanitydelta", self._on_caster_sanity, self.caster)
        self.inst:ListenForEvent("ms_becameghost", self._on_death, self.caster)
        self.inst:ListenForEvent("onremove", self._on_death, self.caster)
    end

    if self.fx == nil or not self.fx:IsValid() then
        self.fx = SpawnPrefab("wlom_shield_fx")
        if self.fx ~= nil then
            self.fx:AddTag("NOCLICK")
            self.fx:AddTag("wlom_shield_fx")
            self.fx.entity:SetParent(self.inst.entity)
            self.fx.Transform:SetPosition(0, 0.15, 0)
        end
    else
        self:FlashFX()
    end

    self:SyncFXHealth()

    if self.inst.components.inventory ~= nil then
        if self._old_ApplyDamage == nil then
            self._old_ApplyDamage = self.inst.components.inventory.ApplyDamage
            self.inst.components.inventory.ApplyDamage = function(inv_self, damage, attacker, weapon, spdamage, ...)
                if self.hp > 0 then
                    local incoming = SumIncomingDamage(damage, spdamage)
                    if incoming > 0 or attacker ~= nil then
                        self:AbsorbCombatHit(incoming)
                    end
                    return 0, nil
                end
                return self._old_ApplyDamage(inv_self, damage, attacker, weapon, spdamage, ...)
            end
        end
    elseif self.inst.components.combat ~= nil and self._old_GetAttacked == nil then
        self._old_GetAttacked = self.inst.components.combat.GetAttacked
        self.inst.components.combat.GetAttacked = function(combat_self, attacker, damage, weapon, stimuli, spdamage, ...)
            if self.hp > 0 then
                local incoming = SumIncomingDamage(damage, spdamage)
                self.inst:PushEvent("blocked", { attacker = attacker })
                self:AbsorbCombatHit(incoming)
                return false
            end
            return self._old_GetAttacked(combat_self, attacker, damage, weapon, stimuli, spdamage, ...)
        end
    end

    if self.inst.components.health ~= nil and self._old_DoDelta == nil then
        self._old_DoDelta = self.inst.components.health.DoDelta
        self.inst.components.health.DoDelta = function(health_self, amount, overtime, cause, ignore_invincible, afflicter, ignore_absorb, ...)
            if self.hp > 0 and amount ~= nil and amount < 0 and not ignore_invincible and cause ~= "hunger" then
                self:AbsorbDirectDamage(-amount)
                return 0
            end
            return self._old_DoDelta(health_self, amount, overtime, cause, ignore_invincible, afflicter, ignore_absorb, ...)
        end
    end

    if self.inst.components.freezable ~= nil and self._old_AddColdness == nil then
        self._old_AddColdness = self.inst.components.freezable.AddColdness
        self.inst.components.freezable.AddColdness = function(freeze_self, coldness, ...)
            if self.hp > 0 then
                return
            end
            return self._old_AddColdness(freeze_self, coldness, ...)
        end
    end

    if self.inst.components.grogginess ~= nil and self._old_AddGrogginess == nil then
        self._old_AddGrogginess = self.inst.components.grogginess.AddGrogginess
        self.inst.components.grogginess.AddGrogginess = function(grog_self, grogginess, ...)
            if self.hp > 0 then
                return
            end
            return self._old_AddGrogginess(grog_self, grogginess, ...)
        end
    end

    self.inst:ListenForEvent("death", self._on_death)
    self.inst:ListenForEvent("ms_becameghost", self._on_death)

    if self.expire_task ~= nil then
        self.expire_task:Cancel()
    end
    if self.leash_task ~= nil then
        self.leash_task:Cancel()
        self.leash_task = nil
    end
    if self.caster ~= nil and self.caster ~= self.inst then
        local max_leash = (TUNING.WLOM_SHIELD_LEASH_RANGE or 25) * (buffs ~= nil and buffs.range_mult or 1.0)
        local max_leash_sq = max_leash * max_leash
        self.leash_task = self.inst:DoPeriodicTask(0.5, function()
            if self.caster == nil or not self.caster:IsValid() or self.caster:HasTag("playerghost") then
                self:RemoveShield(false)
                return
            end
            local cx, _, cz = self.caster.Transform:GetWorldPosition()
            local tx, _, tz = self.inst.Transform:GetWorldPosition()
            local dx, dz = tx - cx, tz - cz
            if (dx * dx + dz * dz) > max_leash_sq then
                if self.inst.SoundEmitter ~= nil then
                    self.inst.SoundEmitter:PlaySound("dontstarve/common/together/moonbase/beam_stop", nil, 0.35)
                end
                self:RemoveShield(false)
            end
        end)
    end

    self.expire_task = self.inst:DoTaskInTime(duration, function()
        self:RemoveShield(false)
    end)

    if self.inst.SoundEmitter ~= nil then
        self.inst.SoundEmitter:PlaySound("dontstarve/common/staff_star_create", nil, 0.45)
    end
end

function WlomShield:AbsorbCombatHit(incoming_damage)
    local flat = TUNING.WLOM_SHIELD_HIT_FLAT or 50
    local pct = TUNING.WLOM_SHIELD_HIT_MULT or 0.50
    local shield_loss = flat + (incoming_damage * pct)

    self.hp = self.hp - shield_loss
    self:FlashFX()
    self:SyncFXHealth()

    if self.inst.SoundEmitter ~= nil then
        self.inst.SoundEmitter:PlaySound("dontstarve/impacts/impact_forcefield_armour_dull", nil, 0.7)
    end

    if self.hp <= 0 then
        self:RemoveShield(true)
    end
end

function WlomShield:AbsorbDirectDamage(incoming_damage)
    self.hp = self.hp - incoming_damage
    self:SyncFXHealth()
    if self.hp <= 0 then
        self:RemoveShield(true)
    end
end

function WlomShield:TriggerBreakKnockback()
    local x, y, z = self.inst.Transform:GetWorldPosition()
    local radius = TUNING.WLOM_SHIELD_KNOCKBACK_RADIUS or 5.0

    local pulse = SpawnPrefab("moonpulse_fx")
    if pulse ~= nil then
        pulse.Transform:SetPosition(x, y, z)
    end

    if self.inst.SoundEmitter ~= nil then
        self.inst.SoundEmitter:PlaySound("dontstarve/common/together/moonbase/beam_stop", nil, 0.8)
    end

    local ents = TheSim:FindEntities(x, y, z, radius, { "_combat" }, { "INLIMBO", "playerghost", "companion", "wall" })
    for _, ent in ipairs(ents) do
        if IsEnemy(self.inst, ent) then
            PushEnemyBack(self.inst, ent, radius)
        end
    end
end

function WlomShield:RemoveShield(broken_by_damage)
    if self._removing then
        return
    end
    self._removing = true

    self:ClearCasterUpkeep()

    if self.expire_task ~= nil then
        self.expire_task:Cancel()
        self.expire_task = nil
    end

    if self.leash_task ~= nil then
        self.leash_task:Cancel()
        self.leash_task = nil
    end

    if self.flash_task ~= nil then
        self.flash_task:Cancel()
        self.flash_task = nil
    end

    self.inst:RemoveEventCallback("death", self._on_death)
    self.inst:RemoveEventCallback("ms_becameghost", self._on_death)
    self.inst:RemoveTag("forcefield")
    self.inst:RemoveTag("wlom_shielded")

    if self.inst.components.combat ~= nil and self._old_GetAttacked ~= nil then
        self.inst.components.combat.GetAttacked = self._old_GetAttacked
        self._old_GetAttacked = nil
    end

    if self.inst.components.inventory ~= nil and self._old_ApplyDamage ~= nil then
        self.inst.components.inventory.ApplyDamage = self._old_ApplyDamage
        self._old_ApplyDamage = nil
    end

    if self.inst.components.health ~= nil and self._old_DoDelta ~= nil then
        self.inst.components.health.DoDelta = self._old_DoDelta
        self._old_DoDelta = nil
    end

    if self.inst.components.freezable ~= nil and self._old_AddColdness ~= nil then
        self.inst.components.freezable.AddColdness = self._old_AddColdness
        self._old_AddColdness = nil
    end

    if self.inst.components.grogginess ~= nil and self._old_AddGrogginess ~= nil then
        self.inst.components.grogginess.AddGrogginess = self._old_AddGrogginess
        self._old_AddGrogginess = nil
    end

    if self.fx ~= nil then
        if self.fx:IsValid() then
            self.fx:kill_fx()
        end
        self.fx = nil
    end

    if broken_by_damage then
        self:TriggerBreakKnockback()
    end

    self.inst:RemoveComponent("wlom_shield")
end

function WlomShield:OnRemoveFromEntity()
    if not self._removing then
        self:RemoveShield(false)
    end
end

return WlomShield