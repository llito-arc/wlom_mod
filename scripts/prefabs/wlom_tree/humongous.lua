local Config    = require("prefabs/wlom_tree/config")
local Garden    = require("prefabs/wlom_tree/garden")
local NightAura = require("prefabs/wlom_tree/night_aura")
local Ritual = require("prefabs/wlom_tree/ritual")

local M = {}

-- ==========================================
-- ASSETS, PREFABS Y CONSTANTES
-- ==========================================
local HUMONGOUS_ASSETS = {
    Asset("ANIM", "anim/wlom_tree_humongous.zip"),
    Asset("SCRIPT", "scripts/prefabs/canopyshadows.lua"),
}

local HUMONGOUS_PREFABS = { "wlom_tree_vine" }
for _, prefab_name in ipairs(Config.TREE_PREFABS or {}) do
    table.insert(HUMONGOUS_PREFABS, prefab_name)
end

local VINE_TAGS       = { "wlom_tree_vine" }
local GIANT_TREE_TAGS = { "wlom_tree_humongous" }

-- ==========================================
-- SISTEMA DE LIANAS (wlom_tree_vine)
-- ==========================================
local function SpawnOneVine(inst, start_empty)
    local stage = Config.STAGES.humongous
    local x, _, z = inst.Transform:GetWorldPosition()
    local min_d = stage.vine_min_dist or 6.5
    local max_d = stage.vine_max_dist or 15.0
    local min_spacing = stage.vine_min_spacing or 4.0

    for _ = 1, 16 do
        local dist = min_d + math.random() * (max_d - min_d)
        local offset = FindWalkableOffset(Vector3(x, 0, z), math.random() * TWOPI, dist, 8, true, false)
        if offset ~= nil then
            local vx, vz = x + offset.x, z + offset.z
            if TheSim:CountEntities(vx, 0, vz, min_spacing, VINE_TAGS) == 0 then
                local vine = SpawnPrefab(stage.vine_prefab or "wlom_tree_vine")
                if vine ~= nil then
                    vine.Transform:SetPosition(vx, 0, vz)
                    if start_empty and vine.components.pickable ~= nil then
                        vine.components.pickable:MakeEmpty()
                    end
                    vine:fall_down_fn()
                    vine.SoundEmitter:PlaySound("dontstarve/movement/foley/hidebush")
                    return vine
                end
            end
        end
    end
    return nil
end

-- Baja las lianas iniciales de forma escalonada la primera vez que existe el árbol
local function SpawnInitialVines(inst)
    if inst:HasTag("burnt") or inst._spawned_vines then
        return
    end
    inst._spawned_vines = true

    local count = Config.STAGES.humongous.vine_count or 5
    for i = 1, count do
        inst:DoTaskInTime(0.6 + i * 0.35, function()
            if inst:IsValid() and not inst:HasTag("burnt") then
                SpawnOneVine(inst, false)
            end
        end)
    end
end

-- Si alguna liana se quema o desaparece, repone una vacía tras el cooldown
local function TryRespawnMissingVine(inst)
    if inst:HasTag("burnt") or not inst._spawned_vines or inst.components.timer == nil then
        return
    end
    if inst.components.timer:TimerExists("vine_respawn_cd") then
        return
    end

    local stage = Config.STAGES.humongous
    local max_vines = stage.vine_count or 5
    local range = (stage.canopy_range or TUNING.SHADE_CANOPY_RANGE) + 2
    local x, _, z = inst.Transform:GetWorldPosition()
    local existing = TheSim:CountEntities(x, 0, z, range, VINE_TAGS)

    if existing < max_vines then
        SpawnOneVine(inst, true)
        inst.components.timer:StartTimer("vine_respawn_cd", stage.vine_respawn_cd or (TUNING.TOTAL_DAY_TIME * 2))
    end
end

