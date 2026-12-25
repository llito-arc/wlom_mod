--[[
    ESTRUCTURA DEL ÁRBOL DE GLOM (scripts/prefabs/wlom_tree/)
    -----------------------------------------------------------------------
    - wlom_tree.lua          : Archivo principal. Carga los módulos, gestiona
                               las fases short/normal/tall, evolución a gigante,
                               quemado, guardado/carga y exporta los prefabs.
    - wlom_tree/config.lua   : Constantes de equilibrio, colores, loot tables
                               y tabla STAGES.
    - wlom_tree/garden.lua   : Felicidad, visitas, cooldowns, consumo de gemas,
                               purificación, visuales de flores, luz nocturna,
                               spawn de darkness/ecosistema y candado gigante.
    - wlom_tree/sapling.lua  : Prefabs del brote (wlom_tree_sapling), semilla
                               (wlom_tree_seed) y su placer.
    - wlom_tree/humongous.lua: Prefab independiente de la fase gigante
                               (wlom_tree_humongous) con copa, sombra y rayos.
    - wlom_tree/vine.lua     : Prefab de las lianas colgantes (wlom_tree_vine).
    - wlom_tree/night_aura.lua: Efecto visual de noche local en cliente.
]]
require "prefabutil"

local Config      = require("prefabs/wlom_tree/config")
local Garden      = require("prefabs/wlom_tree/garden")
local Sapling     = require("prefabs/wlom_tree/sapling")
local NightAura   = require("prefabs/wlom_tree/night_aura")
local Humongous   = require("prefabs/wlom_tree/humongous")
local vine_prefab = require("prefabs/wlom_tree/vine")
local Ritual = require("prefabs/wlom_tree/ritual")

-- Lista de prefabs precargados por el árbol normal (incluyendo su evolución)
local TREE_PREFABS = { "wlom_tree_humongous", "wlom_ritual_shadow" }
for _, prefab_name in ipairs(Config.TREE_PREFABS or {}) do
    table.insert(TREE_PREFABS, prefab_name)
end

-- ==========================================
-- FÍSICAS Y FUEGO
-- ==========================================
local function UpdatePhysicsRadius(inst)
    local stage_id = inst._net_stage_id ~= nil and inst._net_stage_id:value() or Config.STAGES.tall.id
    local stage = Config.STAGE_BY_ID[stage_id] or Config.STAGES.tall
    if inst.Physics ~= nil then
        inst.Physics:SetCylinder(stage.physics_radius, 2)
    end
end

local function apply_burnt_state(inst)
    if inst._tick_task ~= nil then
        inst._tick_task:Cancel()
        inst._tick_task = nil
    end
    if inst._fruit_fx_task ~= nil then
        inst._fruit_fx_task:Cancel()
        inst._fruit_fx_task = nil
    end
    if inst.components.burnable ~= nil then
        inst.components.burnable:Extinguish()
    end

    -- Ocultar fruta y retirar componentes activos
    inst:RemoveComponent("pickable")
    inst.AnimState:HideSymbol("fruit")
    inst.AnimState:SetSymbolLightOverride("fruit", 0)

    inst:RemoveComponent("burnable")
    inst:RemoveComponent("propagator")
    inst:RemoveComponent("trader")
    inst:RemoveComponent("prototyper")
    inst:RemoveComponent("hauntable")
    MakeHauntableWork(inst)

    inst:RemoveTag("shelter")
    inst:RemoveTag("wlom_darkness_shelter")
    inst:AddTag("burnt")
    Ritual.StopRitual(inst)

    if inst.Light ~= nil then
        inst.Light:Enable(false)
    end
    if inst.components.timer ~= nil then
        inst.components.timer:StopTimer("purify_fuel")
    end

    -- Aspecto carbonizado
    inst.AnimState:SetSymbolLightOverride("flower", 0)
    inst.AnimState:SetMultColour(0.18, 0.18, 0.18, 1)
    inst.AnimState:Pause()

    inst.components.lootdropper:SetChanceLootTable(Garden.GetStageData(inst).burnt_loot)

    -- Deja el tronco talable de un golpe para limpiar las cenizas
    if inst.components.workable == nil then
        inst:AddComponent("workable")
    end
    inst.components.workable:SetWorkAction(ACTIONS.CHOP)
    inst.components.workable:SetWorkLeft(1)
    inst.components.workable:SetOnWorkCallback(nil)
    inst.components.workable:SetOnFinishCallback(Garden.OnDestroyBurnt)
end

