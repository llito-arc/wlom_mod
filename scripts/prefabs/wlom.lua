local MakePlayerCharacter = require "prefabs/player_common"
local WlomVisuals = require "modmain/wlom_visuals"
local WlomFins = require "modmain/wlom_fins"
local WlomNightVision = require "modmain/wlom_nightvision"

local assets = {
    Asset("SCRIPT", "scripts/prefabs/player_common.lua"),
}

-- ===========================================================================
--                     SECTION 1: CONFIGURATION (TUNING)
-- ===========================================================================

-- Stats base
TUNING.WLOM_HEALTH = 150
TUNING.WLOM_HUNGER = 100
TUNING.WLOM_SANITY = 200
TUNING.WLOM_WATERPROOFNESS = 0.60 -- 60% de resistencia natural a la humedad

-- Barrera mágica (escudo a aliados y a sí mismo)
TUNING.WLOM_SHIELD_SANITY_COST = 20         -- Coste inicial al invocar
TUNING.WLOM_SHIELD_UPKEEP = 25 / 60         -- Drenaje por segundo mientras está activa
TUNING.WLOM_SHIELD_MIN_SANITY_PCT = 0.20    -- Bloqueado por debajo del 20% de cordura
TUNING.WLOM_SHIELD_COOLDOWN = 10
TUNING.WLOM_SHIELD_DURATION = 30
TUNING.WLOM_SHIELD_HP = 400
TUNING.WLOM_SHIELD_HIT_FLAT = 30
TUNING.WLOM_SHIELD_HIT_MULT = 0.75
TUNING.WLOM_SHIELD_RANGE = 12
TUNING.WLOM_SHIELD_LEASH_RANGE = 25        -- Distancia máxima respecto a Glom antes de que la barrera se disipe
TUNING.WLOM_SHIELD_KNOCKBACK_RADIUS = 5.0

-- Darkness spawner
TUNING.WLOM_DARKNESS_SPAWN_INTERVAL = 5
TUNING.WLOM_DARKNESS_MAX_LIGHT      = 0.45
TUNING.WLOM_DARKNESS_MIN_CHANCE     = 0.05
TUNING.WLOM_DARKNESS_MAX_CHANCE     = 0.35
TUNING.WLOM_DARKNESS_MAX_NEARBY     = 5

-- Visión nocturna
TUNING.WLOM_NIGHTVISION_SANITY_THRESHOLD = 0.50 -- Activa con 50% o más de cordura
TUNING.WLOM_NIGHTVISION_OFF_LIGHT = 0.55        -- Se apaga si hay buena luz (>= 0.55)
TUNING.WLOM_NIGHTVISION_ON_LIGHT = 0.35         -- Se enciende al entrar en oscuridad (<= 0.35)

-- Sensibilidad a la luz y regeneración en oscuridad (valores por segundo)
TUNING.WLOM_SUN_SANITY_DRAIN = -3 / 60           -- Drenaje máximo a pleno sol (-3/min)
TUNING.WLOM_CLOSE_LIGHT_SANITY_DRAIN = -1.5 / 60 -- Drenaje ligero muy cerca de luz de noche/cuevas (-1.5/min)
TUNING.WLOM_DARKNESS_SANITY_REGEN = 10 / 60      -- Regeneración máxima en oscuridad total (+10/min)

TUNING.WLOM_DARKNESS_THRESHOLD = 0.45            -- Por debajo de esta luz empieza a recuperar cordura
TUNING.WLOM_CLOSE_LIGHT_THRESHOLD = 0.55         -- Por encima de esta luz (noche/cuevas) empieza a drenar

-- Multiplicadores de mitigación diurna (se acumulan entre sí)
TUNING.WLOM_LIGHT_DUSK_MULT = 0.40               -- Al atardecer (60% menos)
TUNING.WLOM_LIGHT_SHELTER_MULT = 0.35            -- Bajo árboles o paraguas (65% menos)
TUNING.WLOM_LIGHT_WEATHER_MULT = 0.50            -- Bajo lluvia o nieve (50% menos)

