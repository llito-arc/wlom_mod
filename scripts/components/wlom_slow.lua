local WlomSlow = Class(function(self, inst)
    self.inst = inst
    self.caster = nil
    self.activated_time = 0
    self.expire_task = nil
    self.leash_task = nil
    self._prev_mult = nil
    self._removing = false

    self._on_remove = function()
        self:RemoveSlow()
    end

    self._on_caster_sanity = function(caster)
        if caster == nil or not caster:IsValid() or caster.components.sanity == nil then
            self:RemoveSlow()
            return
        end
        local min_pct = TUNING.WLOM_SLOW_MIN_SANITY_PCT or 0.20
        if caster.components.sanity:GetPercent() < min_pct then
            self:RemoveSlow()
        end
    end
end)

function WlomSlow:ClearCasterUpkeep()
    if self.caster ~= nil then
        if self.caster:IsValid() then
            if self.caster.components.sanity ~= nil and self.caster.components.sanity.externalmodifiers ~= nil then
                self.caster.components.sanity.externalmodifiers:RemoveModifier(self.inst, "wlom_slow_upkeep")
            end
            self.inst:RemoveEventCallback("sanitydelta", self._on_caster_sanity, self.caster)
            self.inst:RemoveEventCallback("ms_becameghost", self._on_remove, self.caster)
            self.inst:RemoveEventCallback("onremove", self._on_remove, self.caster)
        end
        self.caster = nil
    end
end

function WlomSlow:ApplyTint(empowered)
    if self.inst.AnimState == nil then
        return
    end
    if self._prev_mult == nil then
        local r, g, b, a = self.inst.AnimState:GetMultColour()
        self._prev_mult = { r or 1, g or 1, b or 1, a or 1 }
    end
    local a = self._prev_mult[4] or 1
    if empowered then
        self.inst.AnimState:SetMultColour(0.55, 0.72, 1.0, a)
        self.inst.AnimState:SetAddColour(0.18, 0.26, 0.52, 0)
    else
        self.inst.AnimState:SetMultColour(0.58, 0.65, 0.92, a)
        self.inst.AnimState:SetAddColour(0.12, 0.16, 0.36, 0)
    end
end

function WlomSlow:Activate(duration, caster, empowered)
    self.activated_time = GetTime()
    self._removing = false
    self:ClearCasterUpkeep()

    local buffs = (empowered and WLOM_TELESTAFF ~= nil and WLOM_TELESTAFF.SLOW_BUFFS) or nil

    self.caster = caster
    duration = (duration or TUNING.WLOM_SLOW_DURATION or 20) * ((buffs ~= nil and buffs.duration_mult) or 1.0)

    local speed_mult = (buffs ~= nil and buffs.speed_mult) or TUNING.WLOM_SLOW_SPEED_MULT or 0.55
    local vuln_mult = (buffs ~= nil and buffs.vuln_mult) or TUNING.WLOM_SLOW_VULN_MULT or 1.10

    self.inst:AddTag("wlom_slowed")

    -- Modificadores sobre el objetivo
    if self.inst.components.locomotor ~= nil then
        self.inst.components.locomotor:SetExternalSpeedMultiplier(self.inst, "wlom_slow", speed_mult)
    end
    if self.inst.components.combat ~= nil and self.inst.components.combat.externaldamagetakenmultipliers ~= nil then
        self.inst.components.combat.externaldamagetakenmultipliers:SetModifier(self.inst, vuln_mult, "wlom_slow")
    end

    self:ApplyTint(empowered)

    -- Drenaje continuo de cordura en Wlom (muestra flecha en el HUD)
    if self.caster ~= nil and self.caster:IsValid() then
        local upkeep = (TUNING.WLOM_SLOW_UPKEEP or (20 / 60)) * ((buffs ~= nil and buffs.upkeep_mult) or 1.0)
        if self.caster.components.sanity ~= nil and self.caster.components.sanity.externalmodifiers ~= nil then
            self.caster.components.sanity.externalmodifiers:SetModifier(self.inst, -upkeep, "wlom_slow_upkeep")
        end
        self.inst:ListenForEvent("sanitydelta", self._on_caster_sanity, self.caster)
        self.inst:ListenForEvent("ms_becameghost", self._on_remove, self.caster)
        self.inst:ListenForEvent("onremove", self._on_remove, self.caster)
    end

    self.inst:ListenForEvent("death", self._on_remove)
    self.inst:ListenForEvent("enterlimbo", self._on_remove)

    -- Leash de distancia respecto a Wlom
    if self.leash_task ~= nil then
        self.leash_task:Cancel()
        self.leash_task = nil
    end
    if self.caster ~= nil then
        local max_leash = (TUNING.WLOM_SLOW_LEASH_RANGE or 22) * ((buffs ~= nil and buffs.range_mult) or 1.0)
        local max_leash_sq = max_leash * max_leash
        self.leash_task = self.inst:DoPeriodicTask(0.5, function()
            if self.caster == nil or not self.caster:IsValid() or self.caster:HasTag("playerghost") then
                self:RemoveSlow()
                return
            end
            local cx, _, cz = self.caster.Transform:GetWorldPosition()
            local tx, _, tz = self.inst.Transform:GetWorldPosition()
            local dx, dz = tx - cx, tz - cz
            if (dx * dx + dz * dz) > max_leash_sq then
                self:RemoveSlow()
            end
        end)
    end

    if self.expire_task ~= nil then
        self.expire_task:Cancel()
    end
    self.expire_task = self.inst:DoTaskInTime(duration, function()
        self:RemoveSlow()
    end)

    if self.inst.SoundEmitter ~= nil then
        self.inst.SoundEmitter:PlaySound("dontstarve/common/together/moonbase/beam_start", nil, 0.4)
    end
end

function WlomSlow:RemoveSlow()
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

    self.inst:RemoveEventCallback("death", self._on_remove)
    self.inst:RemoveEventCallback("enterlimbo", self._on_remove)
    self.inst:RemoveTag("wlom_slowed")

    if self.inst.components.locomotor ~= nil then
        self.inst.components.locomotor:RemoveExternalSpeedMultiplier(self.inst, "wlom_slow")
    end
    if self.inst.components.combat ~= nil and self.inst.components.combat.externaldamagetakenmultipliers ~= nil then
        self.inst.components.combat.externaldamagetakenmultipliers:RemoveModifier(self.inst, "wlom_slow")
    end

    if self.inst.AnimState ~= nil then
        self.inst.AnimState:SetAddColour(0, 0, 0, 0)
        if self._prev_mult ~= nil then
            self.inst.AnimState:SetMultColour(unpack(self._prev_mult))
        else
            self.inst.AnimState:SetMultColour(1, 1, 1, 1)
        end
    end
    self._prev_mult = nil

    if self.inst.SoundEmitter ~= nil then
        self.inst.SoundEmitter:PlaySound("dontstarve/common/together/moonbase/beam_stop", nil, 0.35)
    end

    self.inst:RemoveComponent("wlom_slow")
end

function WlomSlow:OnRemoveFromEntity()
    if not self._removing then
        self:RemoveSlow()
    end
end

return WlomSlow