local function on_tree_burnt(inst)
    inst:DoTaskInTime(0.3, apply_burnt_state)
end

local function setup_burnable(inst)
    local stage = Garden.GetStageData(inst)

    if inst.components.burnable == nil then
        inst:AddComponent("burnable")
        inst.components.burnable:AddBurnFX("fire", Vector3(0, 0, 0))
    end
    inst.components.burnable:SetFXLevel(stage.burn_fx_level)
    inst.components.burnable:SetBurnTime(stage.burn_time)
    inst.components.burnable:SetOnIgniteFn(DefaultBurnFn)
    inst.components.burnable:SetOnExtinguishFn(DefaultExtinguishFn)
    inst.components.burnable:SetOnBurntFn(on_tree_burnt)

    if inst.components.propagator == nil then
        inst:AddComponent("propagator")
    end
    inst.components.propagator.acceptsheat = true
    inst.components.propagator:SetOnFlashPoint(DefaultIgniteFn)
    inst.components.propagator.flashpoint = stage.flashpoint_base + math.random() * 5
    inst.components.propagator.decayrate = 0.5
    inst.components.propagator.propagaterange = stage.propagate_range
    inst.components.propagator.heatoutput = stage.heat_output
    inst.components.propagator.damagerange = stage.damage_range
    inst.components.propagator.damages = true
end

-- ==========================================
-- FRUTAS, FASES Y EVOLUCIÓN A GIGANTE
-- ==========================================
local function UpdateFruitPause(inst)
    if inst.components.pickable == nil or inst:HasTag("burnt") then
        return
    end
    local is_summer_sun = TheWorld.state.issummer and not TheWorld:HasTag("cave")
    if is_summer_sun then
        inst.components.pickable:Pause()
    else
        inst.components.pickable:Resume()
    end
end

local function setup_pickable(inst, stage, start_empty)
    if inst.components.pickable == nil then
        inst:AddComponent("pickable")
        inst.components.pickable.picksound = "dontstarve/wilson/pickup_plants"
        inst.components.pickable.onpickedfn = function(target)
            Garden.UpdateFruitVisuals(target, false)
        end
        inst.components.pickable.onregenfn = function(target)
            Garden.PlayFruitSpawnFX(target)
        end
        inst.components.pickable.makeemptyfn = function(target)
            Garden.UpdateFruitVisuals(target, false)
        end
        inst.components.pickable:SetUp(Config.FRUIT_PREFAB, Config.FRUIT_REGROW_TIME, stage.fruit_amount)
        if start_empty then
            inst.components.pickable:MakeEmpty()
        end
    else
        inst.components.pickable.numtogive = stage.fruit_amount
    end

    UpdateFruitPause(inst)
    Garden.UpdateFruitVisuals(inst)
end

local function SetStage(inst, stage_name, play_spawn)
    local stage = Config.STAGES[stage_name] or Config.STAGES.tall
    inst.size = stage_name
    inst._net_stage_id:set(stage.id)
    UpdatePhysicsRadius(inst)
    setup_burnable(inst)
    inst.components.lootdropper:SetChanceLootTable(stage.burnt_loot)
    inst:AddTag("shelter")

    if play_spawn then
        inst.AnimState:PlayAnimation(stage.spawn_anim, false)
        inst.AnimState:PushAnimation(stage.sway_anim, true)
        inst.SoundEmitter:PlaySound("dontstarve/forest/treeGrow")
    else
        inst.AnimState:PlayAnimation(stage.sway_anim, true)
    end

    Garden.UpdateFlowerVisuals(inst)
    Garden.UpdateTreeLight(inst)
    setup_pickable(inst, stage, play_spawn and stage_name == "short")
end

-- Sustituye el árbol tall por el prefab independiente wlom_tree_humongous
local function EvolveToHumongous(inst)
    if inst:HasTag("burnt") or not inst:IsValid() then
        return nil
    end

    local x, y, z = inst.Transform:GetWorldPosition()
    Ritual.StopRitual(inst)
    Ritual.RelocateNearbyEntities(inst)
    local giant = SpawnPrefab("wlom_tree_humongous")
    if giant == nil then
        return nil
    end

    giant.Transform:SetPosition(x, y, z)
    giant._happiness_base = inst._happiness_base or Config.HAPPINESS_MAX
    giant._visited_today  = inst._visited_today
    giant._neglect_days   = inst._neglect_days or 0
    giant._space_clear    = Garden.IsSpaceClear(giant)

    if giant.PlaySpawnAnim ~= nil then
        giant:PlaySpawnAnim()
    end
    Garden.UpdateFlowerVisuals(giant)
    Garden.UpdateTreeLight(giant)
    Garden.SpawnDarkPuff(Vector3(x, y, z))

    inst:Remove()
    return giant
