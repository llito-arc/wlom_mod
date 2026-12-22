local assets =
{
    Asset("ANIM", "anim/wlom_shield.zip"),
    Asset("ANIM", "anim/swap_wlom_shield.zip"),
    Asset("ATLAS", "images/inventoryimages/wlom_shield.xml"),
    Asset("IMAGE", "images/inventoryimages/wlom_shield.tex"),
}

local prefabs =
{
    "reticulearc",
    "reticulearcping",
    "shadow_puff",
}

-- ===========================================================================
--                           AJUSTES DEL ESCUDO
-- ===========================================================================
local SHIELD_ARMOR                = 280   -- Menos durabilidad que Wigfrid (420)
local SHIELD_ABSORPTION           = 0.75  -- 75% defensa pasiva en mano
local SHIELD_PARRY_LEAK           = 0.05  -- 5% daño recibido al bloquear (95% defensa, sin stun)
local SHIELD_PARRY_DURABILITY     = 0.30  -- Desgaste de durabilidad al bloquear (30% del daño bloqueado)

local SHIELD_DAMAGE               = 45    -- Daño a corta distancia
local SHIELD_BROKEN_DAMAGE        = 10    -- Daño cuando está al 0%
local SHIELD_USE_DAMAGE           = 5     -- Durabilidad gastada por golpe dado

local SHIELD_PARRY_ARC            = TUNING.WATHGRITHR_SHIELD_PARRY_ARC
local SHIELD_PARRY_DURATION       = 2.0   -- Duración del bloqueo activo (s)
local SHIELD_COOLDOWN             = 3.0   -- Menos cooldown que Wigfrid (5s)
local SHIELD_COOLDOWN_ONEQUIP     = 1.0   -- Cooldown breve al equipar
local SHIELD_PARRY_CD_REDUCTION   = 0.5   -- Al bloquear con éxito, avanza la recarga al 50%

local REPAIR_PERCENT_PER_DARKNESS = 0.15  -- ~7 wlom_darkness para rellenarlo del 0% al 100%

------------------------------------------------------------------------------------------------------------------------

local function ReticuleTargetFn()
    return Vector3(ThePlayer.entity:LocalToWorldSpace(6.5, 0, 0))
end

local function ReticuleMouseTargetFn(inst, mousepos)
    if mousepos ~= nil then
        local x, y, z = inst.Transform:GetWorldPosition()
        local dx = mousepos.x - x
        local dz = mousepos.z - z
        local l = dx * dx + dz * dz
        if l <= 0 then
            return inst.components.reticule.targetpos
        end
        l = 6.5 / math.sqrt(l)
        return Vector3(x + dx * l, 0, z + dz * l)
    end
end

local function ReticuleUpdatePositionFn(inst, pos, reticule, ease, smoothing, dt)
    local x, y, z = inst.Transform:GetWorldPosition()
    reticule.Transform:SetPosition(x, 0, z)
    local rot = -math.atan2(pos.z - z, pos.x - x) / DEGREES
    if ease and dt ~= nil then
        local rot0 = reticule.Transform:GetRotation()
        local drot = rot - rot0
        rot = Lerp((drot > 180 and rot0 + 360) or (drot < -180 and rot0 - 360) or rot0, rot, dt * smoothing)
    end
    reticule.Transform:SetRotation(rot)
end

------------------------------------------------------------------------------------------------------------------------

local function IsBroken(inst)
    return inst.components.armor == nil or inst.components.armor.condition <= 0
end

local function UpdateBrokenState(inst)
    local broken = IsBroken(inst)

    if broken then
        inst:AddTag("broken")
        if inst.components.armor ~= nil then
            inst.components.armor.absorb_percent = 0
        end
        inst.components.aoetargeting:SetEnabled(false)
    else
        inst:RemoveTag("broken")
        if inst.components.armor ~= nil then
            inst.components.armor.absorb_percent = SHIELD_ABSORPTION
        end
        if inst.components.rechargeable ~= nil and inst.components.rechargeable:IsCharged() then
            inst.components.aoetargeting:SetEnabled(true)
        end
    end

    if inst.components.fueled ~= nil and inst.components.armor ~= nil then
        inst.components.fueled.currentfuel = inst.components.armor.condition
        inst.components.fueled.accepting = inst.components.armor:GetPercent() < 1
    end
