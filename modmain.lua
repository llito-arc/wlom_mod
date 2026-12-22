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

RegisterInventoryItemAtlas(GLOBAL.resolvefilepath("images/inventoryimages/wlom_ribbon.xml"), "wlom_ribbon.tex")
RegisterInventoryItemAtlas(GLOBAL.resolvefilepath("images/inventoryimages/wlom_darkness.xml"), "wlom_darkness.tex")
RegisterInventoryItemAtlas(GLOBAL.resolvefilepath("images/inventoryimages/wlom_corbat.xml"), "wlom_corbat.tex")
RegisterInventoryItemAtlas(GLOBAL.resolvefilepath("images/inventoryimages/wlom_health1.xml"), "wlom_health1.tex")
RegisterInventoryItemAtlas(GLOBAL.resolvefilepath("images/inventoryimages/wlom_health2.xml"), "wlom_health2.tex")
RegisterInventoryItemAtlas(GLOBAL.resolvefilepath("images/inventoryimages/wlom_vision.xml"),  "wlom_vision.tex")
RegisterInventoryItemAtlas(GLOBAL.resolvefilepath("images/inventoryimages/wlom_speed.xml"),   "wlom_speed.tex")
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

-- En modmain.lua (no olvides añadir "wlom_extranger" a PrefabFiles)
local EXTRANGER_LIGHT_PREFABS = {
    torch = true, lantern = true, minerhat = true, lighter = true,
    redlantern = true, pumpkin_lantern = true, yellowstaff = true,
    opalstaff = true, yellowamulet = true, fireflies = true,
    lightbulb = true, wormlight = true, wormlight_lesser = true,
}

local function PlayerHasLightItem(player)
    local inv = player.components.inventory
    if inv == nil then
        return false
    end
    return inv:FindItem(function(item)
        return EXTRANGER_LIGHT_PREFABS[item.prefab]
            or item:HasTag("lighter")
            or item:HasTag("lightbattery")
    end) ~= nil
end

local function IsSpotCompletelyDark(x, z)
    if GLOBAL.TheSim:GetLightAtPoint(x, 0, z) >= 0.08 then
        return false
    end

    local ents = GLOBAL.TheSim:FindEntities(x, 0, z, 16, nil, { "INLIMBO", "player" })
    for _, ent in ipairs(ents) do
        if ent.Light ~= nil
            or ent:HasTag("lightsource")
            or ent:HasTag("campfire")
            or ent:HasTag("lighter")
        then
            return false
        end
    end

    return true
end

AddPrefabPostInit("cave", function(world)
    if not world.ismastersim then
        return
    end

    world:DoPeriodicTask(60, function()
        -- Máximo 1 activo en las cuevas
        if world._wlom_extranger ~= nil and world._wlom_extranger:IsValid() then
            return
        end

        for _, player in ipairs(GLOBAL.AllPlayers) do
            if player:IsValid()
                and player:HasTag("wlom")
                and not player:HasTag("playerghost")
            then
                local light = player.LightWatcher ~= nil and player.LightWatcher:GetLightValue() or 1
                if light < 0.25 and not PlayerHasLightItem(player) then
                    local x, y, z = player.Transform:GetWorldPosition()
                    local nearby = GLOBAL.FindPlayersInRange(x, y, z, 30, true)

                    -- Solo si Wlom está completamente solo (probabilidad: 0.5% cada minuto)
                    if #nearby == 1 and math.random() < 0.005 then
                        local base_pos = GLOBAL.Vector3(x, 0, z)
                        for _ = 1, 8 do
                            local offset = GLOBAL.FindWalkableOffset(
                                base_pos,
                                math.random() * 2 * math.pi,
                                10 + math.random() * 4,
                                12,
                                true,
                                false
                            )
                            if offset ~= nil then
                                local sx, sz = x + offset.x, z + offset.z
                                if IsSpotCompletelyDark(sx, sz) then
                                    local ext = GLOBAL.SpawnPrefab("wlom_extranger")
                                    if ext ~= nil then
                                        ext.Transform:SetPosition(sx, 0, sz)
                                        world._wlom_extranger = ext
                                        return
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end)
end)

AddPrefabPostInit("world", function(world)
    if not world.ismastersim then
        return
    end

    world._wlom_met_extranger = world._wlom_met_extranger or {}

    local old_OnSave = world.OnSave
    world.OnSave = function(ent, data)
        if old_OnSave ~= nil then
            old_OnSave(ent, data)
        end
        data.wlom_met_extranger = ent._wlom_met_extranger
    end

    local old_OnLoad = world.OnLoad
    world.OnLoad = function(ent, data)
        if old_OnLoad ~= nil then
            old_OnLoad(ent, data)
        end
        if data ~= nil and data.wlom_met_extranger ~= nil then
            ent._wlom_met_extranger = data.wlom_met_extranger
        end
    end
end)

-- Add mod character to mod character list. Also specify a gender. Possible genders are MALE, FEMALE, ROBOT, NEUTRAL, and PLURAL.
AddModCharacter("wlom", "FEMALE", skin_modes)