end

local function CheckTreeGrowth(inst)
    local stage = Garden.GetStageData(inst)
    if stage.next_stage ~= nil
        and (inst._night_progress or 0) >= stage.night_time
        and Garden.GetHappiness(inst) >= Config.HAPPINESS_MAX
    then
        if stage.next_stage == "humongous" then
            if Garden.CanEvolveToHumongous(inst) then
                EvolveToHumongous(inst)
            end
        else
            inst._night_progress = 0
            SetStage(inst, stage.next_stage, true)
        end
    end
end

-- ==========================================
-- CICLO PERIÓDICO Y PERSISTENCIA
-- ==========================================
local function OnTreeTick(inst)
    if inst:HasTag("burnt") or not inst:IsValid() then
        return
    end

    Garden.CheckPlayerVisit(inst)
    inst._space_clear = Garden.IsSpaceClear(inst)
    Garden.TryConsumeNearbyGem(inst)
    Garden.TryPurifyNearbyFuel(inst)

    local stage = Garden.GetStageData(inst)
    local is_night_or_cave = TheWorld.state.isnight or TheWorld:HasTag("cave")
    if stage.next_stage ~= nil and is_night_or_cave then
        inst._night_progress = math.min(stage.night_time, (inst._night_progress or 0) + Config.TICK_INTERVAL)
    end

    Garden.TrySpawnDarkness(inst)
    Garden.TrySpawnGardenLife(inst)
    Garden.TrySpawnFlower(inst)
    Garden.UpdateTreeLight(inst)
    Garden.UpdateFlowerVisuals(inst)
    Ritual.TryStartRitual(inst)
    CheckTreeGrowth(inst)
end

local function on_save(inst, data)
    if inst:HasTag("burnt") or (inst.components.burnable ~= nil and inst.components.burnable:IsBurning()) then
        data.burnt = true
    end
    Ritual.OnSave(inst, data)
    data.size               = inst.size
    data.happiness_base     = inst._happiness_base
    data.night_progress     = inst._night_progress
    data.visited_today      = inst._visited_today
    data.neglect_days       = inst._neglect_days
    data.humongous_unlocked = inst._humongous_unlocked
    data.humongous_req      = inst._humongous_req
end

local function on_load(inst, data)
    if data == nil then
        return
    end
    Ritual.OnLoad(inst, data)
    inst._happiness_base     = data.happiness_base or 0
    inst._night_progress     = data.night_progress or 0
    inst._visited_today      = data.visited_today or false
    inst._neglect_days       = data.neglect_days or 0
    inst._humongous_unlocked = data.humongous_unlocked or false
    inst._humongous_req      = data.humongous_req or {}
    inst._space_clear        = Garden.IsSpaceClear(inst)

    SetStage(inst, Config.STAGES[data.size] ~= nil and data.size or "tall", false)

    if data.burnt or inst:HasTag("burnt") then
        apply_burnt_state(inst)
    end
end

