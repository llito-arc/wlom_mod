-- ===========================================================================
--              WLOM EXTRANGER: CONFIGURACIÓN, LOOT Y DATOS
-- ===========================================================================

local DATA = {}

DATA.CONFIG = {
    SCALE                  = 1.0,
    TALK_OFFSET_Y          = -750, -- Negativo = más arriba
    USE_TALK_ANIM          = false, -- false = idle continuo sin cortes al hablar

    -- Aspecto visual y aura de oscuridad (cliente)
    DARK_AURA_RADIUS       = 20,   -- Radio donde se apaga la visión nocturna de Wlom
    BODY_DARKNESS          = 0.30, -- 0.05 = silueta casi negra | 1.0 = colores originales
    BODY_ALPHA             = 0.92,
    CLIENT_LIGHT_RADIUS    = 0.5,
    CLIENT_LIGHT_FALLOFF   = 0.7,
    CLIENT_LIGHT_INTENSITY = 0.20,
    CLIENT_LIGHT_COLOUR    = { 160 / 255, 170 / 255, 190 / 255 },

    -- Parpadeo por código
    BLINK_MIN_DELAY        = 3.0,
    BLINK_MAX_DELAY        = 7.5,
    BLINK_DURATION         = 0.14,
    DOUBLE_BLINK_CHANCE    = 0.20,
    USE_BLINK_SYMBOL       = false, -- Pon true cuando añadas la carpeta "ext_eye_blink" al .scml

    -- Detección de luz y desaparición
    LIGHT_VANISH_THRESH    = 0.06,
    PLAYER_CHECK_RADIUS    = 28,
    PLAYER_LIGHT_THRESH    = 0.12,
    DESPAWN_FAR_RADIUS     = 45,
    VANISH_FX_SCALE        = 4.5,

    -- Castigo de Charlie para compañeros con luz (ajusta aquí si quieres más/menos daño)
    CHARLIE_HITS           = 3,
    CHARLIE_DAMAGE         = 50, -- Daño normal por golpe (mitigado por armadura)
    CHARLIE_TRUE_DAMAGE    = 35,  -- Daño verdadero por golpe (atraviesa armadura)

    -- Protección contra enemigos cercanos
    PROTECT_RADIUS         = 16,
    PANIC_DURATION         = 6,

    -- Spawner en cuevas
    SPAWN_INTERVAL            = 20,    -- Segundos entre comprobaciones (3 veces/min)
    SPAWN_CHANCE              = 0.002, -- Probabilidad base por tick (0.2%)
    SPAWN_MAX_CHANCE          = 0.025, -- Tope máximo por tick (2.5% -> ~7.5%/min)
    SPAWN_PLAYER_LIGHT_THRESH = 0.25,  -- Luz máxima sobre Wlom para contar como oscuridad
    SPAWN_DARK_RADIUS         = 10,    -- Sin fuentes/plantas de luz en este radio
    SPAWN_ALONE_RADIUS        = 30,    -- Radio para considerar si Wlom está solo
    SPAWN_COOLDOWN            = 480 * 1.5, -- 1.5 días de DST tras un encuentro

    -- Multiplicadores de probabilidad
    SPAWN_HAS_LIGHT_MULT        = 0.35, -- Lleva ítems de luz en inventario (aunque apagados)
    SPAWN_NO_LIGHT_MULT         = 1.60, -- Sin ningún ítem de luz en inventario
    SPAWN_ALONE_MULT            = 1.50, -- Completamente solo
    SPAWN_GROUP_MULT            = 0.20, -- Con otros jugadores cerca
    SPAWN_DARK_STREAK_MAX       = 480,  -- Segundos en oscuridad para alcanzar el boost máximo (8 min)
    SPAWN_DARK_STREAK_MAX_MULT  = 2.00, -- Multiplicador máximo por tiempo consecutivo en sombras
    SPAWN_NIGHTMARE_WILD_MULT   = 1.50, -- Fase de pesadilla "wild" en cuevas
    SPAWN_NIGHTMARE_TRANS_MULT  = 1.20, -- Fases "warn" o "dawn"
    SPAWN_DARKNESS_LURE_COUNT   = 10,   -- Cantidad de wlom_darkness que actúa como señuelo
    SPAWN_DARKNESS_LURE_MULT    = 1.25, -- Boost por llevar suficiente Darkness o Telestaff equipado
    SPAWN_NO_STRUCTURE_RADIUS   = 24,   -- Radio libre de estructuras (lejos de bases)
    SPAWN_NO_STRUCTURE_MULT     = 1.25, -- Boost por estar lejos de estructuras
    SPAWN_FIRST_MEET_MULT       = 1.25, -- Pequeño empujón si aún no lo ha conocido nunca

    -- Música propia (cambia nil por tu evento FMOD cuando compiles el .fsb)
    MUSIC_EVENT            = nil,
    MUSIC_RADIUS           = 22,
}

