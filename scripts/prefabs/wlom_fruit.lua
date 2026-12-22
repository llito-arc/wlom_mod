local assets =
{
    Asset("ANIM", "anim/wlom_fruit.zip"),
    Asset("ATLAS", "images/inventoryimages/wlom_fruit.xml"),
    Asset("IMAGE", "images/inventoryimages/wlom_fruit.tex"),
}

local prefabs =
{
    "spoiled_food",
}

-- ===========================================================================
--                           ATRIBUTOS DE WLOM_FRUIT
-- ===========================================================================
local FRUIT_HEALTH = 20
local FRUIT_HUNGER = 25
local FRUIT_SANITY = 25
local FRUIT_PERISH = TUNING.PERISH_MED -- 10 días

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    -- Placeholder visual en el suelo hasta tener su propio SCML
    inst.AnimState:SetBank("wlom_fruit")
    inst.AnimState:SetBuild("wlom_fruit")
    inst.AnimState:PlayAnimation("idle")
    inst.AnimState:SetMultColour(0.75, 0.35, 1, 1)

    inst:AddTag("wlom_fruit")
    inst:AddTag("fruit")
    MakeInventoryFloatable(inst, "small", 0.1)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/wlom_fruit.xml"
    inst.components.inventoryitem.imagename = "wlom_fruit"

    inst:AddComponent("edible")
    inst.components.edible.foodtype = FOODTYPE.VEGGIE
    inst.components.edible.healthvalue = FRUIT_HEALTH
    inst.components.edible.hungervalue = FRUIT_HUNGER
    inst.components.edible.sanityvalue = FRUIT_SANITY

    inst:AddComponent("perishable")
    inst.components.perishable:SetPerishTime(FRUIT_PERISH)
    inst.components.perishable:StartPerishing()
    inst.components.perishable.onperishreplacement = "spoiled_food"

    inst:AddComponent("tradable")

    MakeSmallBurnable(inst, TUNING.SMALL_BURNTIME)
    MakeSmallPropagator(inst)
    MakeHauntableLaunchAndPerish(inst)

    return inst
end

return Prefab("wlom_fruit", fn, assets, prefabs)