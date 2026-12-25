local GLOBAL = GLOBAL
local Ingredient = GLOBAL.Ingredient
local TECH = GLOBAL.TECH
local STRINGS = GLOBAL.STRINGS

local TechTree = GLOBAL.require("techtree")
table.insert(TechTree.AVAILABLE_TECH, "WLOM_TREE")

for _, tree in pairs(GLOBAL.TUNING.PROTOTYPER_TREES) do
    tree.WLOM_TREE = 0
end
GLOBAL.TUNING.PROTOTYPER_TREES.WLOM_TREE = TechTree.Create({ WLOM_TREE = 1 })

GLOBAL.TECH.NONE.WLOM_TREE = 0
GLOBAL.TECH.WLOM_TREE_ONE = TechTree.Create({ WLOM_TREE = 1 })

for _, rec in pairs(GLOBAL.AllRecipes) do
    rec.level.WLOM_TREE = rec.level.WLOM_TREE or 0
end
local DARKNESS_ATLAS = "images/inventoryimages/wlom_darkness.xml"
local DARKNESS_IMAGE = "wlom_darkness.tex"

AddPrototyperDef("wlom_tree", {
    icon_atlas = DARKNESS_ATLAS,
    icon_image = DARKNESS_IMAGE,
    is_crafting_station = true,
    filter_text = "Glom's Tree",
})

AddPrototyperDef("wlom_tree_humongous", {
    icon_atlas = DARKNESS_ATLAS,
    icon_image = DARKNESS_IMAGE,
    is_crafting_station = true,
    filter_text = "Glom's Tree",
})



local function DarknessIngredient(amount)
    return Ingredient("wlom_darkness", amount, DARKNESS_ATLAS, nil, DARKNESS_IMAGE)
end

local function CopyVanillaRecipeStrings(recipe_name, product_name)
    local rec_upper = string.upper(recipe_name)
    local prod_upper = string.upper(product_name)
    if STRINGS.NAMES[rec_upper] == nil and STRINGS.NAMES[prod_upper] ~= nil then
        STRINGS.NAMES[rec_upper] = STRINGS.NAMES[prod_upper]
    end
    if STRINGS.RECIPE_DESC[rec_upper] == nil and STRINGS.RECIPE_DESC[prod_upper] ~= nil then
        STRINGS.RECIPE_DESC[rec_upper] = STRINGS.RECIPE_DESC[prod_upper]
    end
end

-- ===========================================================================
-- HELPERS PARA FRUTA Y "CUALQUIER PLUMA"
-- ===========================================================================
local FRUIT_ATLAS = "images/inventoryimages/wlom_fruit.xml"
local FRUIT_IMAGE = "wlom_fruit.tex"

local function FruitIngredient(amount)
    return Ingredient("wlom_fruit", amount, FRUIT_ATLAS, nil, FRUIT_IMAGE)
end

local ANY_FEATHER_PREFABS = {
    "feather_crow",
    "feather_robin",
    "feather_robin_winter",
    "feather_canary",
    -- Descomenta si también quieres aceptar plumas de jefes:
    "goose_feather",
    "malbatross_feather",
}

STRINGS.NAMES.WLOM_ANY_FEATHER = "Any Feather"

local function HookAnyFeatherHas(self)
    local old_Has = self.Has
    self.Has = function(inv, item, amount, checkallcontainers)
        if item == "wlom_any_feather" then
            local total = 0
            for _, prefab in ipairs(ANY_FEATHER_PREFABS) do
                local _, count = old_Has(inv, prefab, 1, checkallcontainers)
                total = total + (count or 0)
            end
            return total >= amount, total
        end
        return old_Has(inv, item, amount, checkallcontainers)
    end
end

AddComponentPostInit("inventory", function(self)
    HookAnyFeatherHas(self)

    local old_GetCraftingIngredient = self.GetCraftingIngredient
    self.GetCraftingIngredient = function(inv, item, amount)
        if item == "wlom_any_feather" then
            local crafting_items = {}
            local remaining = amount
            for _, prefab in ipairs(ANY_FEATHER_PREFABS) do
                if remaining <= 0 then
                    break
                end
                local items = old_GetCraftingIngredient(inv, prefab, remaining)
                if items ~= nil then
                    for ent, count in pairs(items) do
                        crafting_items[ent] = (crafting_items[ent] or 0) + count
                        remaining = remaining - count
                    end
                end
            end
            return crafting_items
        end
        return old_GetCraftingIngredient(inv, item, amount)
    end
end)

