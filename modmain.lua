PrefabFiles = {
	"wlom",
	"wlom_none",
    "wlom_darkness",
    "wlom_ribbon",
    "wlom_corbat",
    "wlom_tree",
    "wlom_flower",
    "wlom_fruit",
    "wlom_shield",
    "wlom_potions",
    "wlom_extranger",
}

Assets = {
    Asset( "IMAGE", "images/saveslot_portraits/wlom.tex" ),
    Asset( "ATLAS", "images/saveslot_portraits/wlom.xml" ),
    Asset( "IMAGE", "images/selectscreen_portraits/wlom.tex" ),
    Asset( "ATLAS", "images/selectscreen_portraits/wlom.xml" ),
    Asset( "IMAGE", "images/selectscreen_portraits/wlom_silho.tex" ),
    Asset( "ATLAS", "images/selectscreen_portraits/wlom_silho.xml" ),
    Asset( "IMAGE", "bigportraits/wlom.tex" ),
    Asset( "ATLAS", "bigportraits/wlom.xml" ),
	Asset( "IMAGE", "images/map_icons/wlom.tex" ),
	Asset( "ATLAS", "images/map_icons/wlom.xml" ),
	Asset( "IMAGE", "images/avatars/avatar_wlom.tex" ),
    Asset( "ATLAS", "images/avatars/avatar_wlom.xml" ),
	Asset( "IMAGE", "images/avatars/avatar_ghost_wlom.tex" ),
    Asset( "ATLAS", "images/avatars/avatar_ghost_wlom.xml" ),
	Asset( "IMAGE", "images/avatars/self_inspect_wlom.tex" ),
    Asset( "ATLAS", "images/avatars/self_inspect_wlom.xml" ),
	Asset( "IMAGE", "images/names_wlom.tex" ),
    Asset( "ATLAS", "images/names_wlom.xml" ),
	Asset( "IMAGE", "images/names_gold_wlom.tex" ),
    Asset( "ATLAS", "images/names_gold_wlom.xml" ),
    Asset("IMAGE", "images/colour_cubes/wlom_vision_cc.tex"),
    Asset("ANIM", "anim/wlom_extra.zip"),
    Asset("SOUNDPACKAGE", "sound/glomvoice.fev"),
    Asset("SOUND", "sound/glomvoice.fsb"),
    Asset("ATLAS", "images/inventoryimages/wlom_darkness.xml"),
    Asset("IMAGE", "images/inventoryimages/wlom_darkness.tex"),
    Asset("ATLAS", "images/inventoryimages/wlom_ribbon.xml"),
    Asset("IMAGE", "images/inventoryimages/wlom_ribbon.tex"),
    Asset("ATLAS", "images/inventoryimages/wlom_corbat.xml"),
    Asset("IMAGE", "images/inventoryimages/wlom_corbat.tex"),
}

AddMinimapAtlas("images/map_icons/wlom.xml")

local require = GLOBAL.require
local STRINGS = GLOBAL.STRINGS
local WLOM_SOUND_EVENTS = {
    "talk_LP", "hurt", "death_voice", "ghost_LP", "emote",
    "pose", "yawn", "eye_rub_vo", "carol", "sinking",
}
for _, event in ipairs(WLOM_SOUND_EVENTS) do
    RemapSoundEvent("dontstarve/characters/wlom/" .. event, "glomvoice/glomevent/" .. event)
end

GLOBAL.TUNING.WLOM_RITUAL_MODE = GetModConfigData("ritual_mode") or "normal"

modimport("scripts/modmain/wlom_strings.lua")
modimport("scripts/modmain/wlom_actions.lua")
modimport("scripts/modmain/wlom_telestaff.lua")
modimport("scripts/modmain/wlom_affinities.lua")
modimport("scripts/modmain/wlom_recipes.lua")
modimport("scripts/modmain/wlom_extranger_strings.lua")
modimport("scripts/modmain/wlom_extranger_world.lua")

GLOBAL.FUELTYPE.WLOM_DARKNESS = "WLOM_DARKNESS"
GLOBAL.FOODTYPE.WLOM_DARKNESS = "WLOM_DARKNESS"
AddIngredientValues({"wlom_fruit"}, { fruit = 1.5, sweetener = 1, magic = 1 }, false)

RegisterInventoryItemAtlas(GLOBAL.resolvefilepath("images/inventoryimages/wlom_ribbon.xml"),    "wlom_ribbon.tex")
RegisterInventoryItemAtlas(GLOBAL.resolvefilepath("images/inventoryimages/wlom_darkness.xml"),  "wlom_darkness.tex")
RegisterInventoryItemAtlas(GLOBAL.resolvefilepath("images/inventoryimages/wlom_corbat.xml"),    "wlom_corbat.tex")
RegisterInventoryItemAtlas(GLOBAL.resolvefilepath("images/inventoryimages/wlom_fruit.xml"),     "wlom_fruit.tex")
RegisterInventoryItemAtlas(GLOBAL.resolvefilepath("images/inventoryimages/wlom_shield.xml"),    "wlom_shield.tex")
RegisterInventoryItemAtlas(GLOBAL.resolvefilepath("images/inventoryimages/wlom_tree_seed.xml"), "wlom_tree_seed.tex")
RegisterInventoryItemAtlas(GLOBAL.resolvefilepath("images/inventoryimages/wlom_health1.xml"),   "wlom_health1.tex")
RegisterInventoryItemAtlas(GLOBAL.resolvefilepath("images/inventoryimages/wlom_health2.xml"),   "wlom_health2.tex")
RegisterInventoryItemAtlas(GLOBAL.resolvefilepath("images/inventoryimages/wlom_vision.xml"),    "wlom_vision.tex")
RegisterInventoryItemAtlas(GLOBAL.resolvefilepath("images/inventoryimages/wlom_speed.xml"),     "wlom_speed.tex")
-- ==========================================
-- 2. CHARACTER SETUP
-- ==========================================

-- The skins shown in the cycle view window on the character select screen.
-- A good place to see what you can put in here is in skinutils.lua, in the function GetSkinModes
local skin_modes = {
    { 
        type = "ghost_skin",
        anim_bank = "ghost",
        idle_anim = "idle", 
        scale = 0.75, 
        offset = { 0, -25 } 
    },
}

-- Add mod character to mod character list. Also specify a gender. Possible genders are MALE, FEMALE, ROBOT, NEUTRAL, and PLURAL.
AddModCharacter("wlom", "FEMALE", skin_modes)