-- ===========================================================================
-- ÍTEMS DE LUZ (compartido entre el spawner y el prefab)
-- ===========================================================================
DATA.LIGHT_ITEM_PREFABS = {
    torch = true,
    lantern = true,
    minerhat = true,
    lighter = true,
    redlantern = true,
    pumpkin_lantern = true,
    yellowstaff = true,
    opalstaff = true,
    yellowamulet = true,
    fireflies = true,
    lightbulb = true,
    wormlight = true,
    wormlight_lesser = true,
    campfire = true,
    firepit = true,
}

function DATA.IsLightItem(item)
    if item == nil or not item:IsValid() then
        return false
    end
    if DATA.LIGHT_ITEM_PREFABS[item.prefab] then
        return true
    end
    return item:HasTag("lighter") or item:HasTag("lightbattery")
end

-- ===========================================================================
-- TRUEQUES FIJOS (las frases se leen de STRINGS.WLOM_EXTRANGER.TRADES[prefab])
-- ===========================================================================
DATA.TRADES = {
    wlom_fruit       = { reward = "greengem",    count = 1 },
    nightmarefuel    = { reward = "purplegem",   count = 1 },
    purplegem        = { reward = "yellowstaff", count = 1 },
    redgem           = { reward = "orangegem",   count = 1 },
    bluegem          = { reward = "yellowgem",   count = 1 },
    thulecite_pieces = { reward = "thulecite",   count = 2 },
    livinglog        = { reward = "horrorfuel",  count = 2 },
    petals_evil      = { reward = "dreadstone",  count = 2 },
    glommerfuel      = { reward = "ruinshat",    count = 1 },
    monstermeat      = { reward = "royal_jelly", count = 1 },
    fossil_piece     = { reward = "greenstaff",  count = 1 },
    purebrilliance   = { reward = "horrorfuel",       count = 2 }, -- Pure Brilliance -> Pure Horror
    moonrocknugget   = { reward = "dreadstone",       count = 2 },
    shadowheart      = { reward = "thurible",         count = 1 }, -- Shadow Thurible
    minotaurhorn     = { reward = "opalpreciousgem",  count = 1 }, -- Gema iridiscente
    gears            = { reward = "orangeamulet",     count = 1 }, -- The Lazy Forager
    mandrake         = { reward = "greenamulet",      count = 1 }, -- Construction Amulet
    boneshard        = { reward = "fossil_piece",     count = 1 },
    beardhair        = { reward = "horrorfuel",       count = 1 },
    tentaclespots    = { reward = "nightsword",       count = 1 },
    batwing          = { reward = "purplegem",        count = 1 },
    slurper_pelt     = { reward = "armorslurper",     count = 1 },
    guano            = { reward = "nightmarefuel",    count = 2 },

    -- Trueques curiosos adicionales
    ash                 = { reward = "nightmarefuel",  count = 1 },
    butter              = { reward = "royal_jelly",    count = 2 },
    nightmare_timepiece = { reward = "thulecite",      count = 3 },
    slurtleslime        = { reward = "fossil_piece",   count = 1 },
    dreadstone          = { reward = "voidcloth",      count = 2 },
    voidcloth           = { reward = "horrorfuel",     count = 3 },

    -- Trueques secretos (pon once_per_player = true en los que quieras limitar a 1 vez por jugador)
    wlom_shield = {
        once_per_player = false,
        rewards = {
            { prefab = "armorskeleton", count = 1 },
            { prefab = "skeletonhat",   count = 1 },
        },
    },
    wlom_tree_seed = {
        once_per_player = false,
        rewards = {
            { prefab = "opalpreciousgem", count = 1 },
            { prefab = "greenamulet",     count = 1 },
        },
    },
    wlom_ribbon = {
        once_per_player = false,
        reward = "voidcloth_umbrella",
        count = 1,
    },
    wlom_corbat = {
        once_per_player = false,
        reward = "krampus_sack",
        count = 1,
    },
    telestaff = {
        once_per_player = false,
        rewards = {
            { prefab = "orangestaff",      count = 1 },
            { prefab = "voidcloth_scythe", count = 1 },
        },
    },
    wlom_potion_nightvision = {
        once_per_player = false,
        rewards = {
            { prefab = "dreadstonehat", count = 1 },
            { prefab = "horrorfuel",    count = 4 },
        },
    },
    glommerwings = {
        once_per_player = false,
        reward = "eyeturret_item",
        count = 1,
    },
    reviver = {
        once_per_player = false,
        rewards = {
            { prefab = "shadowheart", count = 1 },
            { prefab = "horrorfuel",  count = 3 },
        },
    },
    deerclops_eyeball = {
        once_per_player = false,
        reward = "eyeturret_item",
        count = 1,
    },
}

