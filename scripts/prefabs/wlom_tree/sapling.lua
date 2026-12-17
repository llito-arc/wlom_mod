require "prefabutil"

local Config = require("prefabs/wlom_tree/config")
local Garden = require("prefabs/wlom_tree/garden")

local M = {}

local function grow_sapling(inst)
    if inst:HasTag("burnt") or not inst:IsValid() then
        return
    end

    local x, y, z = inst.Transform:GetWorldPosition()
    local tree = SpawnPrefab("wlom_tree_short")
    if tree ~= nil then
        tree.Transform:SetPosition(x, y, z)
        tree._happiness_base = 25
        if tree.SetStage ~= nil then
            tree:SetStage("short", true)
        end
    end
    inst:Remove()
end

local function CheckSaplingGrowth(inst)
    if (inst._night_progress or 0) >= Config.SAPLING_NIGHT_TIME and Garden.GetHappiness(inst) >= Config.HAPPINESS_MAX then
        grow_sapling(inst)
    end
end

local function OnSaplingTick(inst)
    if inst:HasTag("burnt") or not inst:IsValid() then
        return
    end

    Garden.CheckPlayerVisit(inst)
    inst._space_clear = Garden.IsSpaceClear(inst)
    Garden.TryConsumeNearbyGem(inst)

    local is_night_or_cave = TheWorld.state.isnight or TheWorld:HasTag("cave")
    if is_night_or_cave then
        inst._night_progress = math.min(Config.SAPLING_NIGHT_TIME, (inst._night_progress or 0) + Config.TICK_INTERVAL)
    end

    CheckSaplingGrowth(inst)
end

local function apply_sapling_burnt(inst)
    if inst._tick_task ~= nil then
        inst._tick_task:Cancel()
        inst._tick_task = nil
    end
    if inst.components.burnable ~= nil then
        inst.components.burnable:Extinguish()
    end

    inst:RemoveComponent("burnable")
    inst:RemoveComponent("propagator")
    inst:RemoveComponent("trader")
    inst:RemoveComponent("hauntable")
    MakeHauntableWork(inst)

    inst:AddTag("burnt")
    inst.AnimState:SetMultColour(0.18, 0.18, 0.18, 1)

    inst.components.lootdropper:SetChanceLootTable("wlom_tree_sapling_burnt")

    if inst.components.workable == nil then
        inst:AddComponent("workable")
    end
    inst.components.workable:SetWorkAction(ACTIONS.DIG)
    inst.components.workable:SetWorkLeft(1)
    inst.components.workable:SetOnFinishCallback(Garden.OnDestroyBurnt)
end

local function on_sapling_burnt(inst)
    inst:DoTaskInTime(0.2, apply_sapling_burnt)
end

local function on_sapling_save(inst, data)
    if inst:HasTag("burnt") or (inst.components.burnable ~= nil and inst.components.burnable:IsBurning()) then
        data.burnt = true
    end
    data.happiness_base = inst._happiness_base
    data.night_progress = inst._night_progress
    data.visited_today = inst._visited_today
    data.neglect_days = inst._neglect_days
end

local function on_sapling_load(inst, data)
    if data == nil then
        return
    end
    inst._happiness_base = data.happiness_base or 0
    inst._night_progress = data.night_progress or 0
    inst._visited_today = data.visited_today or false
    inst._neglect_days = data.neglect_days or 0
    inst._space_clear = Garden.IsSpaceClear(inst)
    if data.burnt then
        apply_sapling_burnt(inst)
    end
end

local function sapling_fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst:SetDeploySmartRadius(DEPLOYSPACING_RADIUS[DEPLOYSPACING.PLACER_DEFAULT] / 2)

    inst.AnimState:SetBank("wlom_tree_acorn")
    inst.AnimState:SetBuild("wlom_tree_acorn")
    inst.AnimState:PlayAnimation("idle_planted")

    inst:AddTag("plant")
    inst:AddTag("wlom_tree_sapling")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst._happiness_base = 0
    inst._night_progress = 0
    inst._visited_today = true
    inst._neglect_days = 0
    inst._space_clear = Garden.IsSpaceClear(inst)

    inst:AddComponent("inspectable")
    inst.components.inspectable.getstatus = Garden.InspectTree

    inst:AddComponent("lootdropper")
    inst.components.lootdropper:SetChanceLootTable("wlom_tree_sapling_burnt")
    inst:AddComponent("timer")

    Garden.SetupTrader(inst, function(target)
        target._space_clear = Garden.IsSpaceClear(target)
        CheckSaplingGrowth(target)
    end)

    inst:WatchWorldState("cycles", Garden.OnNewDay)
    inst._tick_task = inst:DoPeriodicTask(Config.TICK_INTERVAL, OnSaplingTick, math.random() * Config.TICK_INTERVAL)

    MakeSmallBurnable(inst, TUNING.SMALL_BURNTIME)
    inst.components.burnable:SetOnBurntFn(on_sapling_burnt)
    MakeSmallPropagator(inst)
    MakeHauntableIgnite(inst)

    inst.GetHappiness = Garden.GetHappiness
    inst.GrowNow = grow_sapling
    inst.OnSave = on_sapling_save
    inst.OnLoad = on_sapling_load

    return inst
end

local function ondeploy_seed(inst, pt)
    inst = inst.components.stackable:Get()
    inst:Remove()

    local sapling = SpawnPrefab("wlom_tree_sapling")
    if sapling ~= nil then
        sapling.Transform:SetPosition(pt:Get())
        sapling.SoundEmitter:PlaySound("dontstarve/wilson/plant_tree")
    end
end

local function seed_fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("wlom_tree_acorn")
    inst.AnimState:SetBuild("wlom_tree_acorn")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("deployedplant")
    inst:AddTag("treeseed")

    MakeInventoryFloatable(inst, "small", 0.15)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/wlom_tree_seed.xml"
    inst.components.inventoryitem.imagename = "wlom_tree_seed"

    inst:AddComponent("deployable")
    inst.components.deployable:SetDeployMode(DEPLOYMODE.PLANT)
    inst.components.deployable.ondeploy = ondeploy_seed

    MakeSmallBurnable(inst, TUNING.SMALL_BURNTIME)
    MakeSmallPropagator(inst)
    MakeHauntableLaunchAndIgnite(inst)

    return inst
end

function M.MakePrefabs()
    return Prefab("wlom_tree_sapling", sapling_fn, Config.ACORN_ASSETS, Config.SAPLING_PREFABS),
           Prefab("wlom_tree_seed", seed_fn, Config.ACORN_ASSETS, Config.SEED_PREFABS),
           MakePlacer("wlom_tree_seed_placer", "wlom_tree_acorn", "wlom_tree_acorn", "idle_planted")
end

return M