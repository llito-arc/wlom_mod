local assets = {
    Asset("ANIM", "anim/wlom_ribbon.zip"),
    Asset("ATLAS", "images/inventoryimages/wlom_ribbon.xml"),
    Asset("IMAGE", "images/inventoryimages/wlom_ribbon.tex"),
}

local BANK        = "wlom_ribbon"
local BUILD       = "wlom_ribbon"
local GROUND_ANIM = "ground" -- Cámbialo a "idle" si tu .scml usa "idle" para el suelo

local DURABILITY       = TUNING.TOTAL_DAY_TIME * 4 -- 4 días de uso continuo
local NEG_AURA_MULT    = 0.5                       -- -50% auras de cordura negativas
local NIGHT_SPEED_MULT = 1.15                      -- +15% velocidad de noche y en cuevas

local function UpdateNightSpeed(inst, owner)
    owner = owner or (inst.components.inventoryitem and inst.components.inventoryitem.owner)
    if owner == nil or owner.components.locomotor == nil then
        return
    end

    if TheWorld.state.isnight or TheWorld:HasTag("cave") then
        owner.components.locomotor:SetExternalSpeedMultiplier(inst, "wlom_ribbon_night", NIGHT_SPEED_MULT)
    else
        owner.components.locomotor:RemoveExternalSpeedMultiplier(inst, "wlom_ribbon_night")
    end
end

local function OnIsNightChanged(inst)
    UpdateNightSpeed(inst)
end

local function OnEquip(inst, owner)
    owner.AnimState:OverrideSymbol("swap_hat", BUILD, "swap_hat")
    owner.AnimState:Show("HAT")
    owner.AnimState:Hide("HAIR_HAT")
    owner.AnimState:Show("HAIR_NOHAT")
    owner.AnimState:Show("HAIR")
    owner.AnimState:Show("HEAD")
    owner.AnimState:Hide("HEAD_HAT")
    owner.AnimState:Hide("HEAD_HAT_NOHELM")
    owner.AnimState:Hide("HEAD_HAT_HELM")

    if owner.components.sanity ~= nil then
        owner.components.sanity.neg_aura_modifiers:SetModifier(inst, NEG_AURA_MULT)
    end

    UpdateNightSpeed(inst, owner)
    inst:WatchWorldState("isnight", OnIsNightChanged)

    if inst.components.fueled ~= nil then
        inst.components.fueled:StartConsuming()
    end
end

local function OnUnequip(inst, owner)
    owner.AnimState:ClearOverrideSymbol("swap_hat")
    owner.AnimState:Hide("HAT")
    owner.AnimState:Hide("HAIR_HAT")
    owner.AnimState:Show("HAIR_NOHAT")
    owner.AnimState:Show("HAIR")

    if owner:HasTag("player") then
        owner.AnimState:Show("HEAD")
        owner.AnimState:Hide("HEAD_HAT")
        owner.AnimState:Hide("HEAD_HAT_NOHELM")
        owner.AnimState:Hide("HEAD_HAT_HELM")
    end

    if owner.components.sanity ~= nil then
        owner.components.sanity.neg_aura_modifiers:RemoveModifier(inst)
    end

    inst:StopWatchingWorldState("isnight", OnIsNightChanged)
    if owner.components.locomotor ~= nil then
        owner.components.locomotor:RemoveExternalSpeedMultiplier(inst, "wlom_ribbon_night")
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

    inst:AddTag("hat")
    inst:AddTag("open_top_hat")

    MakeInventoryFloatable(inst, "small", 0.2, 0.8)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "wlom_ribbon"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/wlom_ribbon.xml"

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.HEAD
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

return Prefab("wlom_ribbon", fn, assets)