-- ===========================================================================
-- LOOT POOL DE DARKNESS (gasta el total del stack hasta quedar exactamente en 0)
-- ===========================================================================
DATA.DARKNESS_LOOT_POOL = {
    -- TIER JACKPOT (coste 15-25)
    { prefab = "krampus_sack",      count = 1, cost = 25, weight = 1,  jackpot = true }, -- Saco de Krampus (ultracodiciado)
    { prefab = "eyeturret_item",    count = 1, cost = 25, weight = 1,  jackpot = true }, -- Houndius Shootius
    { prefab = "skeletonhat",       count = 1, cost = 20, weight = 2,  jackpot = true }, -- Bone Helm
    { prefab = "armorskeleton",     count = 1, cost = 20, weight = 2,  jackpot = true }, -- Bone Armor
    { prefab = "hivehat",           count = 1, cost = 18, weight = 2,  jackpot = true }, -- Bee Queen Crown
    { prefab = "shadow_battleaxe",  count = 1, cost = 18, weight = 3,  jackpot = true }, -- Shadow Maul
    { prefab = "thurible",          count = 1, cost = 16, weight = 3,  jackpot = true }, -- Shadow Thurible
    { prefab = "cane",              count = 1, cost = 16, weight = 3,  jackpot = true }, -- Walking Cane
    { prefab = "voidcloth_scythe",  count = 1, cost = 20, weight = 3,  jackpot = true },
    { prefab = "armor_voidcloth",   count = 1, cost = 18, weight = 3,  jackpot = true },
    { prefab = "voidclothhat",      count = 1, cost = 18, weight = 3,  jackpot = true },
    { prefab = "opalpreciousgem",   count = 1, cost = 16, weight = 4,  jackpot = true },
    { prefab = "shadowheart",       count = 1, cost = 15, weight = 4,  jackpot = true },
    { prefab = "panflute",          count = 1, cost = 15, weight = 4,  jackpot = true },
    { prefab = "minotaurhorn",      count = 1, cost = 15, weight = 5,  jackpot = true },
    { prefab = "deerclops_eyeball", count = 1, cost = 15, weight = 4,  jackpot = true },

    -- TIER ALTO (coste 10-12)
    { prefab = "armordreadstone",   count = 1, cost = 12, weight = 6  },
    { prefab = "voidcloth_umbrella",count = 1, cost = 12, weight = 5  },
    { prefab = "greenamulet",       count = 1, cost = 12, weight = 5  },
    { prefab = "dreadstonehat",     count = 1, cost = 12, weight = 6  },
    { prefab = "multitool_axe_pickaxe", count = 1, cost = 10, weight = 6  },
    { prefab = "greenstaff",        count = 1, cost = 10, weight = 6  },
    { prefab = "orangestaff",       count = 1, cost = 10, weight = 6  },
    { prefab = "yellowstaff",       count = 1, cost = 10, weight = 5  },
    { prefab = "telestaff",         count = 1, cost = 10, weight = 5  },
    { prefab = "ruinshat",          count = 1, cost = 10, weight = 7  },
    { prefab = "armorruins",        count = 1, cost = 10, weight = 7  },
    { prefab = "ruins_bat",         count = 1, cost = 10, weight = 7  },
    { prefab = "shroom_skin",       count = 1, cost = 10, weight = 5  },
    { prefab = "dragon_scales",     count = 1, cost = 10, weight = 5  },

    -- TIER MEDIO-ALTO (coste 6-8)
    { prefab = "purpleamulet",      count = 1, cost = 8,  weight = 6  },
    { prefab = "walrus_tusk",       count = 1, cost = 8,  weight = 6  },
    { prefab = "nightmare_timepiece", count = 1, cost = 6, weight = 7 },
    { prefab = "voidcloth",         count = 2, cost = 6,  weight = 10 },
    { prefab = "greengem",          count = 1, cost = 6,  weight = 11 },
    { prefab = "yellowgem",         count = 1, cost = 6,  weight = 11 },
    { prefab = "orangegem",         count = 1, cost = 6,  weight = 11 },
    { prefab = "mandrake",          count = 1, cost = 6,  weight = 5  },

    -- TIER MEDIO (coste 4)
    { prefab = "thulecite",         count = 3, cost = 4,  weight = 15 },
    { prefab = "dreadstone",        count = 3, cost = 4,  weight = 14 },
    { prefab = "horrorfuel",        count = 3, cost = 4,  weight = 14 },
    { prefab = "fossil_piece",      count = 2, cost = 4,  weight = 12 },

    -- TIER ESTÁNDAR (coste 3)
    { prefab = "purplegem",         count = 2, cost = 3,  weight = 15 },
    { prefab = "redgem",            count = 2, cost = 3,  weight = 13 },
    { prefab = "bluegem",           count = 2, cost = 3,  weight = 13 },

    -- TIER BAJO (coste 2)
    { prefab = "thulecite",         count = 1, cost = 2,  weight = 16 },
    { prefab = "livinglog",         count = 3, cost = 2,  weight = 15 },
    { prefab = "royal_jelly",       count = 1, cost = 2,  weight = 12 },

    -- RELLENO (coste 1: garantiza llegar siempre a 0)
    { prefab = "nightmarefuel",     count = 3, cost = 1,  weight = 24 },
    { prefab = "goldnugget",        count = 4, cost = 1,  weight = 18 },
    { prefab = "boneshard",         count = 3, cost = 1,  weight = 16 },
    { prefab = "thulecite_pieces",  count = 3, cost = 1,  weight = 20 },
}

return DATA