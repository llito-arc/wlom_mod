local M = {}

M.TREE_ASSETS = {
    Asset("ANIM", "anim/wlom_tree.zip"),
    Asset("ANIM", "anim/wlom_tree_humongous.zip"),
}

M.ACORN_ASSETS = {
    Asset("ANIM", "anim/wlom_tree_acorn.zip"),
    Asset("ATLAS", "images/inventoryimages/wlom_tree_seed.xml"),
    Asset("IMAGE", "images/inventoryimages/wlom_tree_seed.tex"),
}

M.TREE_PREFABS = {
    "wlom_darkness",
    "collapse_small",
    "shadow_puff",
    "fireflies",
    "red_mushroom",
    "green_mushroom",
    "blue_mushroom",
    "berrybush_juicy",
    "wlom_flower",
    "wlom_fruit",
    "wlom_tree_humongous",
}

M.SAPLING_PREFABS = {
    "wlom_tree_short",
    "wlom_darkness",
    "collapse_small",
    "shadow_puff",
}

M.SEED_PREFABS = {
    "wlom_tree_sapling",
}

-- ===========================================================================
--                           AJUSTES GENERALES
-- ===========================================================================
M.SAPLING_NIGHT_TIME   = 400   -- ~10 días medios de noche acumulada
M.TICK_INTERVAL        = 5     -- Segundos entre comprobaciones
M.GEM_EAT_RADIUS       = 6
-- Purificación de Nightmare Fuel -> Darkness
M.FUEL_PURIFY_RADIUS = 6   -- Mismo radio que las gemas
M.FUEL_PURIFY_TIME   = 15  -- Segundos que tarda en convertir 1 nightmarefuel en 1 wlom_darkness
M.FUEL_PURIFY_COUNT  = 1   -- Cantidad de wlom_darkness que genera por cada fuel

M.CLEAR_SPACE_RADIUS   = 8
M.VISIT_RADIUS         = 10

M.HAPPINESS_MAX        = 100
M.HAPPINESS_DARKNESS   = 15
M.HAPPINESS_PURPLEGEM  = 25
M.HAPPINESS_CLEAR_BUFF = 20

M.FRUIT_PREFAB         = "wlom_fruit"
M.FRUIT_REGROW_TIME    = TUNING.TOTAL_DAY_TIME * 1 -- 1 día de juego (ajústalo a tu gusto)

M.DARKNESS_COOLDOWN    = TUNING.TOTAL_DAY_TIME * 1.0
M.GEM_COOLDOWN         = TUNING.TOTAL_DAY_TIME * 1.5

M.DECAY_BASE           = 5     -- -5, -10, -15 por días seguidos sin visita
M.DECAY_MAX_MULT       = 3

