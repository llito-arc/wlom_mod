local GLOBAL = GLOBAL
local require = GLOBAL.require
local STRINGS = GLOBAL.STRINGS

-- Select screen lines
STRINGS.CHARACTER_TITLES.wlom = "The Deep Defender"
STRINGS.CHARACTER_NAMES.wlom = "Wlom"
STRINGS.CHARACTER_DESCRIPTIONS.wlom = ""
STRINGS.CHARACTER_QUOTES.wlom = ""
STRINGS.CHARACTER_SURVIVABILITY.wlom = "Slim"

-- Dialog lines
STRINGS.CHARACTERS.WLOM = GLOBAL.require("speech_wlom")
STRINGS.NAMES.WLOM = "Wlom"
STRINGS.SKIN_NAMES.wlom_none = "Wlom"

STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.WLOM_TELEKINESIS = {
    NO_SANITY = "My head... hurts too much...",
    CANT_MOVE = "I can't move that...",
    TOO_FAR = "It's too far away...",
}
STRINGS.CHARACTERS.WLOM.ACTIONFAIL.WLOM_TELEKINESIS = STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.WLOM_TELEKINESIS

STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.WLOM_SHIELD = {
    NO_SANITY = "My head... hurts too much...",
    ON_COOLDOWN = "I need a moment...",
    TOO_FAR = "It's too far away...",
}
STRINGS.CHARACTERS.WLOM.ACTIONFAIL.WLOM_SHIELD = STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.WLOM_SHIELD

GLOBAL.STRINGS.NAMES.WLOM_DARKNESS = "Darkness"
GLOBAL.STRINGS.CHARACTERS.GENERIC.DESCRIBE.WLOM_DARKNESS = "It feels cold and calming."

STRINGS.NAMES.WLOM_RIBBON = "Dark Ribbon"
STRINGS.RECIPE_DESC.WLOM_RIBBON = "A soft ribbon made from darkness."
STRINGS.CHARACTERS.GENERIC.DESCRIBE.WLOM_RIBBON = "very soft and comforting."

STRINGS.NAMES.WLOM_CORBAT = "Dark corbat"
STRINGS.RECIPE_DESC.WLOM_CORBAT = "A woven corbat made from darkness."
STRINGS.CHARACTERS.GENERIC.DESCRIBE.WLOM_CORBAT = "It's time to do some work."

STRINGS.NAMES.WLOM_TREE = "Dark Tree"
STRINGS.CHARACTERS.GENERIC.DESCRIBE.WLOM_TREE = "It sways gently in an unseen breeze."

STRINGS.NAMES.WLOM_TREE_SEED = "Dark seed"
STRINGS.RECIPE_DESC.WLOM_TREE_SEED = "make the start of a new garden."
STRINGS.CHARACTERS.GENERIC.DESCRIBE.WLOM_TREE_SEED = "This should grow into a strong tree..."

STRINGS.NAMES.WLOM_TREE_SAPLING = "Dark Sapling"
STRINGS.CHARACTERS.GENERIC.DESCRIBE.WLOM_TREE_SAPLING = "A tiny sprout taking root."

STRINGS.CHARACTERS.GENERIC.DESCRIBE.WLOM_TREE = {
    GENERIC = "It sways gently in an unseen breeze.",
    SAD     = "Its flowers look dull and listless...",
    NEUTRAL = "It's starting to feel more comfortable here...",
    HAPPY   = "Its flowers are glowing softly! It feels at peace.",
    CROWDED = "There are too many other plants crowding its roots.",
    SUMMER  = "The harsh sun made its flowers hide away.",
    BURNT   = "Nothing left but quiet ash.",
}
STRINGS.CHARACTERS.GENERIC.DESCRIBE.WLOM_TREE_SAPLING = STRINGS.CHARACTERS.GENERIC.DESCRIBE.WLOM_TREE
STRINGS.NAMES.WLOM_FLOWER = "Shadow Flower"
STRINGS.NAMES.WLOM_FRUIT  = "Shadow Fruit"

STRINGS.CHARACTERS.GENERIC.DESCRIBE.WLOM_FLOWER = "pretty..."
STRINGS.CHARACTERS.GENERIC.DESCRIBE.WLOM_FRUIT  = "sweet and juicy..."