-- Tira al suelo las lianas propias si el árbol se quema o se elimina
local function DropAllVines(inst)
    local stage = Config.STAGES.humongous
    local range = (stage.canopy_range or TUNING.SHADE_CANOPY_RANGE) + 2
    local x, _, z = inst.Transform:GetWorldPosition()
    local vines = TheSim:FindEntities(x, 0, z, range, VINE_TAGS)

    for _, vine in ipairs(vines) do
        if vine:IsValid() and vine.fall ~= nil then
            local vx, _, vz = vine.Transform:GetWorldPosition()
            local other_trees = TheSim:FindEntities(vx, 0, vz, range, GIANT_TREE_TAGS)
            local covered_by_other = false
            for _, t in ipairs(other_trees) do
                if t ~= inst and not t:HasTag("burnt") then
                    covered_by_other = true
                    break
                end
            end
            if not covered_by_other then
                vine:fall()
            end
        end
    end
end

-- ==========================================
-- CAÍDA ALEATORIA DE FRUTAS DESDE LA COPA
-- ==========================================
local function DropCanopyFruit(inst)
    local stage = Config.STAGES.humongous
    local x, _, z = inst.Transform:GetWorldPosition()

    local min_d = stage.fruit_drop_min_dist or 5.0
    local max_d = stage.fruit_drop_max_dist or 16.0
    local dist = min_d + math.random() * (max_d - min_d)

    local offset = FindWalkableOffset(Vector3(x, 0, z), math.random() * TWOPI, dist, 12, true, false)
    if offset == nil then
        return false
    end

    local fruit = SpawnPrefab(Config.FRUIT_PREFAB)
    if fruit == nil then
        return false
    end

    local sx, sz = x + offset.x, z + offset.z
    local drop_y = stage.fruit_drop_height or 14.0
    fruit.Transform:SetPosition(sx, drop_y, sz)

    if fruit.Physics ~= nil then
        fruit.Physics:SetVel(0, -1, 0)
    end

    -- Frescura aleatoria al caer desde lo alto
    if fruit.components.perishable ~= nil then
        local min_f = stage.fruit_drop_min_fresh or 0.25
        local max_f = stage.fruit_drop_max_fresh or 0.85
        fruit.components.perishable:SetPercent(min_f + math.random() * (max_f - min_f))
    end

    inst.SoundEmitter:PlaySound("dontstarve/movement/foley/hidebush")
    return true
end

local function TryDropCanopyFruit(inst)
    if inst:HasTag("burnt") or inst.components.timer == nil then
        return
    end
    if TheWorld.state.issummer and not TheWorld:HasTag("cave") then
        return
    end
    if inst.components.timer:TimerExists("fruit_drop_cd") then
        return
    end

    local stage = Config.STAGES.humongous
    local max_nearby = stage.fruit_drop_max_nearby or 5
    local radius = stage.canopy_range or stage.garden_radius or 22

    local x, y, z = inst.Transform:GetWorldPosition()
    local nearby = TheSim:FindEntities(x, y, z, radius, nil, { "INLIMBO", "FX" })
    local count = 0
    for _, ent in ipairs(nearby) do
        if (ent.prefab == Config.FRUIT_PREFAB or ent.prefab == "spoiled_food") and ent:IsValid() then
            count = count + (ent.components.stackable ~= nil and ent.components.stackable:StackSize() or 1)
        end
    end

    if count < max_nearby then
        DropCanopyFruit(inst)
    end

    local cd_min = stage.fruit_drop_cd_min or (TUNING.TOTAL_DAY_TIME * 0.6)
    local cd_max = stage.fruit_drop_cd_max or (TUNING.TOTAL_DAY_TIME * 1.4)
    inst.components.timer:StartTimer("fruit_drop_cd", cd_min + math.random() * (cd_max - cd_min))
end

-- ==========================================
-- COPA, RAYOS Y FUEGO
-- ==========================================
local function on_lightning_strike(inst)
    if inst:HasTag("burnt") or not inst:IsValid() then
        return
    end

    local x, y, z = inst.Transform:GetWorldPosition()
    Garden.SpawnDarkPuff(Vector3(x, y + 6, z))
    ShakeAllCameras(CAMERASHAKE.FULL, 0.2, 0.02, 0.15, inst, 12)
