local MakePlayerCharacter = require "prefabs/player_common"
local WlomVisuals = require "modmain/wlom_visuals"
local WlomFins = require "modmain/wlom_fins"
local WlomNightVision = require "modmain/wlom_nightvision"

local assets = {
    Asset("SCRIPT", "scripts/prefabs/player_common.lua"),
    Asset("ANIM", "anim/player_idles_wilson.zip"),
}

-- ===========================================================================
--                     SECTION 1: CONFIGURATION (TUNING)
-- ===========================================================================

-- Stats base
TUNING.WLOM_HEALTH = 150
TUNING.WLOM_HUNGER = 100
TUNING.WLOM_SANITY = 200
TUNING.WLOM_WATERPROOFNESS = 0.60 -- 60% de resistencia natural a la humedad
TUNING.WLOM_HUNGER_RATE = 0.85 -- 15% más lento que Wilson (cámbialo a 0.80 si lo prefieres)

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
TUNING.WLOM_DARKNESS_MAX_NEARBY     = 15

-- Visión nocturna
TUNING.WLOM_NIGHTVISION_SANITY_THRESHOLD = 0.02 -- Activa con 50% o más de cordura
TUNING.WLOM_NIGHTVISION_OFF_LIGHT = 0.55        -- Se apaga si hay buena luz (>= 0.55)
TUNING.WLOM_NIGHTVISION_ON_LIGHT = 0.35         -- Se enciende al entrar en oscuridad (<= 0.35)

-- Sensibilidad a la luz y regeneración en oscuridad (valores por segundo)
TUNING.WLOM_SUN_SANITY_DRAIN = -15 / 60           -- Drenaje máximo a pleno sol (-3/min)
TUNING.WLOM_CLOSE_LIGHT_SANITY_DRAIN = -6 / 60 -- Drenaje ligero muy cerca de luz de noche/cuevas (-1.5/min)
TUNING.WLOM_DARKNESS_SANITY_REGEN = 10 / 60      -- Regeneración máxima en oscuridad total (+10/min)

TUNING.WLOM_DARKNESS_THRESHOLD = 0.45            -- Por debajo de esta luz empieza a recuperar cordura
TUNING.WLOM_CLOSE_LIGHT_THRESHOLD = 0.55         -- Por encima de esta luz (noche/cuevas) empieza a drenar

-- Multiplicadores de mitigación diurna (se acumulan entre sí)
TUNING.WLOM_LIGHT_DUSK_MULT = 0.40               -- Al atardecer (60% menos)
TUNING.WLOM_LIGHT_WEATHER_MULT = 0.50            -- Bajo lluvia o nieve (50% menos)

-- Protección contra el sol (se suman entre sí hasta el 100% = inmunidad total)
TUNING.WLOM_LIGHT_UMBRELLA_REDUCTION = 0.65 -- Sombrillas, paraguas y Eyebrella (-65%)
TUNING.WLOM_LIGHT_SUNHAT_REDUCTION   = 0.50 -- Sombreros de sol: Straw Hat, Desert Goggles, etc. (-50%)
TUNING.WLOM_LIGHT_SHELTER_REDUCTION  = 0.50 -- Bajo árboles / toldos (-50%)

-- Afinidad a las sombras y miedo
TUNING.WLOM_SHADOW_SPEED_MAX = 1.40              -- Hasta +40% de velocidad en sombras
TUNING.WLOM_MONSTER_SANITY_MULT = 1.25           -- +25% drenaje de cordura cerca de monstruos

-- Sinergia con Wiltolion
TUNING.WLOM_WILTOLION_RADIUS        = 16      -- Radio de sinergia
TUNING.WLOM_WILTOLION_NEG_AURA_MULT = 0.50    -- -50% a todas las auras negativas
TUNING.WLOM_WILTOLION_SANITY_REGEN  = 8 / 60  -- +8 cordura/min personal cerca de Wiltolion

-- IDs de poderes activos para el menú radial (sincronizados por net_tinybyte)
TUNING.WLOM_POWERS = {
    NONE        = 0,
    TELEKINESIS = 1,
    SHIELD      = 2,
    SLOW        = 3,
    MENTAL      = 4,
    PACIFY      = 5,
}