local function on_sleep(inst)
    local is_burning = inst.components.burnable ~= nil and inst.components.burnable:IsBurning()
    inst:RemoveComponent("burnable")
    inst:RemoveComponent("propagator")
    inst:RemoveComponent("inspectable")
    if inst._ritual_active then Ritual.FailRitual(inst) end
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
-- CONSTRUCTOR DE PREFABS (short / normal / tall)
-- ==========================================
local function make_tree(name, default_stage_name)
    local default_stage = Config.STAGES[default_stage_name] or Config.STAGES.tall

    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddSoundEmitter()
        inst.entity:AddMiniMapEntity()
        inst.entity:AddLight()
        inst.entity:AddNetwork()

        -- Luz bioluminiscente nocturna
        inst.Light:SetColour(Config.LIGHT_COLOR[1], Config.LIGHT_COLOR[2], Config.LIGHT_COLOR[3])
        inst.Light:SetFalloff(Config.LIGHT_FALLOFF)
        inst.Light:SetIntensity(default_stage.light_intensity)
        inst.Light:SetRadius(default_stage.light_radius)
        inst.Light:Enable(false)

        MakeObstaclePhysics(inst, default_stage.physics_radius)
        inst:SetDeploySmartRadius(DEPLOYSPACING_RADIUS[DEPLOYSPACING.PLACER_DEFAULT] / 2)

        inst.MiniMapEntity:SetIcon("moon_tree.png")
        inst.MiniMapEntity:SetPriority(-1)

        inst:AddTag("plant")
        inst:AddTag("tree")
        inst:AddTag("shelter")
        inst:AddTag("wlom_tree")
        inst:AddTag("wlom_darkness_shelter")

        inst.AnimState:SetBank("wlom_tree")
        inst.AnimState:SetBuild("wlom_tree")
        inst:SetPrefabName("wlom_tree")

        inst._net_stage_id = net_tinybyte(inst.GUID, "wlom_tree._stage_id", "wlom_tree_size_dirty")
        inst:ListenForEvent("wlom_tree_size_dirty", UpdatePhysicsRadius)

        if not TheNet:IsDedicated() then
            NightAura.RegisterClient()
        end

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        -- Estado interno del servidor
        inst.color = 0.85 + math.random() * 0.15
        inst.AnimState:SetMultColour(inst.color, inst.color, inst.color, 1)

        inst._happiness_base     = 0
        inst._night_progress     = 0
        inst._visited_today      = true
        inst._neglect_days       = 0
        inst._humongous_unlocked = false
        inst._humongous_req      = {}
        inst._space_clear        = Garden.IsSpaceClear(inst)

        -- Componentes principales
        inst:AddComponent("inspectable")
        inst.components.inspectable.getstatus = Garden.InspectTree

        inst:AddComponent("lootdropper")
        inst:AddComponent("timer")
        inst:ListenForEvent("timerdone", Garden.OnPurifyTimerDone)

        inst:AddComponent("prototyper")
        inst.components.prototyper.trees = TUNING.PROTOTYPER_TREES.WLOM_TREE

        Garden.SetupTrader(inst, function(target)
            target._space_clear = Garden.IsSpaceClear(target)
            Garden.UpdateFlowerVisuals(target)
            CheckTreeGrowth(target)
        end)

        inst.SetStage = SetStage
        SetStage(inst, default_stage_name, false)

        -- Eventos del mundo y tick periódico
        inst:WatchWorldState("issummer", function(target)
            Garden.UpdateFlowerVisuals(target)
            UpdateFruitPause(target)
        end)
        inst:WatchWorldState("cycles", Garden.OnNewDay)
        inst:WatchWorldState("isnight", Garden.UpdateTreeLight)
        inst._tick_task = inst:DoPeriodicTask(Config.TICK_INTERVAL, OnTreeTick, math.random() * Config.TICK_INTERVAL)

        -- Helpers públicos y consola de pruebas
        inst.GetHappiness             = Garden.GetHappiness
        inst.GetDarknessShelterRadius = Garden.GetDarknessShelterRadius
        inst.CheckTreeGrowth          = CheckTreeGrowth
        inst.EvolveToHumongous        = EvolveToHumongous
        inst.UnlockHumongous          = Garden.UnlockHumongousEvolution
        inst.ForceGrow = function(target)
            local stage = Garden.GetStageData(target)
            target._happiness_base = Config.HAPPINESS_MAX
            target._space_clear = true
            if stage.next_stage == "humongous" then
                return EvolveToHumongous(target)
            elseif stage.next_stage ~= nil then
                target._night_progress = 0
                SetStage(target, stage.next_stage, true)
            else
                Garden.UpdateFlowerVisuals(target)
            end
        end

        MakeHauntableIgnite(inst)
        MakeWaxablePlant(inst)

        inst.OnSave = on_save
        inst.OnLoad = on_load
        inst.OnLoadPostPass = function(target)
            UpdateFruitPause(target)
            Garden.UpdateFruitVisuals(target)
        end
        inst.OnEntitySleep = on_sleep
        inst.OnEntityWake  = on_wake

        inst.AnimState:SetTime(math.random() * 0.5)

        return inst
    end

    return Prefab(name, fn, Config.TREE_ASSETS, TREE_PREFABS)
end

-- ==========================================
-- EXPORTACIÓN DE TODOS LOS PREFABS DEL ÁRBOL
-- ==========================================
local sapling_prefab, seed_prefab, seed_placer = Sapling.MakePrefabs()
local humongous_prefab = Humongous.MakePrefab()
local ritual_shadow_prefab = Ritual.MakePrefab()

return make_tree("wlom_tree", "tall"),
       make_tree("wlom_tree_short", "short"),
       make_tree("wlom_tree_normal", "normal"),
       make_tree("wlom_tree_tall", "tall"),
       humongous_prefab,
       vine_prefab,
       sapling_prefab,
       seed_prefab,
       seed_placer,
       ritual_shadow_prefab