-- Afinidad a las sombras y miedo
TUNING.WLOM_SHADOW_SPEED_MAX = 1.40              -- Hasta +40% de velocidad en sombras
TUNING.WLOM_MONSTER_SANITY_MULT = 1.25           -- +25% drenaje de cordura cerca de monstruos

-- Telekinesis
TUNING.WLOM_TK_MIN_SANITY = 20
TUNING.WLOM_TK_BOSS_SLOW_MULT = 0.55             -- Ralentiza jefes al 55% de su velocidad

-- Configuración por categoría:
-- drag_range: radio máximo al que puedes arrastrar el objetivo
-- max_range: distancia máxima para agarrar o mantener el enlace
-- lerp_speed: velocidad de seguimiento (45 = casi instantáneo, 5 = pesado)
TUNING.WLOM_TK_MODES = {
    item = {
        drag_range = 18,
        max_range = 22,
        lerp_speed = 45,
        sanity_drain = 1,
        move_mult = 1.0,
        hover_y = 1.15,
    },
    heavy = {
        drag_range = 7,
        max_range = 10,
        lerp_speed = 5,
        sanity_drain = 3,
        move_mult = 0.65,
        hover_y = 0.55,
    },
    structure = {
        drag_range = 8,
        max_range = 11,
        lerp_speed = 7,
        sanity_drain = 2,
        move_mult = 0.70,
        hover_y = 0.45,
    },
    mob = {
        drag_range = 8,
        max_range = 11,
        lerp_speed = 7,
        sanity_drain = 3,
        move_mult = 0.85,
        hover_y = 1.15,
    },
    boss = {
        drag_range = 0,
        max_range = 11,
        lerp_speed = 0,
        sanity_drain = 4,
        move_mult = 0.65,
        hover_y = 0,
    },
}

-- Lista blanca compartida (servidor + cliente) de estructuras movibles
TUNING.WLOM_MOVABLE_STRUCTURES = {
    -- Almacenamiento y cocina
    treasurechest = true, dragonflychest = true, magician_chest = true, terrariumchest = true,
    icebox = true, saltbox = true, cookpot = true,
    portablecookpot = true, portablespicer = true, portableblender = true,
    meatrack = true, compostingbin = true,

    -- Ciencia, magia y estaciones
    researchlab = true, researchlab2 = true, researchlab3 = true, researchlab4 = true,
    cartographydesk = true, sculptingtable = true, madscience_lab = true,
    bookstation = true, tacklestation = true, beefalo_groomer = true,
    trophyscale_fish = true, trophyscale_oversizedveggies = true,

    -- Utilidad de base y defensa
    firepit = true, coldfirepit = true, birdcage = true, beebox = true,
    lightning_rod = true, firesuppressor = true, rainometer = true, winterometer = true,
    tent = true, siestahut = true, resurrectionstatue = true, eyeturret = true,
    sisturn = true, winona_catapult = true, winona_spotlight = true,
    winona_battery_low = true, winona_battery_high = true,
    mushroom_farm = true, dragonflyfurnace = true, saltlick = true,
    saltlick_improved = true, scarecrow = true,

    -- Plantas y granja (trasplantables)
    grass = true, sapling = true, sapling_moon = true,
    berrybush = true, berrybush2 = true, berrybush_juicy = true,
    rock_avocado_bush = true, bananabush = true, monkeytail = true,
    marsh_bush = true, lureplant = true,

    -- Decoración y luz
    minisign = true, homesign = true, endtable = true, wardrobe = true,
    sewing_mannequin = true, pottedfern = true, succulent_potted = true,
    mushroom_light = true, mushroom_light2 = true, winter_treestand = true,
    table_winters_feast = true, pighead = true, mermhead = true,
}