-- Telekinesis, Exorcización y Ralentización canalizada
TUNING.WLOM_TK_MIN_SANITY   = 20
TUNING.WLOM_SLOW_SPEED_MULT = 0.55 -- Ralentiza enemigos/jefes al 55% de velocidad
TUNING.WLOM_SLOW_VULN_MULT  = 1.10 -- +10% de daño recibido mientras está ralentizado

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
}

-- Exorcización (sombras terrestres perseguidoras contra entidades fantasmales/sombrías)
TUNING.WLOM_EXORCISM_SANITY_COST   = 25
TUNING.WLOM_EXORCISM_DARKNESS_COST = 5
TUNING.WLOM_EXORCISM_MIN_SANITY    = 25
TUNING.WLOM_EXORCISM_COOLDOWN      = 12
TUNING.WLOM_EXORCISM_RADIUS        = 16
TUNING.WLOM_EXORCISM_MAX_TARGETS   = 3
TUNING.WLOM_EXORCISM_DAMAGE        = 200
TUNING.WLOM_EXORCISM_STUN_DURATION = 2.5
TUNING.WLOM_EXORCISM_WAVE_SPEED    = 14

-- Pacificar (dormir a un objetivo y quitarle el aggro)
TUNING.WLOM_PACIFY_SANITY_COST = 20
TUNING.WLOM_PACIFY_MIN_SANITY  = 20
TUNING.WLOM_PACIFY_COOLDOWN    = 10
TUNING.WLOM_PACIFY_RANGE       = 12
TUNING.WLOM_PACIFY_DURATION    = 12

-- Ralentización (debuff independiente con leash y mantenimiento)
TUNING.WLOM_SLOW_SANITY_COST    = 15
TUNING.WLOM_SLOW_UPKEEP         = 20 / 60 -- -20 cordura/min mientras está activa
TUNING.WLOM_SLOW_MIN_SANITY_PCT = 0.20
TUNING.WLOM_SLOW_COOLDOWN       = 8
TUNING.WLOM_SLOW_DURATION       = 20
TUNING.WLOM_SLOW_RANGE          = 14
TUNING.WLOM_SLOW_LEASH_RANGE    = 22
TUNING.WLOM_SLOW_SPEED_MULT     = 0.55    -- Ralentiza al 55% de velocidad
TUNING.WLOM_SLOW_VULN_MULT      = 1.10    -- +10% de daño recibido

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

-- Ataque Mental (pánico en cadena)
TUNING.WLOM_MENTAL_RANGE         = 12
TUNING.WLOM_MENTAL_SANITY_COST   = 15
TUNING.WLOM_MENTAL_SPREAD_RADIUS = 7
TUNING.WLOM_MENTAL_SPREAD_COST   = 5
TUNING.WLOM_MENTAL_MIN_SANITY    = 20
TUNING.WLOM_MENTAL_DURATION      = 6
TUNING.WLOM_MENTAL_COOLDOWN      = 8

-- Deriva (atracción automática de ítems ya presentes en el inventario)
TUNING.WLOM_DRIFT_RADIUS         = 10
TUNING.WLOM_DRIFT_PULL_SPEED     = 14
TUNING.WLOM_DRIFT_PICKUP_DIST    = 1.3
TUNING.WLOM_DRIFT_UPKEEP         = 10 / 60 -- -10 cordura/min mientras está activa
TUNING.WLOM_DRIFT_MIN_SANITY_PCT = 0.15    -- Se apaga sola por debajo del 15% de cordura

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

