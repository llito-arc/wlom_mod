local STRINGS = GLOBAL.STRINGS
-- ===========================================================================
-- DIÁLOGOS EN ROJO DE STRANGER
-- ===========================================================================
STRINGS.WLOM_EXTRANGER = {
    TALK_WLOM = {
        "...",
        "The surface burns too bright for things like us.",
        "Most creatures down here claw at the dark. You breathe it. Just like me.",
        "Offer me something of value, and I will return it tenfold.",
        "If you hand me raw Darkness, I will take the whole pile... and pay you in curiosities.",
        "I watched the old ones build these ruins. They were too loud.",
        "Your little garden up there... even from down here, I can feel its roots.",
        "Stay out of the sun, little shadow. It strips away more than your mind.",
        "Keep walking in the dark. It is the only honest place left.",
        "You carry a strange quiet with you. I like it.",
        "They think the abyss is empty. Let them keep thinking that.",
        "No torches. No lanterns. Just us and the cold stone of this place.",
    },

    TALK_OTHER = {
        "...",
        "Leave.",
        "You smell of smoke and daylight. Go away.",
        "I have nothing to say to you. Leave now.",
        "Step back into the light where you belong.",
    },

    EVENTS = {
        first_meet = {
            "...",
            "You found your way down here without anything bright. Good.",
            "I have not seen one of our kind down here in a very long time.\nCome closer... just keep anything bright away.",
        },
        reunion = "Back in the dark again, little shadow.",
        with_friend = {
            "Wait... you brought another one into the pitch black?",
            "Bold of them to walk blind beside you.\nTell your friend not to strike a match.",
        },
        wiltolion_nearby = {
            "Tch... I smell scorching fur. %s is standing right here.",
            "A creature of the sun has no business in my dark.\nGet that oversized lamp out of my sight.",
        },
        wiltolion_in_server = {
            "I can feel a disgusting warmth somewhere in this world...\n%s, is it?",
            "%s... Revolting.\nHow do you even stand being near that thing?",
        },
        low_sanity = {
            "Your mind is fraying at the edges, little shadow.\nGood. The abyss is easier to hear that way.",
        },
    },

    WARN_LIGHT_ITEM = {
        "I can smell bright-making material in your pockets. Do not do it.",
        "Hey buddy... what do you have in there...?",
        "You'd better not take out what you're keeping in there...",
    },

    ANGRY_VANISH = {
        "BLINDING! BEGONE!",
        "YOU BROUGHT LIGHT HERE?!",
        "BURN ALONE IN YOUR FLAME!",
    },

    PUNISH_NON_WLOM = "YOU DARE BRING LIGHT HERE?!\nTHE DARK WILL HAVE YOU!",

    DARKNESS_WARN = "Hmm... you can contain the darkness in your hands...? If you give it all to me, I'll reward you greatly...",

    DARKNESS_REWARD_SMALL = {
        "A modest offering. Take these scraps of the deep.",
        "A little Darkness goes a long way down here.",
    },

    DARKNESS_REWARD_BIG = {
        "Generous... the abyss rewards its own.",
        "So much Darkness. Take these relics and use them well.",
        "A feast of shadow. Here is your share.",
    },

    DARKNESS_REWARD_JACKPOT = "Oh... the abyss was feeling unusually generous today.\nGuard that relic well.",

    TRADE_REFUSE = "I have no use for that.",

    TRADES = {
        wlom_fruit       = "Sweet darkness... take this green shard in return.",
        nightmarefuel    = "Raw shadow, refined for you.",
        purplegem        = "Ironic, isn't it? Just never summon a star near me.",
        redgem           = "A warmer hue, forged deeper.",
        bluegem          = "Cold stone traded for a brighter relic.",
        thulecite_pieces = "Broken fragments made whole again.",
        livinglog        = "Screaming wood... here is something far more potent.",
        petals_evil      = "Withered petals for stone born of dread.",
        glommerfuel      = "A foul delicacy. Wear this crown of the ruins instead.",
        monstermeat      = "Tainted flesh for something impossibly sweet.",
        fossil_piece     = "Old bones... take the unmaking staff.",
        purebrilliance   = "Lunar filth... let me rot it into something useful.",
        moonrocknugget   = "Stone from that pale eye in the sky. Here, take real rock.",
        shadowheart      = "Still beating... take this censer, it will answer to you.",
        minotaurhorn     = "The guardian's horn. You earned a rarer stone.",
        gears            = "Clockwork scraps. Take something that gathers for you.",
        mandrake         = "Quiet now, little root. Build twice as much with this.",
        boneshard        = "Splinters... let me piece something older together.",
        beardhair        = "Strange, dark fibers. Here is purer dread.",
        tentaclespots    = "Swamp hide... trade it for a blade of pure shadow.",
        batwing          = "Cave vermin. Take this gem instead.",
        slurper_pelt     = "Hungry little parasites. Wear their greed around your waist.",
        guano            = "Disgusting... yet even rot feeds the dark.",
    },

    LIGHT_DROPPED = {
        "That's it... much more comfortable this way.",
        "Good. Keep it all dark.",
        "Much better. Now we can talk.",
    },
}