end

local function apply_burnt_state(inst)
    if inst._tick_task ~= nil then
        inst._tick_task:Cancel()
        inst._tick_task = nil
    end
    if inst.components.burnable ~= nil then
        inst.components.burnable:Extinguish()
    end

    -- Retirar componentes activos y efectos de copa
    inst:RemoveComponent("burnable")
    inst:RemoveComponent("propagator")
    inst:RemoveComponent("trader")
    inst:RemoveComponent("prototyper")
    inst:RemoveComponent("hauntable")
    inst:RemoveComponent("lightningblocker")
    inst:RemoveComponent("canopylightrays")
    inst:RemoveComponent("canopyshadows")
    inst._hascanopy:set(false)

    inst:RemoveTag("shadecanopy")
    inst:RemoveTag("shelter")
    inst:RemoveTag("wlom_darkness_shelter")
    inst:AddTag("burnt")

    if inst.Light ~= nil then
        inst.Light:Enable(false)
    end

    if inst.components.timer ~= nil then
        inst.components.timer:StopTimer("purify_fuel")
        inst.components.timer:StopTimer("fruit_drop_cd")
        inst.components.timer:StopTimer("vine_respawn_cd")
    end

    -- Aspecto carbonizado y caída de lianas
    inst.AnimState:SetSymbolLightOverride("flower", 0)
    inst.AnimState:SetMultColour(0.18, 0.18, 0.18, 1)
    inst.AnimState:Pause()
    DropAllVines(inst)

    MakeHauntableWork(inst)
    inst.components.lootdropper:SetChanceLootTable(Config.STAGES.humongous.burnt_loot)

    Ritual.UnregisterHumongous(inst)

    -- Deja el árbol talable de un golpe para limpiar las cenizas
    if inst.components.workable == nil then
        inst:AddComponent("workable")
    end
    inst.components.workable:SetWorkAction(ACTIONS.CHOP)
    inst.components.workable:SetWorkLeft(1)
    inst.components.workable:SetOnWorkCallback(nil)
    inst.components.workable:SetOnFinishCallback(Garden.OnDestroyBurnt)
end

local function on_burnt(inst)
    inst:DoTaskInTime(0.3, apply_burnt_state)
end

local function setup_burnable(inst)
    local stage = Config.STAGES.humongous

    if inst.components.burnable == nil then
        inst:AddComponent("burnable")
        inst.components.burnable:AddBurnFX("fire", Vector3(0, 0, 0))
    end
    inst.components.burnable:SetFXLevel(stage.burn_fx_level)
    inst.components.burnable:SetBurnTime(stage.burn_time)
    inst.components.burnable:SetOnIgniteFn(DefaultBurnFn)
    inst.components.burnable:SetOnExtinguishFn(DefaultExtinguishFn)
    inst.components.burnable:SetOnBurntFn(on_burnt)

    if inst.components.propagator == nil then
        inst:AddComponent("propagator")
    end
    inst.components.propagator.acceptsheat = false
    inst.components.propagator:SetOnFlashPoint(DefaultIgniteFn)
    inst.components.propagator.flashpoint = stage.flashpoint_base + math.random() * 5
    inst.components.propagator.decayrate = 0.5
    inst.components.propagator.propagaterange = stage.propagate_range
    inst.components.propagator.heatoutput = stage.heat_output
    inst.components.propagator.damagerange = stage.damage_range
    inst.components.propagator.damages = true
end

-- ==========================================
-- CICLO PERIÓDICO Y PERSISTENCIA
-- ==========================================
local function OnHumongousTick(inst)
    if inst:HasTag("burnt") or not inst:IsValid() then
        return
    end

    Garden.CheckPlayerVisit(inst)
    inst._space_clear = Garden.IsSpaceClear(inst)
    Garden.TryConsumeNearbyGem(inst)
    Garden.TryPurifyNearbyFuel(inst)
    Garden.TrySpawnDarkness(inst)
    Garden.TrySpawnGardenLife(inst)
    Garden.TrySpawnFlower(inst)
    TryDropCanopyFruit(inst)
    TryRespawnMissingVine(inst)
    Garden.UpdateTreeLight(inst)
    Garden.UpdateFlowerVisuals(inst)