-- Luz ambiental nocturna (#3d0e63)
M.LIGHT_COLOR          = { 61 / 255, 14 / 255, 99 / 255 }
M.LIGHT_FALLOFF        = 0.85

-- Noche eterna visual (solo cliente)
M.NIGHT_AURA_MAX_SEARCH = 30
M.NIGHT_AURA_AMBIENT    = { 0.42, 0.34, 0.58 } -- Tono nocturno morado legible; baja los 3 números si lo quieres más oscuro
M.NIGHT_AURA_FADE_TIME  = 1.5

M.DARKNESS_SPAWN_MIN_DIST = 1.8
M.DARKNESS_SPAWN_MAX_DIST = 6.5
M.GARDEN_SPAWN_MIN_DIST   = 2.5
-- Requisito especial para evolucionar de tall -> humongous
M.HUMONGOUS_REQUIREMENT_ENABLED = true
-- Evolución a gigante: distancia, despeje y ritual nocturno
M.HUMONGOUS_MIN_DISTANCE     = 200                        -- Distancia mínima entre árboles gigantes
M.EVOLVE_CLEAR_RADIUS        = 5.2                        -- Radio en el que empuja objetos/jugadores al crecer
M.RITUAL_TOTAL_TIME          = TUNING.TOTAL_DAY_TIME * 0.5 -- ~240s totales (~2-3 noches acumuladas)
M.RITUAL_TREE_MAX_HP         = 320                        -- Vida máxima del árbol durante el ritual
M.RITUAL_NIGHT_REGEN_PCT     = 0.25                       -- % de vida máxima que recupera al empezar una nueva noche
M.RITUAL_SPAWN_DIST_MIN      = 24                         -- Distancia mínima de aparición de las sombras
M.RITUAL_SPAWN_DIST_MAX      = 32                         -- Distancia máxima de aparición
M.RITUAL_FAIL_HAPPINESS_LOSS = 40                         -- Felicidad perdida si fracasa (evita bucle si se ignora)

-- Acechadoras (van al árbol en enjambre)
M.RITUAL_SHADOW_HP           = 75
M.RITUAL_SHADOW_SPEED        = 3.1
M.RITUAL_SHADOW_DAMAGE       = 15                         -- Daño al árbol al explotar

-- Cazadoras (van a por el jugador; si se ignora el ritual, van al árbol)
M.RITUAL_HUNTER_HP           = 200
M.RITUAL_HUNTER_SPEED        = 4.2
M.RITUAL_HUNTER_PLAYER_DMG   = 25                         -- Daño físico al jugador (bloqueable con armadura)
M.RITUAL_HUNTER_TREE_DMG     = 30                         -- Daño al árbol si no hay jugadores defendiendo

-- Heraldo del Abismo (mini-jefe único en el tramo final del ritual)
M.RITUAL_HERALD_HP           = 420
M.RITUAL_HERALD_SPEED        = 2.8
M.RITUAL_HERALD_PLAYER_DMG   = 40
M.RITUAL_HERALD_TREE_DMG     = 45

-- Ajuste de dificultad del ritual desde modinfo.lua (ritual_mode)
local ritual_mode = TUNING.WLOM_RITUAL_MODE or "normal"
if ritual_mode == "disabled" then
    M.HUMONGOUS_REQUIREMENT_ENABLED = false
elseif ritual_mode == "easy" then
    M.RITUAL_TOTAL_TIME          = math.floor(M.RITUAL_TOTAL_TIME * 0.70)
    M.RITUAL_SHADOW_HP           = math.floor(M.RITUAL_SHADOW_HP * 0.75)
    M.RITUAL_HUNTER_HP           = math.floor(M.RITUAL_HUNTER_HP * 0.75)
    M.RITUAL_HERALD_HP           = math.floor(M.RITUAL_HERALD_HP * 0.75)
    M.RITUAL_HUNTER_PLAYER_DMG   = math.floor(M.RITUAL_HUNTER_PLAYER_DMG * 0.80)
    M.RITUAL_HERALD_PLAYER_DMG   = math.floor(M.RITUAL_HERALD_PLAYER_DMG * 0.80)
elseif ritual_mode == "hard" then
    M.RITUAL_SHADOW_HP           = math.floor(M.RITUAL_SHADOW_HP * 1.35)
    M.RITUAL_HUNTER_HP           = math.floor(M.RITUAL_HUNTER_HP * 1.35)
    M.RITUAL_HERALD_HP           = math.floor(M.RITUAL_HERALD_HP * 1.35)
    M.RITUAL_HUNTER_PLAYER_DMG   = math.floor(M.RITUAL_HUNTER_PLAYER_DMG * 1.20)
    M.RITUAL_HERALD_PLAYER_DMG   = math.floor(M.RITUAL_HERALD_PLAYER_DMG * 1.20)
    M.RITUAL_SHADOW_DAMAGE       = math.floor(M.RITUAL_SHADOW_DAMAGE * 1.20)
end

M.MUSHROOM_PREFABS = { "blue_mushroom", "green_mushroom", "red_mushroom" }

M.COMPETING_ONEOF_TAGS = { "tree", "lureplant" }
M.COMPETING_CANT_TAGS  = {
    "INLIMBO", "FX", "NOCLICK", "DECOR",
    "burnt", "stump",
    "wlom_tree", "wlom_tree_sapling",
}

-- ===========================================================================
--                           FASES DEL ÁRBOL
-- ===========================================================================
M.STAGES = {
    short = {
        id                      = 1,
        next_stage              = "normal",
        sway_anim               = "baby_loop",
        spawn_anim              = "baby_spawn",
        physics_radius          = 0.5,
        night_time              = 1000,
        burn_fx_level           = 2,
        burn_time               = TUNING.TREE_BURN_TIME * 0.5,
        flashpoint_base         = 5,
        propagate_range         = 5,
        heat_output             = 5,
        damage_range            = 2,
        burnt_loot              = "wlom_tree_short_burnt",
        light_radius            = 8,
        light_intensity         = 0.14,
        darkness_shelter_radius = 12,
        darkness_spawn_cd       = TUNING.TOTAL_DAY_TIME * 1.0,
        darkness_max_nearby     = 3,
        garden_radius           = 10,
        garden_spawn_cd         = TUNING.TOTAL_DAY_TIME * 2.5,
        garden_caps             = { fireflies = 3, mushroom = 3, berry = 0 },
        flower_max              = 5,
        flower_spawn_cd         = TUNING.TOTAL_DAY_TIME * 1.0, -- 1 flor cada día
        night_aura_radius       = 5,
        fruit_amount            = 1,
    },
    normal = {
        id                      = 2,
        next_stage              = "tall",
        sway_anim               = "mid_loop",
        spawn_anim              = "mid_spawn",
        physics_radius          = 0.75,
        night_time              = 1800,
        burn_fx_level           = 3,
        burn_time               = TUNING.TREE_BURN_TIME * 0.75,
        flashpoint_base         = 10,
        propagate_range         = 6,
        heat_output             = 6.5,
        damage_range            = 2.5,
        burnt_loot              = "wlom_tree_normal_burnt",
        light_radius            = 11,
        light_intensity         = 0.17,
        darkness_shelter_radius = 15,
        darkness_spawn_cd       = TUNING.TOTAL_DAY_TIME * 0.5,
        darkness_max_nearby     = 4,
        garden_radius           = 12.5,
        garden_spawn_cd         = TUNING.TOTAL_DAY_TIME * 2.0,
        garden_caps             = { fireflies = 5, mushroom = 5, berry = 2 },
        flower_max              = 10,
        flower_spawn_cd         = TUNING.TOTAL_DAY_TIME * 0.5,
        night_aura_radius       = 9,
        fruit_amount            = 2,
    },
    tall = {
        id                      = 3,
        next_stage              = nil,
        sway_anim               = "big_loop",
        spawn_anim              = "big_spawn",
        physics_radius          = 1.0,
        night_time              = 0,
        burn_fx_level           = 5,
        burn_time               = TUNING.TREE_BURN_TIME,
        flashpoint_base         = 15,
        propagate_range         = 7,
        heat_output             = 8.5,
        damage_range            = 3,
        burnt_loot              = "wlom_tree_tall_burnt",
        light_radius            = 14,
        light_intensity         = 0.20,
        darkness_shelter_radius = 18,
        darkness_spawn_cd       = TUNING.TOTAL_DAY_TIME * 0.2,
        darkness_max_nearby     = 6,
        garden_radius           = 15,
        garden_spawn_cd         = TUNING.TOTAL_DAY_TIME * 1.5,
        garden_caps             = { fireflies = 10, mushroom = 7, berry = 5 },
        flower_max              = 25,
        flower_spawn_cd         = TUNING.TOTAL_DAY_TIME * 0.2, -- 2 flores cada día
        night_aura_radius       = 15,
        fruit_amount            = 3,
    },
    humongous = {
        id                      = 4,
        next_stage              = nil,
        bank                    = "wlom_tree_humongous",
        build                   = "wlom_tree_humongous",
        sway_anim               = "idle", -- pon "build" si aún no la renombraste en Spriter
        spawn_anim              = "spawn",    -- pon "spawn" cuando la crees
        scale                   = 1.0,    -- ajústalo tras verlo ingame
        physics_radius          = 4,
        night_time              = 0,
        burn_fx_level           = 5,
        burn_time               = TUNING.TREE_BURN_TIME * 1.5,
        flashpoint_base         = 25,
        propagate_range         = 8,
        heat_output             = 10,
        damage_range            = 3.5,
        burnt_loot              = "wlom_tree_humongous_burnt",
        light_radius            = 20,
        light_intensity         = 0.25,
        darkness_shelter_radius = 26,
        darkness_spawn_cd       = TUNING.TOTAL_DAY_TIME * 0.15,
        darkness_max_nearby     = 10,
        garden_radius           = 22,
        garden_spawn_cd         = TUNING.TOTAL_DAY_TIME * 1.0,
        garden_caps             = { fireflies = 15, mushroom = 10, berry = 8 },
        flower_max              = 40,
        flower_spawn_cd         = TUNING.TOTAL_DAY_TIME * 0.15,
        night_aura_radius       = 24,
        fruit_amount            = 5,
        canopy_range            = TUNING.SHADE_CANOPY_RANGE,
        fruit_drop_cd_min       = TUNING.TOTAL_DAY_TIME * 0.3, -- Mínimo entre caídas
        fruit_drop_cd_max       = TUNING.TOTAL_DAY_TIME * 1, -- Máximo entre caídas
        fruit_drop_max_nearby   = 5,    -- Tope de frutas en el suelo para no saturar
        fruit_drop_min_dist     = 5.0,  -- Por fuera del tronco (physics_radius = 3.8)
        fruit_drop_max_dist     = 16.0, -- Dentro del área de la copa
        fruit_drop_height       = 14.0, -- Altura desde la que caen
        fruit_drop_min_fresh    = 0.25, -- 25% frescura mínima (casi rancia)
        fruit_drop_max_fresh    = 0.85, -- 85% frescura máxima
        vine_prefab             = "wlom_tree_vine",
        vine_count              = 5,                        -- Lianas fijas alrededor de la copa
        vine_min_dist           = 6.5,                      -- Por fuera del tronco
        vine_max_dist           = 14.0,                     -- Dentro del área de la copa
        vine_min_spacing        = 4.0,                      -- Separación mínima entre lianas
        vine_regrow_time        = TUNING.TOTAL_DAY_TIME * 2,-- Regeneración predecible de cada fruta
        vine_respawn_cd         = TUNING.TOTAL_DAY_TIME * 2,-- Reemplaza una liana si se quema
    },
}

M.STAGE_BY_ID = {}
for name, data in pairs(M.STAGES) do
    M.STAGE_BY_ID[data.id] = data
end

-- ===========================================================================
--                               LOOT TABLES
-- ===========================================================================
SetSharedLootTable("wlom_tree_sapling_burnt", {
    { "wlom_darkness", 0.5 },
})
SetSharedLootTable("wlom_tree_short_burnt", {
    { "wlom_darkness", 1.0 },
})
SetSharedLootTable("wlom_tree_normal_burnt", {
    { "wlom_darkness", 1.0 },
    { "wlom_darkness", 0.25 },
})
SetSharedLootTable("wlom_tree_tall_burnt", {
    { "wlom_darkness", 1.0 },
    { "wlom_darkness", 0.5 },
})
SetSharedLootTable("wlom_tree_humongous_burnt", {
    { "wlom_darkness", 1.0 },
    { "wlom_darkness", 1.0 },
    { "wlom_darkness", 0.5 },
})

return M