end

local function OnTakeFuelItem(inst, item, fuelvalue, doer)
    if inst.components.armor ~= nil then
        inst.components.armor:Repair(SHIELD_ARMOR * REPAIR_PERCENT_PER_DARKNESS)
    end
    UpdateBrokenState(inst)

    if doer ~= nil then
        local fx = SpawnPrefab("shadow_puff")
        if fx ~= nil then
            fx.Transform:SetPosition(doer.Transform:GetWorldPosition())
        end
    end
    inst.SoundEmitter:PlaySound("dontstarve/common/nightmareAddFuel")
end

local function OnRepaired(inst, doer, repair_item)
    inst.components.armor:Repair(SHIELD_ARMOR * REPAIR_PERCENT_PER_DARKNESS)
    UpdateBrokenState(inst)

    if doer ~= nil then
        local fx = SpawnPrefab("shadow_puff")
        if fx ~= nil then
            fx.Transform:SetPosition(doer.Transform:GetWorldPosition())
        end
    end
    inst.SoundEmitter:PlaySound("dontstarve/common/nightmareAddFuel")
end

------------------------------------------------------------------------------------------------------------------------

local function OnEquip(inst, owner)
    owner.AnimState:Show("ARM_carry")
    owner.AnimState:Show("lantern_overlay")
    owner.AnimState:Hide("ARM_normal")
    owner.AnimState:HideSymbol("swap_object")

    owner.AnimState:OverrideSymbol("lantern_overlay", "swap_wlom_shield", "swap_shield")
    owner.AnimState:OverrideSymbol("swap_shield",     "swap_wlom_shield", "swap_shield")

    if inst.components.rechargeable:GetTimeToCharge() < SHIELD_COOLDOWN_ONEQUIP then
        inst.components.rechargeable:Discharge(SHIELD_COOLDOWN_ONEQUIP)
    end

    UpdateBrokenState(inst)
end

local function OnUnequip(inst, owner)
    owner.AnimState:ClearOverrideSymbol("lantern_overlay")
    owner.AnimState:ClearOverrideSymbol("swap_shield")

    owner.AnimState:Hide("ARM_carry")
    owner.AnimState:Hide("lantern_overlay")
    owner.AnimState:Show("ARM_normal")
    owner.AnimState:ShowSymbol("swap_object")
end

------------------------------------------------------------------------------------------------------------------------

local function SpellFn(inst, doer, pos)
    if IsBroken(inst) then
        return
    end

    inst.components.parryweapon:EnterParryState(doer, doer:GetAngleToPoint(pos), SHIELD_PARRY_DURATION)
    inst.components.rechargeable:Discharge(SHIELD_COOLDOWN)
end

local function OnParry(inst, doer, attacker, damage)
    doer:ShakeCamera(CAMERASHAKE.SIDE, 0.1, 0.03, 0.3)

    -- 95% de defensa al bloquear: aplica el 5% restante sin hitstun
    if damage ~= nil and damage > 0 then
        local leak = damage * SHIELD_PARRY_LEAK
        if leak > 0 and doer.components.health ~= nil and not doer.components.health:IsDead() then
            doer.components.health:DoDelta(-leak, nil, attacker ~= nil and attacker.prefab or "parry", false, attacker, true)
        end

        -- Desgaste de durabilidad al recibir golpe bloqueando
        if inst.components.armor ~= nil then
            inst.components.armor:TakeDamage(damage * SHIELD_PARRY_DURABILITY)
        end
    end

    if inst.components.rechargeable:GetPercent() < SHIELD_PARRY_CD_REDUCTION then
        inst.components.rechargeable:SetPercent(SHIELD_PARRY_CD_REDUCTION)
    end