local function GetSunProtectionMult(inst)
    local reduction = 0
    local inv = inst.components.inventory

    if inv ~= nil then
        local head = inv:GetEquippedItem(EQUIPSLOTS.HEAD)
        local hand = inv:GetEquippedItem(EQUIPSLOTS.HANDS)

        -- Ranura de cabeza
        if head ~= nil then
            if head:HasTag("umbrella") then
                reduction = reduction + TUNING.WLOM_LIGHT_UMBRELLA_REDUCTION
            elseif head.components.insulator ~= nil then
                local insul, insul_type = head.components.insulator:GetInsulation()
                if insul > 0 and insul_type == SEASONS.SUMMER then
                    reduction = reduction + TUNING.WLOM_LIGHT_SUNHAT_REDUCTION
                end
            end
        end

        -- Ranura de mano (paraguas, parasoles, etc.)
        if hand ~= nil and hand:HasTag("umbrella") then
            reduction = reduction + TUNING.WLOM_LIGHT_UMBRELLA_REDUCTION
        end
    end

    -- Sombra de árboles / toldos
    if inst.components.sheltered ~= nil and inst.components.sheltered.sheltered then
        reduction = reduction + TUNING.WLOM_LIGHT_SHELTER_REDUCTION
    end

    return math.clamp(1 - reduction, 0, 1)
end

-- [[ 2.1: Afinidad a la oscuridad y sensibilidad a la luz ]]
local function CustomSanityFn(inst)
    local light = inst.LightWatcher ~= nil and inst.LightWatcher:GetLightValue() or 0
    local in_cave = TheWorld:HasTag("cave")
    local rate = 0

    -- Noche o Cuevas: regenera en oscuridad, drena cerca de fuentes de luz
    if in_cave or TheWorld.state.isnight then
        if light < TUNING.WLOM_DARKNESS_THRESHOLD then
            local darkness = 1 - (light / TUNING.WLOM_DARKNESS_THRESHOLD)
            rate = TUNING.WLOM_DARKNESS_SANITY_REGEN * math.clamp(darkness, 0, 1)

        elseif light > TUNING.WLOM_CLOSE_LIGHT_THRESHOLD then
            local intensity = (light - TUNING.WLOM_CLOSE_LIGHT_THRESHOLD) / (1 - TUNING.WLOM_CLOSE_LIGHT_THRESHOLD)
            rate = TUNING.WLOM_CLOSE_LIGHT_SANITY_DRAIN * math.clamp(intensity, 0, 1)
        end
    else
        -- Día o Atardecer en superficie
        local mult = GetSunProtectionMult(inst)

        if TheWorld.state.isdusk then
            mult = mult * TUNING.WLOM_LIGHT_DUSK_MULT
        end

        if TheWorld.state.israining or TheWorld.state.issnowing then
            mult = mult * TUNING.WLOM_LIGHT_WEATHER_MULT
        end

        local light_factor = math.clamp(light, 0, 1)
        rate = TUNING.WLOM_SUN_SANITY_DRAIN * mult * light_factor
    end

    -- Sinergia con Wiltolion: anula el drenaje por luz y suma regeneración personal
    if inst._near_wiltolion then
        return math.max(0, rate) + TUNING.WLOM_WILTOLION_SANITY_REGEN
    end

    return rate
end

local function UpdateWiltolionSynergy(inst)
    local x, y, z = inst.Transform:GetWorldPosition()
    local nearby = FindPlayersInRange(x, y, z, TUNING.WLOM_WILTOLION_RADIUS, true)
    local found = false

    for _, p in ipairs(nearby) do
        if p ~= inst and p:IsValid() and (p.prefab == "wiltolion" or p:HasTag("wiltolion")) then
            found = true
            break
        end
    end

    if inst._near_wiltolion ~= found then
        inst._near_wiltolion = found
        if inst.components.sanity ~= nil then
            if inst.components.sanity.neg_aura_modifiers ~= nil then
                if found then
                    inst.components.sanity.neg_aura_modifiers:SetModifier(inst, TUNING.WLOM_WILTOLION_NEG_AURA_MULT, "wiltolion_synergy")
                else
                    inst.components.sanity.neg_aura_modifiers:RemoveModifier(inst, "wiltolion_synergy")
                end
            else
                inst.components.sanity.neg_aura_mult = found
                    and (TUNING.WLOM_MONSTER_SANITY_MULT * TUNING.WLOM_WILTOLION_NEG_AURA_MULT)
                    or TUNING.WLOM_MONSTER_SANITY_MULT
            end
        end
    end
end

local WLOM_CD_TIMERS = {
    { timer = "wlom_shield_cd",   net = "_net_cd_shield" },
    { timer = "wlom_slow_cd",     net = "_net_cd_slow" },
    { timer = "wlom_mental_cd",   net = "_net_cd_mental" },
    { timer = "wlom_pacify_cd",   net = "_net_cd_pacify" },
    { timer = "wlom_exorcism_cd", net = "_net_cd_exorcism" },
}