end

local function on_save(inst, data)
    if inst:HasTag("burnt") or (inst.components.burnable ~= nil and inst.components.burnable:IsBurning()) then
        data.burnt = true
    end
    data.happiness_base = inst._happiness_base
    data.visited_today  = inst._visited_today
    data.neglect_days   = inst._neglect_days
    data.spawned_vines  = inst._spawned_vines
end

local function on_load(inst, data)
    if data == nil then
        return
    end

    inst._happiness_base = data.happiness_base or 0
    inst._visited_today  = data.visited_today or false
    inst._neglect_days   = data.neglect_days or 0
    inst._spawned_vines  = data.spawned_vines or false
    inst._space_clear    = Garden.IsSpaceClear(inst)

    if data.burnt or inst:HasTag("burnt") then
        apply_burnt_state(inst)
    else
        Garden.UpdateFlowerVisuals(inst)
        Garden.UpdateTreeLight(inst)
    end
end

local function on_remove_entity(inst)
    inst._hascanopy:set(false)
    DropAllVines(inst)
    Ritual.UnregisterHumongous(inst)
end

local function on_sleep(inst)
    local is_burning = inst.components.burnable ~= nil and inst.components.burnable:IsBurning()
    inst:RemoveComponent("burnable")
    inst:RemoveComponent("propagator")
    inst:RemoveComponent("inspectable")
    if is_burning then
        inst:AddTag("burnt")
    end
end

local function on_wake(inst)
    if inst:HasTag("burnt") then
        apply_burnt_state(inst)
    else
        setup_burnable(inst)
        Garden.UpdateFlowerVisuals(inst)
        Garden.UpdateTreeLight(inst)
    end

    if inst.components.inspectable == nil then
        inst:AddComponent("inspectable")
        inst.components.inspectable.getstatus = Garden.InspectTree
    end
end