-- Inventario inicial
TUNING.GAMEMODE_STARTING_ITEMS.DEFAULT.WLOM = {
    "flint",
    "flint",
    "twigs",
    "twigs",
}

local start_inv = {}
for k, v in pairs(TUNING.GAMEMODE_STARTING_ITEMS) do
    start_inv[string.lower(k)] = v.WLOM
end
local prefabs = FlattenTree(start_inv, true)

-- ===========================================================================
--                         SECTION 2: CORE PASSIVES
-- ===========================================================================

-- [[ 2.1: Afinidad a la oscuridad y sensibilidad a la luz ]]
local function CustomSanityFn(inst)
    local light = inst.LightWatcher ~= nil and inst.LightWatcher:GetLightValue() or 0
    local in_cave = TheWorld:HasTag("cave")

    -- Noche o Cuevas: regenera en oscuridad, drena ligeramente muy cerca de la luz
    if in_cave or TheWorld.state.isnight then
        if light < TUNING.WLOM_DARKNESS_THRESHOLD then
            local darkness = 1 - (light / TUNING.WLOM_DARKNESS_THRESHOLD)
            return TUNING.WLOM_DARKNESS_SANITY_REGEN * math.clamp(darkness, 0, 1)

        elseif light > TUNING.WLOM_CLOSE_LIGHT_THRESHOLD then
            local intensity = (light - TUNING.WLOM_CLOSE_LIGHT_THRESHOLD) / (1 - TUNING.WLOM_CLOSE_LIGHT_THRESHOLD)
            return TUNING.WLOM_CLOSE_LIGHT_SANITY_DRAIN * math.clamp(intensity, 0, 1)
        end

        return 0
    end

    -- Día o Atardecer en superficie
    local mult = 1.0

    if TheWorld.state.isdusk then
        mult = mult * TUNING.WLOM_LIGHT_DUSK_MULT
    end

    if inst.components.sheltered ~= nil and inst.components.sheltered.sheltered then
        mult = mult * TUNING.WLOM_LIGHT_SHELTER_MULT
    end

    if TheWorld.state.israining or TheWorld.state.issnowing then
        mult = mult * TUNING.WLOM_LIGHT_WEATHER_MULT
    end

    local light_factor = math.clamp(light, 0, 1)
    return TUNING.WLOM_SUN_SANITY_DRAIN * mult * light_factor
end

-- [[ 2.3: Afinidad a las sombras (velocidad escalable en oscuridad) ]]
local function UpdateShadowAffinity(inst)
    if not inst:IsValid() or inst:HasTag("playerghost") then
        return
    end

    local light = inst.LightWatcher ~= nil and inst.LightWatcher:GetLightValue() or 1
    local in_dark_phase = TheWorld:HasTag("cave") or TheWorld.state.isnight

    if inst.components.locomotor ~= nil then
        if in_dark_phase and light < TUNING.WLOM_DARKNESS_THRESHOLD then
            local darkness = math.clamp(1 - (light / TUNING.WLOM_DARKNESS_THRESHOLD), 0, 1)
            local speed_mult = 1 + (TUNING.WLOM_SHADOW_SPEED_MAX - 1) * darkness
            inst.components.locomotor:SetExternalSpeedMultiplier(inst, "wlom_shadow_speed", speed_mult)
        else
            inst.components.locomotor:RemoveExternalSpeedMultiplier(inst, "wlom_shadow_speed")
        end
    end

    WlomNightVision.Update(inst)
end

-- ===========================================================================
--                     SECTION 3: LIFECYCLE & NETWORK
-- ===========================================================================

local function StartGlomSystems(inst)
    if inst._shadow_task == nil then
        inst._shadow_task = inst:DoPeriodicTask(0.25, UpdateShadowAffinity)
    end
    UpdateShadowAffinity(inst)
    if inst.components.wlom_darkness_spawner ~= nil then
        inst.components.wlom_darkness_spawner:Start()
    end