local function SyncCooldownNetvars(inst, force_zero)
    local timer = (not force_zero) and inst.components.timer or nil
    for _, entry in ipairs(WLOM_CD_TIMERS) do
        local netvar = inst[entry.net]
        if netvar ~= nil then
            local left = (timer ~= nil and timer:GetTimeLeft(entry.timer)) or 0
            local secs = math.clamp(math.ceil(left), 0, 255)
            if netvar:value() ~= secs then
                netvar:set(secs)
            end
        end
    end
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
    UpdateWiltolionSynergy(inst)
    SyncCooldownNetvars(inst, false)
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

    if inst.components.wlom_powers ~= nil then
        inst.components.wlom_powers:StopDrift()
    end

    if inst.components.locomotor ~= nil then
        inst.components.locomotor:RemoveExternalSpeedMultiplier(inst, "wlom_shadow_speed")
    end

    if inst.components.wlom_darkness_spawner ~= nil then
        inst.components.wlom_darkness_spawner:Stop()
    end

    inst._near_wiltolion = false
    if inst.components.sanity ~= nil and inst.components.sanity.neg_aura_modifiers ~= nil then
        inst.components.sanity.neg_aura_modifiers:RemoveModifier(inst, "wiltolion_synergy")
    end

    SyncCooldownNetvars(inst, true)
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
    inst.AnimState:AddOverrideBuild("player_idles_wilson")
    -- Red: Telekinesis, Menú de Poderes y Cooldowns
    inst._net_telekinesis = net_bool(inst.GUID, "wlom.telekinesis", "wlom_tkdirty")
    inst._net_tk_target = net_entity(inst.GUID, "wlom.tk_target", "wlom_tkdirty")
    inst._net_active_power = net_tinybyte(inst.GUID, "wlom.active_power", "wlom_powerdirty")
    inst._net_drift_active = net_bool(inst.GUID, "wlom.drift_active", "wlom_powerdirty")
    inst._net_cd_shield = net_byte(inst.GUID, "wlom.cd_shield")
    inst._net_cd_slow = net_byte(inst.GUID, "wlom.cd_slow")
    inst._net_cd_mental = net_byte(inst.GUID, "wlom.cd_mental")
    inst._net_cd_pacify = net_byte(inst.GUID, "wlom.cd_pacify")
    inst._net_cd_exorcism = net_byte(inst.GUID, "wlom.cd_exorcism")
    inst:ListenForEvent("wlom_tkdirty", OnTelekinesisDirty)

    if not TheNet:IsDedicated() then
        inst:AddComponent("wlom_tk_client")
    end

    WlomNightVision.CommonPostInit(inst)
end

local function master_postinit(inst)
    inst.starting_inventory = start_inv[TheNet:GetServerGameMode()] or start_inv.default
    inst.soundsname = "wlom"
    inst.customidleanim = "idle_wilson"
    -- Capas visuales extra (servidor)
    WlomFins.MasterPostInit(inst)

    -- Stats base y atributos
    inst.components.health:SetMaxHealth(TUNING.WLOM_HEALTH)
    inst.components.hunger:SetMax(TUNING.WLOM_HUNGER)
    inst.components.sanity:SetMax(TUNING.WLOM_SANITY)

    inst.components.moisture.inherentWaterproofness = TUNING.WLOM_WATERPROOFNESS
    inst.components.combat.damagemultiplier = 1
    inst.components.hunger.hungerrate = TUNING.WLOM_HUNGER_RATE * TUNING.WILSON_HUNGER_RATE

    -- Comida favorita
    inst.components.foodaffinity:AddPrefabAffinity("glommerfuel", TUNING.AFFINITY_15_CALORIES_TINY)

    if inst.components.eater ~= nil then
        local diet = { FOODGROUP.OMNI, FOODTYPE.WLOM_DARKNESS }
        inst.components.eater:SetDiet(diet, diet)
    end

    -- Componentes propios
    inst:AddComponent("wlom_telekinesis")
    inst:AddComponent("wlom_powers")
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