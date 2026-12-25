local Config = require("prefabs/wlom_tree/config")

local assets =
{
    Asset("ANIM", "anim/wlom_tree_vine.zip"),
}

local prefabs =
{
    Config.FRUIT_PREFAB,
    "ash",
}

local BURN_DURATION = 2

local function OnStartBurnAnim(inst)
    inst.persists = false

    if inst.components.inspectable ~= nil then
        inst:RemoveComponent("inspectable")
    end
    if inst.components.pickable ~= nil then
        inst:RemoveComponent("pickable")
    end

    inst.components.burnable:SetOnExtinguishFn(inst.Remove)

    inst.AnimState:PlayAnimation("burn")
    inst:ListenForEvent("animover", inst.Remove)

    local theta = math.random() * TWOPI
    local spd = math.random() * 2
    local ash = SpawnPrefab("ash")
    if ash ~= nil then
        ash.Transform:SetPosition(inst.Transform:GetWorldPosition())
        ash.Physics:SetVel(math.cos(theta) * spd, 8 + math.random() * 4, math.sin(theta) * spd)
    end
end

local function OnExtinguishNotFinishedBurning(inst)
    if inst.burn_anim_task ~= nil then
        inst.burn_anim_task:Cancel()
        inst.burn_anim_task = nil
    end
end

local function OnIgnite(inst)
    inst.burn_anim_task = inst:DoTaskInTime(BURN_DURATION, OnStartBurnAnim)
    inst.components.burnable:SetOnExtinguishFn(OnExtinguishNotFinishedBurning)
end

local function falldown(inst)
    inst.AnimState:PlayAnimation("spawn", false)
    if inst.components.pickable ~= nil and inst.components.pickable:CanBePicked() then
        inst.AnimState:PushAnimation("idle_fruit", true)
    else
        inst.AnimState:PushAnimation("idle_nofruit", true)
    end
end

local function onpicked(inst)
    inst.AnimState:PlayAnimation("harvest", false)
    inst.AnimState:PushAnimation("idle_nofruit", true)
end

local function makeempty(inst)
    inst.AnimState:Hide("fig")
    inst.AnimState:PlayAnimation("idle_nofruit", true)
end

local function makefull(inst)
    inst.AnimState:Show("fig")
    if POPULATING then
        inst.AnimState:PlayAnimation("idle_fruit", true)
    else
        inst.AnimState:PlayAnimation("fruit_grow", false)
        inst.AnimState:PushAnimation("idle_fruit", true)
    end
end

local function fall(inst)
    if inst._falling then
        return
    end
    inst._falling = true
    inst.persists = false

    local x, _, z = inst.Transform:GetWorldPosition()
    local onland = TheWorld.Map:IsVisualGroundAtPoint(x, 0, z) or TheWorld.Map:GetPlatformAtPoint(x, z)
    if onland then
        inst.AnimState:PlayAnimation("fall_land", false)
        inst:ListenForEvent("animover", function() ErodeAway(inst) end)
    else
        inst.AnimState:PlayAnimation("fall_ocean", false)
        inst:ListenForEvent("animover", inst.Remove)
    end

    inst:DoTaskInTime(19 * FRAMES, function()
        if inst.components.pickable ~= nil and inst.components.pickable:CanBePicked() then
            local px, _, pz = inst.Transform:GetWorldPosition()
            inst.components.pickable:MakeEmpty()
            local product = SpawnPrefab(inst.components.pickable.product)
            if product ~= nil then
                product.Transform:SetPosition(px, 0, pz)
            end
        end
    end)
end

local function onloadpostpass(inst)
    local frames = inst.AnimState:GetCurrentAnimationNumFrames()
    if frames > 0 then
        inst.AnimState:SetFrame(math.random(frames) - 1)
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddDynamicShadow()
    inst.entity:AddNetwork()

    inst.DynamicShadow:SetSize(1.5, 0.75)

    inst.AnimState:SetBank("wlom_tree_vine")
    inst.AnimState:SetBuild("wlom_tree_vine")
    inst.AnimState:PlayAnimation("idle_fruit", true)

    inst:AddTag("hangingvine")
    inst:AddTag("flying")
    inst:AddTag("NOBLOCK")
    inst:AddTag("wlom_tree_vine")
    inst:AddTag("high_dolongaction")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    local stage = Config.STAGES.humongous
    local regrow_time = stage.vine_regrow_time or (TUNING.TOTAL_DAY_TIME * 3)

    inst.fall_down_fn = falldown
    inst.fall = fall
    inst.OnLoadPostPass = onloadpostpass

    inst:AddComponent("inspectable")

    inst:AddComponent("pickable")
    inst.components.pickable.picksound = "dontstarve/wilson/harvest_berries"
    inst.components.pickable.onpickedfn = onpicked
    inst.components.pickable.makeemptyfn = makeempty
    inst.components.pickable.makefullfn = makefull
    inst.components.pickable:SetUp(Config.FRUIT_PREFAB, regrow_time)
    inst.components.pickable.max_cycles = nil

    MakeSmallBurnable(inst, nil, nil, nil, "swap_fire")
    inst.components.burnable.fxdata[1].prefab = "character_fire"
    inst.components.burnable.fxdata[1].followaschild = true
    inst.components.burnable:SetFXOffset(0, 1, 0)
    inst.components.burnable:SetBurnTime(BURN_DURATION + 5)
    inst.components.burnable:SetOnIgniteFn(OnIgnite)
    inst.components.burnable:SetOnBurntFn(inst.Remove)
    MakeSmallPropagator(inst)

    MakeHauntableIgnite(inst)

    return inst
end

return Prefab("wlom_tree_vine", fn, assets, prefabs)