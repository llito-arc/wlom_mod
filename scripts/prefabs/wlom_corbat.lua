local assets = {
    Asset("ANIM", "anim/wlom_corbat.zip"),
    Asset("ATLAS", "images/inventoryimages/wlom_corbat.xml"),
    Asset("IMAGE", "images/inventoryimages/wlom_corbat.tex"),
}

local BANK        = "wlom_corbat" -- Asegúrate de renombrar <entity name="armor_wood"> a "wlom_corbat" en el .scml
local BUILD       = "wlom_corbat"
local GROUND_ANIM = "anim"

local DURABILITY       = TUNING.TOTAL_DAY_TIME * 4 -- 4 días de uso continuo
local WORK_EFFICIENCY  = 1.35                      -- +35% eficiencia al trabajar
local DAMAGE_MULT      = 1.15                      -- +15% daño general
local TOOL_BONUS_MULT  = 1                         -- +50% daño extra con herramientas
local WALK_SPEED_MULT  = 1.10                      -- +10% velocidad
local HUNGER_BURN_MULT = 1.35                      -- +35% consumo de hambre
local SANITY_DRAIN     = -TUNING.DAPPERNESS_TINY   -- ~ -2 cordura/min (-TUNING.DAPPERNESS_SMALL = -3.3/min)

local WORK_ACTIONS = {
    ACTIONS.CHOP,
    ACTIONS.MINE,
    ACTIONS.HAMMER,
    ACTIONS.DIG,
}

local function HookToolBonusDamage(owner)
    if owner._wlom_corbat_bonus_hooked or owner.components.combat == nil then
        return
    end
    owner._wlom_corbat_bonus_hooked = true

    local old_bonusdamagefn = owner.components.combat.bonusdamagefn
    owner.components.combat.bonusdamagefn = function(attacker, target, damage, weapon)
        local bonus = old_bonusdamagefn ~= nil and old_bonusdamagefn(attacker, target, damage, weapon) or 0
        if attacker._wlom_corbat_tool_bonus and weapon ~= nil and weapon.components.tool ~= nil then
            bonus = bonus + (damage * TOOL_BONUS_MULT)
        end
        return bonus
    end
end

local function OnEquip(inst, owner)
    owner.AnimState:OverrideSymbol("swap_body", BUILD, "swap_body")

    if owner.components.workmultiplier ~= nil then
        for _, action in ipairs(WORK_ACTIONS) do
            owner.components.workmultiplier:AddMultiplier(action, WORK_EFFICIENCY, inst)
        end
    end

    if owner.components.combat ~= nil then
        owner.components.combat.externaldamagemultipliers:SetModifier(inst, DAMAGE_MULT)
        owner._wlom_corbat_tool_bonus = true
        HookToolBonusDamage(owner)
    end

    if owner.components.hunger ~= nil then
        owner.components.hunger.burnratemodifiers:SetModifier(inst, HUNGER_BURN_MULT)
    end

    if inst.components.fueled ~= nil then
        inst.components.fueled:StartConsuming()
    end
end

local function OnUnequip(inst, owner)
    owner.AnimState:ClearOverrideSymbol("swap_body")

    if owner.components.workmultiplier ~= nil then
        for _, action in ipairs(WORK_ACTIONS) do
            owner.components.workmultiplier:RemoveMultiplier(action, inst)
        end
    end

    if owner.components.combat ~= nil then
        owner.components.combat.externaldamagemultipliers:RemoveModifier(inst)
        owner._wlom_corbat_tool_bonus = nil
    end

    if owner.components.hunger ~= nil then
        owner.components.hunger.burnratemodifiers:RemoveModifier(inst)
    end

    if inst.components.fueled ~= nil then
        inst.components.fueled:StopConsuming()
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank(BANK)
    inst.AnimState:SetBuild(BUILD)
    inst.AnimState:PlayAnimation(GROUND_ANIM)

    MakeInventoryFloatable(inst, "small", 0.2, 0.8)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "wlom_corbat"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/wlom_corbat.xml"

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.BODY
    inst.components.equippable.walkspeedmult = WALK_SPEED_MULT
    inst.components.equippable.dapperness = SANITY_DRAIN
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)

    inst:AddComponent("fueled")
    inst.components.fueled.fueltype = FUELTYPE.USAGE
    inst.components.fueled:InitializeFuelLevel(DURABILITY)
    inst.components.fueled.accepting = false
    inst.components.fueled:SetDepletedFn(inst.Remove)

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("wlom_corbat", fn, assets)