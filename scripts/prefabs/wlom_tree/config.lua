local M = {}

M.TREE_ASSETS = {
    Asset("ANIM", "anim/wlom_tree.zip"),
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
M.NIGHT_AURA_MAX_SEARCH = 18
M.NIGHT_AURA_AMBIENT    = { 0.42, 0.34, 0.58 } -- Tono nocturno morado legible; baja los 3 números si lo quieres más oscuro
M.NIGHT_AURA_FADE_TIME  = 1.5

M.DARKNESS_SPAWN_MIN_DIST = 1.8
M.DARKNESS_SPAWN_MAX_DIST = 6.5
M.GARDEN_SPAWN_MIN_DIST   = 2.5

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

return M