AddClassPostConstruct("components/inventory_replica", function(self)
    HookAnyFeatherHas(self)
end)

local function AnyFeatherIngredient(amount)
    return Ingredient(
        "wlom_any_feather",
        amount,
        GLOBAL.GetInventoryItemAtlas("feather_crow.tex"),
        nil,
        "feather_crow.tex"
    )
end

-- ===========================================================================
-- REFINADO DE DARKNESS Y GEMAS
-- ===========================================================================
-- 1 Gema Morada -> 5 Darkness
AddRecipe2(
    "wlom_darkness",
    {
        Ingredient("purplegem", 1),
    },
    TECH.NONE,
    {
        builder_tag = "wlom",
        numtogive = 5,
        atlas = DARKNESS_ATLAS,
        image = DARKNESS_IMAGE,
    },
    { "CHARACTER", "REFINE" }
)

-- 8 Darkness + 2 Oro -> 1 Gema Morada
CopyVanillaRecipeStrings("wlom_purplegem", "purplegem")
AddRecipe2(
    "wlom_purplegem",
    {
        DarknessIngredient(8),
        Ingredient("goldnugget", 2),
    },
    TECH.MAGIC_TWO,
    {
        builder_tag = "wlom",
        product = "purplegem",
    },
    { "CHARACTER", "REFINE", "MAGIC" }
)

-- 2 Darkness -> 1 Nightmare Fuel
CopyVanillaRecipeStrings("wlom_nightmarefuel", "nightmarefuel")
AddRecipe2(
    "wlom_nightmarefuel",
    {
        DarknessIngredient(2),
    },
    TECH.NONE,
    {
        builder_tag = "wlom",
        product = "nightmarefuel",
    },
    { "CHARACTER", "REFINE" }
)

-- ===========================================================================
-- EQUIPO CLÁSICO DE SOMBRAS CON DARKNESS (sin amulet ni endgame)
-- ===========================================================================
CopyVanillaRecipeStrings("wlom_nightsword", "nightsword")
AddRecipe2(
    "wlom_nightsword",
    {
        Ingredient("livinglog", 1),
        DarknessIngredient(5),
    },
    TECH.MAGIC_TWO,
    {
        builder_tag = "wlom",
        product = "nightsword",
    },
    { "CHARACTER", "MAGIC", "WEAPONS" }
)

CopyVanillaRecipeStrings("wlom_armor_sanity", "armor_sanity")
AddRecipe2(
    "wlom_armor_sanity",
    {
        Ingredient("papyrus", 3),
        DarknessIngredient(5),
    },
    TECH.MAGIC_TWO,
    {
        builder_tag = "wlom",
        product = "armor_sanity",
    },
    { "CHARACTER", "MAGIC", "ARMOUR" }
)

CopyVanillaRecipeStrings("wlom_telestaff", "telestaff")
AddRecipe2(
    "wlom_telestaff",
    {
        Ingredient("livinglog", 2),
        Ingredient("purplegem", 2),
        DarknessIngredient(4),
    },
    TECH.MAGIC_TWO,
    {
        builder_tag = "wlom",
        product = "telestaff",
    },
    { "CHARACTER", "MAGIC" }
)

CopyVanillaRecipeStrings("wlom_batbat", "batbat")
AddRecipe2(
    "wlom_batbat",
    {
        Ingredient("batwing", 5),
        Ingredient("livinglog", 2),
        DarknessIngredient(2),
    },
    TECH.MAGIC_TWO,
    {
        builder_tag = "wlom",
        product = "batbat",
    },
    { "CHARACTER", "MAGIC", "WEAPONS" }
)