-- ==========================================
-- CONSTRUCTOR DEL PREFAB
-- ==========================================
local function fn()
    local stage = Config.STAGES.humongous
    local canopy_range = stage.canopy_range or TUNING.SHADE_CANOPY_RANGE
    local canopy_tiles = math.floor(canopy_range / 4)

    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddDynamicShadow()
    inst.entity:AddLight()
    inst.entity:AddNetwork()

    -- Luz bioluminiscente nocturna
    inst.Light:SetColour(Config.LIGHT_COLOR[1], Config.LIGHT_COLOR[2], Config.LIGHT_COLOR[3])
    inst.Light:SetFalloff(Config.LIGHT_FALLOFF)
    inst.Light:SetIntensity(stage.light_intensity)
    inst.Light:SetRadius(stage.light_radius)
    inst.Light:Enable(false)

    -- Sombra base y AABB ampliado para evitar frustum culling en cámara
    inst.DynamicShadow:SetSize(9, 4.5)
    inst.entity:SetAABB(60, 20)

    MakeObstaclePhysics(inst, stage.physics_radius)
    inst:SetDeploySmartRadius(stage.physics_radius)
    local s = stage.scale or 1
    inst.Transform:SetScale(s, s, s)

    inst.MiniMapEntity:SetIcon("moon_tree.png")
    inst.MiniMapEntity:SetPriority(-1)

    inst:AddTag("plant")
    inst:AddTag("tree")
    inst:AddTag("shelter")
    inst:AddTag("shadecanopy")
    inst:AddTag("wlom_tree")
    inst:AddTag("wlom_tree_humongous")
    inst:AddTag("wlom_darkness_shelter")

    inst.AnimState:SetBank(stage.bank or "wlom_tree_humongous")
    inst.AnimState:SetBuild(stage.build or "wlom_tree_humongous")
    inst.AnimState:PlayAnimation(stage.sway_anim, true)

    -- Variables de red para cliente (aura nocturna y sombra de copa)
    inst._net_stage_id = net_tinybyte(inst.GUID, "wlom_tree_humongous._stage_id")
    inst._hascanopy    = net_bool(inst.GUID, "wlom_tree_humongous._hascanopy", "hascanopydirty")
    inst._hascanopy:set(true)

    -- Efectos exclusivos de cliente
    if not TheNet:IsDedicated() then
        NightAura.RegisterClient()

        inst:AddComponent("distancefade")
        inst.components.distancefade:Setup(15, 25)

        inst:AddComponent("canopyshadows")
        inst.components.canopyshadows.range = canopy_tiles

        inst:ListenForEvent("hascanopydirty", function()
            if not inst._hascanopy:value() then
                inst:RemoveComponent("canopyshadows")
            end
        end)
    end

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    -- Estado interno del servidor
    inst.size = "humongous"
    inst._net_stage_id:set(stage.id)
    inst._happiness_base = 0
    inst._visited_today  = true
    inst._neglect_days   = 0
    inst._spawned_vines  = false
    inst._space_clear    = Garden.IsSpaceClear(inst)

    inst.color = 0.85 + math.random() * 0.15
    inst.AnimState:SetMultColour(inst.color, inst.color, inst.color, 1)

    -- Rayos de luz y pararrayos de copa
    inst:AddComponent("canopylightrays")
    inst.components.canopylightrays.range = canopy_tiles

    inst:AddComponent("lightningblocker")
    inst.components.lightningblocker:SetBlockRange(canopy_range)
    inst.components.lightningblocker:SetOnLightningStrike(on_lightning_strike)

    -- Componentes base del árbol
    inst:AddComponent("inspectable")
    inst.components.inspectable.getstatus = Garden.InspectTree

    inst:AddComponent("lootdropper")
    inst.components.lootdropper:SetChanceLootTable(stage.burnt_loot)

    inst:AddComponent("timer")
    inst:ListenForEvent("timerdone", Garden.OnPurifyTimerDone)

    inst:AddComponent("prototyper")
    inst.components.prototyper.trees = TUNING.PROTOTYPER_TREES.WLOM_TREE

    setup_burnable(inst)

    Garden.SetupTrader(inst, function(target)
        target._space_clear = Garden.IsSpaceClear(target)
        Garden.UpdateFlowerVisuals(target)
    end)

    -- Helpers y eventos del mundo
    inst.DropCanopyFruit          = DropCanopyFruit
    inst.GetHappiness             = Garden.GetHappiness
    inst.GetDarknessShelterRadius = Garden.GetDarknessShelterRadius
    inst.PlaySpawnAnim = function(target)
        if stage.spawn_anim ~= nil then
            target.AnimState:PlayAnimation(stage.spawn_anim, false)
            target.AnimState:PushAnimation(stage.sway_anim, true)
        end
        target.SoundEmitter:PlaySound("dontstarve/forest/treeGrow")
    end

    inst:WatchWorldState("issummer", Garden.UpdateFlowerVisuals)
    inst:WatchWorldState("cycles", Garden.OnNewDay)
    inst:WatchWorldState("isnight", Garden.UpdateTreeLight)
    inst._tick_task = inst:DoPeriodicTask(Config.TICK_INTERVAL, OnHumongousTick, math.random() * Config.TICK_INTERVAL)

    Garden.UpdateFlowerVisuals(inst)
    Garden.UpdateTreeLight(inst)

    MakeHauntableIgnite(inst)
    MakeWaxablePlant(inst)

    inst.OnSave         = on_save
    inst.OnLoad         = on_load
    inst.OnRemoveEntity = on_remove_entity
    inst.OnEntitySleep  = on_sleep
    inst.OnEntityWake   = on_wake

    inst.AnimState:SetTime(math.random() * 0.5)
    inst:DoTaskInTime(0.5, SpawnInitialVines)

    Ritual.RegisterHumongous(inst)

    return inst
end

function M.MakePrefab()
    return Prefab("wlom_tree_humongous", fn, HUMONGOUS_ASSETS, HUMONGOUS_PREFABS)
end

return M