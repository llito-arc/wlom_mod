name = "Wlom"
description = "A shadow-attuned character with psychic powers, a living dark garden, Telestaff synergies, and a mysterious cave encounter."
author = "llito"
version = "1.0"

forumthread = ""

api_version = 10

dst_compatible = true
dont_starve_compatible = false
reign_of_giants_compatible = false
shipwrecked_compatible = false

all_clients_require_mod = true

icon_atlas = "modicon.xml"
icon = "modicon.tex"

server_filter_tags = {
    "character",
    "wlom",
}

configuration_options = {
    {
        name = "power_cycle_key",
        label = "Power Cycle Key",
        hover = "Key used to cycle Wlom's active psychic power.",
        options = {
            { description = "R (Default)", data = "KEY_R" },
            { description = "Z",           data = "KEY_Z" },
            { description = "X",           data = "KEY_X" },
            { description = "C",           data = "KEY_C" },
            { description = "V",           data = "KEY_V" },
            { description = "G",           data = "KEY_G" },
            { description = "T",           data = "KEY_T" },
            { description = "B",           data = "KEY_B" },
            { description = "Disabled",    data = false   },
        },
        default = "KEY_R",
    },
    {
        name = "ritual_mode",
        label = "Tree Evolution Ritual",
        hover = "Difficulty of the shadow ritual required for Glom's Tree to become Giant.",
        options = {
            { description = "Disabled", data = "disabled", hover = "Tall trees evolve to Giant without a ritual." },
            { description = "Easy",     data = "easy",     hover = "Shorter ritual and weaker shadows." },
            { description = "Normal",   data = "normal",   hover = "Balanced default ritual difficulty." },
            { description = "Hard",     data = "hard",     hover = "Tougher and deadlier ritual shadows." },
        },
        default = "normal",
    },
    {
        name = "stranger_frequency",
        label = "...",
        hover = "...",
        options = {
            { description = "Disabled",       data = 0   },
            { description = "Very Rare (0.5x)", data = 0.5 },
            { description = "Normal (1x)",    data = 1.0 },
            { description = "Higher (2x)",    data = 2.0 },
            { description = "Frequent (4x)",  data = 4.0 },
        },
        default = 1.0,
    },
}