end

local function DamageFn(inst)
    if IsBroken(inst) then
        return SHIELD_BROKEN_DAMAGE
    end
    return SHIELD_DAMAGE
end

local function OnAttackFn(inst, attacker, target)
    if not IsBroken(inst) then
        inst.components.armor:TakeDamage(SHIELD_USE_DAMAGE)
    end
end

local function OnDischarged(inst)
    inst.components.aoetargeting:SetEnabled(false)
end

local function OnCharged(inst)
    inst.components.aoetargeting:SetEnabled(not IsBroken(inst))
end

------------------------------------------------------------------------------------------------------------------------

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    inst.entity:AddSoundEmitter()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("wlom_shield")
    inst.AnimState:SetBuild("wlom_shield")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("toolpunch")
    inst:AddTag("battleshield")
    inst:AddTag("shield")
    inst:AddTag("parryweapon")
    inst:AddTag("weapon")
    inst:AddTag("rechargeable")

    MakeInventoryFloatable(inst, nil, 0.2, { 1.1, 0.6, 1.1 })

    inst:AddComponent("aoetargeting")
    inst.components.aoetargeting:SetAlwaysValid(true)
    inst.components.aoetargeting:SetAllowRiding(false)
    inst.components.aoetargeting.reticule.reticuleprefab = "reticulearc"
    inst.components.aoetargeting.reticule.pingprefab = "reticulearcping"
    inst.components.aoetargeting.reticule.targetfn = ReticuleTargetFn
    inst.components.aoetargeting.reticule.mousetargetfn = ReticuleMouseTargetFn
    inst.components.aoetargeting.reticule.updatepositionfn = ReticuleUpdatePositionFn
    inst.components.aoetargeting.reticule.validcolour = { 0.6, 0.2, 1, 1 }
    inst.components.aoetargeting.reticule.invalidcolour = { 0.5, 0, 0, 1 }
    inst.components.aoetargeting.reticule.ease = true
    inst.components.aoetargeting.reticule.mouseenabled = true

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.scrapbook_weapondamage = SHIELD_DAMAGE

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/wlom_shield.xml"
    inst.components.inventoryitem.imagename = "wlom_shield"

    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(DamageFn)
    inst.components.weapon:SetOnAttack(OnAttackFn)

    inst:AddComponent("armor")
    inst.components.armor:InitCondition(SHIELD_ARMOR, SHIELD_ABSORPTION)
    inst.components.armor:SetKeepOnFinished(true)
    inst.components.armor:SetOnFinished(UpdateBrokenState)

    inst:AddComponent("fueled")
    inst.components.fueled.fueltype = FUELTYPE.WLOM_DARKNESS
    inst.components.fueled:InitializeFuelLevel(SHIELD_ARMOR)
    inst.components.fueled.accepting = false
    inst.components.fueled:SetCanTakeFuelItemFn(function(target)
        return target.components.armor ~= nil and target.components.armor:GetPercent() < 1
    end)
    inst.components.fueled:SetTakeFuelItemFn(OnTakeFuelItem)

    inst:ListenForEvent("percentusedchange", UpdateBrokenState)

    inst:AddComponent("equippable")
    inst.components.equippable.restrictedtag = "wlom"
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)

    inst:AddComponent("aoespell")
    inst.components.aoespell:SetSpellFn(SpellFn)

    inst:AddComponent("parryweapon")
    inst.components.parryweapon:SetParryArc(SHIELD_PARRY_ARC)
    inst.components.parryweapon:SetOnParryFn(OnParry)

    inst:AddComponent("rechargeable")
    inst.components.rechargeable:SetOnDischargedFn(OnDischarged)
    inst.components.rechargeable:SetOnChargedFn(OnCharged)

    inst.OnLoadPostPass = UpdateBrokenState

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("wlom_shield", fn, assets, prefabs)