end

local function StopGlomSystems(inst)
    if inst._shadow_task ~= nil then
        inst._shadow_task:Cancel()
        inst._shadow_task = nil
    end

    if inst.components.wlom_telekinesis ~= nil then
        inst.components.wlom_telekinesis:Stop()
    end

    if inst.components.locomotor ~= nil then
        inst.components.locomotor:RemoveExternalSpeedMultiplier(inst, "wlom_shadow_speed")
    end

    if inst.components.wlom_darkness_spawner ~= nil then
        inst.components.wlom_darkness_spawner:Stop()
    end

    WlomNightVision.Update(inst)
end

local function onload(inst, data)
    inst:ListenForEvent("ms_respawnedfromghost", StartGlomSystems)
    inst:ListenForEvent("ms_becameghost", StopGlomSystems)

    if inst:HasTag("playerghost") then
        StopGlomSystems(inst)
    else
        StartGlomSystems(inst)
    end
end

local function onnewspawn(inst)
    onload(inst, {})
end

local function OnTelekinesisDirty(inst)
    if inst.components.wlom_tk_client ~= nil then
        inst.components.wlom_tk_client:Refresh()
    end
end

-- ===========================================================================
--                     SECTION 4: CHARACTER INITIALIZATION
-- ===========================================================================

local function common_postinit(inst)
    inst.MiniMapEntity:SetIcon("wlom.tex")
    inst:AddTag("wlom")

    -- Capas visuales extra (aleta trasera + espejo de cabeza UP)
    WlomFins.CommonPostInit(inst)

    -- Red: Telekinesis
    inst._net_telekinesis = net_bool(inst.GUID, "wlom.telekinesis", "wlom_tkdirty")
    inst._net_tk_target = net_entity(inst.GUID, "wlom.tk_target", "wlom_tkdirty")
    inst:ListenForEvent("wlom_tkdirty", OnTelekinesisDirty)

    if not TheNet:IsDedicated() then
        inst:AddComponent("wlom_tk_client")
    end

    WlomNightVision.CommonPostInit(inst)
end

local function master_postinit(inst)
    inst.starting_inventory = start_inv[TheNet:GetServerGameMode()] or start_inv.default
    inst.soundsname = "wlom"

    -- Capas visuales extra (servidor)
    WlomFins.MasterPostInit(inst)

    -- Stats base y atributos
    inst.components.health:SetMaxHealth(TUNING.WLOM_HEALTH)
    inst.components.hunger:SetMax(TUNING.WLOM_HUNGER)
    inst.components.sanity:SetMax(TUNING.WLOM_SANITY)

    inst.components.moisture.inherentWaterproofness = TUNING.WLOM_WATERPROOFNESS
    inst.components.combat.damagemultiplier = 1
    inst.components.hunger.hungerrate = 1 * TUNING.WILSON_HUNGER_RATE

    -- Comida favorita
    inst.components.foodaffinity:AddPrefabAffinity("glommerfuel", TUNING.AFFINITY_15_CALORIES_TINY)

    -- Componentes propios
    inst:AddComponent("wlom_telekinesis")
    if inst.components.timer == nil then
        inst:AddComponent("timer")
    end

    inst:AddComponent("wlom_darkness_spawner")

    -- Cordura personalizada
    inst.components.sanity.night_drain_mult = 0
    inst.components.sanity.custom_rate_fn = CustomSanityFn
    inst.components.sanity.neg_aura_mult = TUNING.WLOM_MONSTER_SANITY_MULT

    WlomNightVision.MasterPostInit(inst)

    inst.OnLoad = onload
    inst.OnNewSpawn = onnewspawn
end

return MakePlayerCharacter("wlom", prefabs, assets, common_postinit, master_postinit, start_inv),
    WlomFins.HeadOverlayPrefab,
    WlomVisuals.ShieldFxPrefab