AddRecipe2(
    "wlom_ribbon",
    {
        Ingredient("silk", 4),
        DarknessIngredient(5),
    },
    TECH.NONE,
    {
        builder_tag = "wlom",
        atlas = "images/inventoryimages/wlom_ribbon.xml",
        image = "wlom_ribbon.tex",
    },
    { "CHARACTER", "CLOTHING" }
)

AddRecipe2(
    "wlom_corbat",
    {
        Ingredient("silk", 4),
        DarknessIngredient(6),
    },
    TECH.NONE,
    {
        builder_tag = "wlom",
        atlas = "images/inventoryimages/wlom_corbat.xml",
        image = "wlom_corbat.tex",
    },
    { "CHARACTER", "CLOTHING" }
)

AddRecipe2(
    "wlom_shield",
    {
        Ingredient("wlom_darkness", 10, "images/inventoryimages/wlom_darkness.xml"),
        Ingredient("thulecite", 4),
        Ingredient("purplegem", 2),
        Ingredient("marble", 4),
    },
    TECH.NONE, -- Cambia a TECH.WLOM_TREE_ONE si quieres que requiera el árbol de Glom
    {
        builder_tag = "wlom",
        atlas = "images/inventoryimages/wlom_shield.xml",
        image = "wlom_shield.tex",
    },
    { "CHARACTER", "ARMOUR", "WEAPONS" }
)

AddRecipe2(
    "wlom_tree_seed",
    {
        Ingredient("wlom_darkness", 10, "images/inventoryimages/wlom_darkness.xml"),
        Ingredient("acorn", 1),
        Ingredient("thulecite_pieces", 4),
    },
    GLOBAL.TECH.NONE,
    {
        builder_tag = "wlom",
        atlas = "images/inventoryimages/wlom_tree_seed.xml",
        image = "wlom_tree_seed.tex",
    },
    { "CHARACTER", "GARDENING", "MAGIC" }
)

-- ===========================================================================
-- POCIONES DEL JARDÍN DE GLOM
-- ===========================================================================
-- Curación 1: 1 wlom_fruit + 2 darkness + 2 glándulas de araña
AddRecipe2(
    "wlom_potion_heal",
    {
        FruitIngredient(1),
        DarknessIngredient(2),
        Ingredient("spidergland", 2),
    },
    TECH.WLOM_TREE_ONE,
    {
        builder_tag = "wlom",
        nounlock = true,
        atlas = "images/inventoryimages/wlom_health1.xml",
        image = "wlom_health1.tex",
    },
    { "CRAFTING_STATION", "CHARACTER", "RESTORATION" }
)

-- Curación 2: 2 wlom_fruit + 5 darkness + 2 glándulas de araña
AddRecipe2(
    "wlom_potion_regen",
    {
        FruitIngredient(2),
        DarknessIngredient(5),
        Ingredient("spidergland", 2),
    },
    TECH.WLOM_TREE_ONE,
    {
        builder_tag = "wlom",
        nounlock = true,
        atlas = "images/inventoryimages/wlom_health2.xml",
        image = "wlom_health2.tex",
    },
    { "CRAFTING_STATION", "CHARACTER", "RESTORATION" }
)

-- Velocidad: 1 pluma (cualquiera) + 5 darkness + 2 wlom_fruit
AddRecipe2(
    "wlom_potion_speed",
    {
        AnyFeatherIngredient(1),
        DarknessIngredient(5),
        FruitIngredient(2),
    },
    TECH.WLOM_TREE_ONE,
    {
        builder_tag = "wlom",
        nounlock = true,
        atlas = "images/inventoryimages/wlom_speed.xml",
        image = "wlom_speed.tex",
    },
    { "CRAFTING_STATION", "CHARACTER", "MAGIC" }
)

-- Visión: 5 darkness + 2 wlom_fruit + 1 carne de monstruo
AddRecipe2(
    "wlom_potion_nightvision",
    {
        DarknessIngredient(5),
        FruitIngredient(2),
        Ingredient("monstermeat", 1),
    },
    TECH.WLOM_TREE_ONE,
    {
        builder_tag = "wlom",
        nounlock = true,
        atlas = "images/inventoryimages/wlom_vision.xml",
        image = "wlom_vision.tex",
    },
    { "CRAFTING_STATION", "CHARACTER", "LIGHT" }
)