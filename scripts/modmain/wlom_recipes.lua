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