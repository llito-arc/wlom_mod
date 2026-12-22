
-----------------------------------
-- This file is the template for other speech files. Once a new string is added here, simply run PropagateSpeech.bat
-- If you are adding strings that are character specific, or not required by all characters, you will still need to add the strings to speech_wilson.lua,
-- and then add the context string to speech_from_generic.lua. Once you run the PropagateSpeech.bat, you can go into your character's speech file and simply uncomment the new lines.
--
-- There are some caveats about maintaining sane formatting in this file.
--      -No single line lua tables
--      -Opening and closing brackets should be on their own line
--      -If wilson's speech has X unnamed strings in a table, then all other speech files must have at least X unnamed strings in that context too (example, CHESSPIECE_MOOSEGOOSE has 1 string in wilson, but 2 in wortox), this requirement could be relaxed if required by motifying po_vault.lua)

return {
	ACTIONFAIL =
    {
        GENERIC =
        {
            ITEMMIMIC = "Oh... it moved. I'd rather it hadn't.",
        },

        ACTIVATE =
        {
            LOCKED_GATE = "Locked... I suppose we're not invited.",
            HOSTBUSY = "He looks busy... I won't bother him.",
            CARNIVAL_HOST_HERE = "He's drifting around here somewhere.",
            NOCARNIVAL = "Everyone's gone... nice and quiet now, at least.",
            EMPTY_CATCOONDEN = "Empty and still... just a hollow den.",
            KITCOON_HIDEANDSEEK_NOT_ENOUGH_HIDERS = "They'd need a few more friends for a proper game...",
            KITCOON_HIDEANDSEEK_NOT_ENOUGH_HIDING_SPOTS = "Not enough shady spots for them to hide here.",
            KITCOON_HIDEANDSEEK_ONE_GAME_PER_DAY = "Phew... that's plenty of running around for one day.",
            MANNEQUIN_EQUIPSWAPFAILED = "Mm... I don't think that fits him.",
            PILLOWFIGHT_NO_HANDPILLOW = "Wiltolion would love this... if I actually had a pillow.",
            NOTMYBERNIE = "That's not mine... looks well-loved, though.",
            NOTMERM = "I'm from the deep, not the swamp... they won't listen to me.",
            NOKELP = "only_used_by_wurt",
            HASMERMLEADER = "only_used_by_wurt",
            NOTAROBOT = "Too many gears and sparks for me.",
            NOTMYBACKUP = "only_used_by_wx78",
            TOOMANYBACKUPBODIES = "only_used_by_wx78",
        },
        APPLYELIXIR =
        {
            TOO_SUPER = "Whoa... too much energy packed into that one.",
            NO_ELIXIRABLE = "only_used_by_wendy",
        },
        APPLYMODULE =
        {
            COOLDOWN = "only_used_by_wx78",
            NOTENOUGHSLOTS = "only_used_by_wx78",
        },
        APPRAISE =
        {
            NOTNOW = "They look busy... I can wait.",
        },
        ATTUNE =
        {
            NOHEALTH = "My body feels too heavy for that right now...",
        },
        BATHBOMB =
        {
            GLASSED = "Frozen still under glass... nothing gets through.",
            ALREADY_BOMBED = "The water's already nice and calm. No need for more.",
        },
        BEDAZZLE =
        {
            BURNING = "only_used_by_webber",
            BURNT = "only_used_by_webber",
            FROZEN = "only_used_by_webber",
            ALREADY_BEDAZZLED = "only_used_by_webber",
        },
        BEGIN_QUEST =
        {
            ONEGHOST = "only_used_by_wendy",
        },
        BUILD =
        {
            MOUNTED = "I should get down first... too high up here.",
            HASPET = "One quiet little friend trailing behind me is plenty.",
            TICOON = "I'm already following another one... no need to rush.",
            BUSY_STATION = "No hurry... I can just float here and wait.",
            TOOMANYBACKUPBODIES = "only_used_by_wx78",
            TOOMANYSHADOWDRONE_HARVESTER = "only_used_by_wx78",
            TOOMANYSHADOWDRONE_DEBUFFER = "only_used_by_wx78",
        },
        CARNIVALGAME_FEED =
        {
            TOO_LATE = "Ah... I'm not really built for speed.",
        },
        CAST_POCKETWATCH =
        {
            GENERIC = "only_used_by_wanda",
            REVIVE_FAILED = "only_used_by_wanda",
            WARP_NO_POINTS_LEFT = "only_used_by_wanda",
            SHARD_UNAVAILABLE = "only_used_by_wanda",
            NO_TELEPORT_ZONE = "only_used_by_wanda",
        },
        CAST_SPELLBOOK =
        {
            NO_TOPHAT = "only_used_by_waxwell",
        },
        CASTAOE =
        {
            NO_MAX_SANITY = "only_used_by_waxwell",
            NOT_ENOUGH_EMBERS = "only_used_by_willow",
            NO_TARGETS = "only_used_by_willow",
            CANT_SPELL_MOUNTED = "only_used_by_willow",
            SPELL_ON_COOLDOWN = "only_used_by_willow",
            NO_BATTERY = "only_used_by_winona",
            NO_CATAPULTS = "only_used_by_winona",
        },
        CASTSPELL =
        {
            TERRAFORM_TOO_SOON = "only_used_by_wurt",
        },
        CHANGEIN =
        {
            GENERIC = "I'm comfortable enough as I am... no need to fuss.",
            BURNING = "No, no... way too bright and hot.",
            INUSE = "Someone else is in there... I'll wait quietly.",
            NOTENOUGHHAIR = "Not enough fur left to work with.",
            NOOCCUPANT = "Nobody's hitched up here.",
        },
        CHARGE_FROM =
        {
            NOT_ENOUGH_CHARGE = "All drained... quiet and empty.",
            CHARGE_FULL = "Already brimming with energy. Too much for me.",
        },
        COMPARE_WEIGHABLE =
        {
            FISH_TOO_SMALL = "Just a little one... I'd rather let it swim.",
            OVERSIZEDVEGGIES_TOO_SMALL = "Not quite heavy enough, I guess.",
        },
        CONSTRUCT =
        {
            INUSE = "Someone else got there first. That's fine.",
            NOTALLOWED = "Doesn't belong there...",
            EMPTY = "I'll need something to build with first.",
            MISMATCH = "Oh... wrong piece. My head's a bit foggy.",
            NOTREADY = "Everything's too restless right now... better wait until it settles.",
        },
        COOK =
        {
            GENERIC = "I don't really feel like cooking right now...",
            INUSE = "Someone else is using it. I don't mind waiting.",
            TOOFAR = "Too far... and I really don't feel like hurrying.",
        },
        DEPLOY =
        {
            HERMITCRAB_RELOCATE = "No one home... maybe she's hiding somewhere quieter.",
        },
        DIRECTCOURIER_MAP =
        {
            NOTARGET = "only_used_by_walter",
        },
        DISMANTLE =
        {
            COOKING = "Let it finish cooking first... no rush.",
            INUSE = "Someone's already at it. I'll wait my turn.",
            NOTEMPTY = "Should clear it out first, I suppose.",
        },
        DISMANTLE_POCKETWATCH =
        {
            ONCOOLDOWN = "only_used_by_wanda",
        },
        DRAW =
        {
            NOIMAGE = "I'm not great at drawing from memory... Wilto's better at that.",
        },
        ENTER_GYM =
        {
            NOWEIGHT = "only_used_by_wolfang",
            UNBALANCED = "only_used_by_wolfang",
            ONFIRE = "only_used_by_wolfang",
            SMOULDER = "only_used_by_wolfang",
            HUNGRY = "only_used_by_wolfang",
            FULL = "only_used_by_wolfang",
        },
        FILL_OCEAN =
        {
            UNSUITABLE_FOR_PLANTS = "I don't mind salt water, myself... plants are pickier.",
        },
        FISH_OCEAN =
        {
            TOODEEP = "Hah... that line barely scratches the deep.",
        },
        GIVE =
        {
            GENERIC = "Mm... that doesn't seem to go there.",
            DEAD = "Too late for that... I'll just keep it.",
            SLEEPING = "Shh... let them rest. Everything needs stillness.",
            BUSY = "I won't interrupt... I'll try in a moment.",
            ABIGAILHEART = "Worth a gentle try, I suppose...",
            GHOSTHEART = "Mm... maybe some things should stay at rest.",
            NOTGEM = "That's not a gem... doesn't feel right.",
            WRONGGEM = "Wrong kind of gem for this.",
            NOGENERATORSKILL = "Better not shove that in there...",
            NOTSTAFF = "Not quite the right shape.",
            MUSHROOMFARM_NEEDSSHROOM = "It's waiting for a mushroom.",
            MUSHROOMFARM_NEEDSLOG = "Needs a living log... poor thing.",
            MUSHROOMFARM_NOMOONALLOWED = "Those don't seem to want to settle here.",
            SLOTFULL = "Already full... no more room.",
            FOODFULL = "There's already a meal sitting there.",
            NOTDISH = "I don't think it wants to eat that.",
            DUPLICATE = "We already have that one.",
            NOTSCULPTABLE = "I don't think that can be carved into stone.",
            NOTATRIUMKEY = "Doesn't fit the lock...",
            CANTSHADOWREVIVE = "It's already quiet... it doesn't want to wake up.",
            WRONGSHADOWFORM = "The pieces feel out of place...",
            NOMOON = "No moon up there... just empty dark.",
            PIGKINGGAME_MESSY = "Too cluttered around here...",
            PIGKINGGAME_DANGER = "Too noisy and dangerous for games right now.",
            PIGKINGGAME_TOOLATE = "Too late... the moment's passed.",
            CARNIVALGAME_INVALID_ITEM = "It wants tokens, not this.",
            CARNIVALGAME_ALREADY_PLAYING = "There's already a game going... I'll just watch.",
            SPIDERNOHAT = "No room for them in my pockets.",
            TERRARIUM_REFUSE = "Maybe it wants a different kind of fuel...",
            TERRARIUM_COOLDOWN = "Even trees need a moment to breathe and regrow.",
            NOTAMONKEY = "I don't really speak monkey... too loud for me.",
            QUEENBUSY = "She looks busy... better leave her be.",
            CARNIVALGAME_GOLFGAME_NOTREADY = "Not ready yet... no hurry.",
            KINGSTAFF_COOLDOWN = "It's stuck for now.",
            WINTERSFEASTCANDLE_NOTIME = "Morning's too close... I'll try again when the dark returns.",
        },
        GIVE_TACKLESKETCH =
        {
            DUPLICATE = "I already know this one.",
        },
        GIVETOPLAYER =
        {
            FULL = "Your pockets are all full...",
            DEAD = "Oh... I'll just hold on to it for now.",
            SLEEPING = "Shh... let them sleep.",
            BUSY = "You're busy... I'll pass it over later.",
        },
        GIVEALLTOPLAYER =
        {
            FULL = "Your pockets are all full...",
            DEAD = "Oh... I'll just hold on to it for now.",
            SLEEPING = "Shh... let them sleep.",
            BUSY = "You're busy... I'll pass it over later.",
        },
        HARVEST =
        {
            DOER_ISNT_MODULE_OWNER = "It doesn't seem to want my help... fair enough.",
            DOER_DOESNT_HAVE_SKILL = "only_used_by_wx78",
        },
        HEAL =
        {
            NOT_MERM = "Only seems to soothe merms...",
        },
        HERD_FOLLOWERS =
        {
            WEBBERONLY = "They're shy around me... they prefer Webber.",
        },
        HITCHUP =
        {
            NEEDBEEF = "I'd need a bell to make friends with one first.",
            NEEDBEEF_CLOSER = "Come a little closer, big guy...",
            BEEF_HITCHED = "Already settled in.",
            INMOOD = "Way too worked up right now... let's keep our distance.",
        },
        LOOKAT = --fail strings for close inspection
        {
            -- Winona specific
            ROSEGLASSES_INVALID = "only_used_by_winona",
            ROSEGLASSES_COOLDOWN = "only_used_by_winona",
            ROSEGLASSES_DISMISS = "only_used_by_winona",
            ROSEGLASSES_STUMPED = "only_used_by_winona",
            --
        },
        LOWER_SAIL_FAIL =
        {
            "Oh... drifting a bit too fast.",
            "Still gliding...",
            "Slow down, slow down...",
        },
        MARK =
        {
            ALREADY_MARKED = "I already made my quiet little pick.",
            NOT_PARTICIPANT = "I'm just here to watch...",
        },
        MOUNT =
        {
            TARGETINCOMBAT = "Too angry... I'll stay out of its way.",
            INUSE = "Someone else got there first.",
            SLEEPING = "Sorry to bother you... time to get up.",
        },
        OCEAN_FISHING_POND =
        {
            WRONGGEAR = "Too big for a little pond...",
        },
        OPEN_CRAFTING =
        {
            PROFESSIONALCHEF = "Too fancy for me... I just like simple things.",
            SHADOWMAGIC = "That shadow feels... sharp. Not like mine.",
        },
        PICK =
        {
            NOTHING_INSIDE = "Nothing left inside... just stillness.",
            STUCK = "Won't budge... and I'm not that strong.",
        },
        PICKUP =
        {
            RESTRICTION = "I don't really know how to handle that...",
            INUSE = "Someone's already using it. I can wait.",
            NOTMINE_SPIDER = "only_used_by_webber",
            NOTMINE_YOTC =
            {
                "Oh, sorry... wrong carrat.",
                "Ow... feisty little thing.",
            },
            NO_HEAVY_LIFTING = "only_used_by_wanda",
            FULL_OF_CURSES = "Ugh... that feels heavy in a bad way. No thanks.",
        },
        PLANTREGISTRY_RESEARCH_FAIL =
        {
            GENERIC = "Nothing left to learn... it's all settled.",
            FERTILIZER = "I think I know more than enough about that already.",
        },
        POUR_WATER =
        {
            OUT_OF_WATER = "All dry... not a drop left.",
        },
        POUR_WATER_GROUNDTILE =
        {
            OUT_OF_WATER = "My watering can ran dry...",
        },
        --wickerbottom specific action
        READ =
        {
            GENERIC = "only_used_by_waxwell_and_wicker",
            NOBIRDS = "only_used_by_waxwell_and_wicker",
            NOWATERNEARBY = "only_used_by_waxwell_and_wicker",
            TOOMANYBIRDS = "only_used_by_waxwell_and_wicker",
            WAYTOOMANYBIRDS = "only_used_by_waxwell_and_wicker",
            BIRDSBLOCKED = "only_used_by_waxwell_and_wicker",
            NOFIRES =       "only_used_by_waxwell_and_wicker",
            NOSILVICULTURE = "only_used_by_waxwell_and_wicker",
            NOHORTICULTURE = "only_used_by_waxwell_and_wicker",
            NOTENTACLEGROUND = "only_used_by_waxwell_and_wicker",
            NOSLEEPTARGETS = "only_used_by_waxwell_and_wicker",
            TOOMANYBEES = "only_used_by_waxwell_and_wicker",
            NOMOONINCAVES = "only_used_by_waxwell_and_wicker",
            ALREADYFULLMOON = "only_used_by_waxwell_and_wicker",
            -- rifts5.1
            DEADBIRDS = "only_used_by_waxwell_and_wicker",
        },
        REMOTE_TELEPORT =
        {
            NOSKILL = "only_used_by_winona",
            NODEST = "only_used_by_winona",
        },
        REMOVEMODULES =
        {
            NO_MODULES = "only_used_by_wx78",
        },
        REPAIR =
        {
            WRONGPIECE = "Mm... that piece doesn't feel right.",
        },
        REPLATE =
        {
            MISMATCH = "Needs a different kind of dish...",
            SAMEDISH = "It's already sitting on one of those.",
        },
        ROW_FAIL =
        {
            BAD_TIMING0 = "Too fast... slow down.",
            BAD_TIMING1 = "Lost the rhythm...",
            BAD_TIMING2 = "Oops... my fins aren't meant for oars.",
        },
        RUMMAGE =
        {
            GENERIC = "I can't get into that...",
            INUSE = "Someone else is looking through it. I'll wait.",
            NOTMASTERCHEF = "Too fancy for my simple cooking.",
            NOTAMERM = "Better not upset the merms...",
            NOTSOULJARHANDLER = "Those feel too restless... I'll leave them alone.",
            RESTRICTED = "Not mine to open.",
            NOTAROBOT = "Too mechanical for me.",
            NOTMYBACKUP = "only_used_by_wx78",
            TOOMANYBACKUPBODIES = "only_used_by_wx78",
        },
        SADDLE =
        {
            TARGETINCOMBAT = "Way too upset right now... better wait.",
        },
        SHAVE =
        {
            AWAKEBEEFALO = "I'd feel bad doing that while he's awake...",
            GENERIC = "I can't shave that.",
            NOBITS = "Already smooth... nothing left to shave.",
            REFUSE = "only_used_by_woodie",
            SOMEONEELSESBEEFALO = "That's not my friend to shave.",
        },
        SING_FAIL =
        {
            SAMESONG = "only_used_by_wathgrithr",
        },
        SLAUGHTER =
        {
            TOOFAR = "It slipped away... maybe that's for the best.",
        },
        START_CARRAT_RACE =
        {
            NO_RACERS = "Nobody's racing... quietest race ever.",
        },
        STORE =
        {
            GENERIC = "Full up... no more room.",
            NOTALLOWED = "That doesn't belong in there.",
            INUSE = "Someone's using it... I'll wait my turn.",
            NOTMASTERCHEF = "Too fancy for me.",
            NOTSOULJARHANDLER = "I'd rather not disturb those...",
            RESTRICTED = "Not for me to touch.",
            NOTAROBOT = "Too mechanical for me.",
            NOTMYBACKUP = "only_used_by_wx78",
            TOOMANYBACKUPBODIES = "only_used_by_wx78",
        },
        STARTMAPDELIVER =
        {
            EMPTY = "only_used_by_wx78",
            INUSE = "only_used_by_wx78",
            NOSKILL_DRONE = "only_used_by_wx78",
        },
        SWAPBODIES_MAP =
        {
            NOTARGET = "only_used_by_wx78",
        },
        TEACH =
        {
            --Recipes/Teacher
            KNOWN = "I already tucked that one away in my head.",
            CANTLEARN = "My head just won't take this one in...",

            --MapRecorder/MapExplorer
            WRONGWORLD = "This map belongs to somewhere far away...",

            --MapSpotRevealer/messagebottle
            MESSAGEBOTTLEMANAGER_NOT_FOUND = "Can't really make it out down here...",

            STASH_MAP_NOT_FOUND = "Just blank lines... nothing hidden here.",

            WHIRLPOOL_NOT_FOUND = "The water's still... no whirlpool to match this.",
        },
        TELLSTORY =
        {
            GENERIC = "only_used_by_walter",
            NOT_NIGHT = "only_used_by_walter",
            NO_FIRE = "only_used_by_walter",
        },
        UNLOCK =
        {
            WRONGKEY = "Wrong key... doesn't want to turn.",
        },
        UPGRADE =
        {
            BEDAZZLED = "only_used_by_webber",
        },
        USEEQUIPPEDITEM =
        {
            BADPOSITION = "only_used_by_wx78",
        },
        USEITEMON =
        {
            --GENERIC = "I can't use this on that!",

            --construction is PREFABNAME_REASON
            BEEF_BELL_INVALID_TARGET = "I don't think that'll work...",
            BEEF_BELL_ALREADY_USED = "He already has a friend looking after him.",
            BEEF_BELL_HAS_BEEF_ALREADY = "One big friend is plenty for me.",

            NOT_MINE = "That belongs to someone else... better not.",

            CANNOT_FIX_DRONE = "Too broken... even stillness can't mend it.",

            GESTALT_TOO_POWERFUL = "only_used_by_wx78",
        },
        USEKLAUSSACKKEY =
        {
            WRONGKEY = "Oops... not the right key.",
            KLAUS = "I have other problems to worry about...",
            QUAGMIRE_WRONGKEY = "I'll need to find another key.",
        },
        WRAPBUNDLE =
        {
            EMPTY = "Nothing to wrap up yet...",
        },
        WRITE =
        {
            GENERIC = "It's fine as it is... no need to add more noise.",
            INUSE = "Someone else is writing. I can wait.",
        },
        YOTB_STARTCONTEST =
        {
            DOESNTWORK = "Doesn't seem to work here...",
            ALREADYACTIVE = "He's busy with another crowd somewhere.",
            NORESPONSE = "Must've drifted off somewhere else.",
            RIGHTTHERE = "He's busy... I won't interrupt.",
        },
        YOTB_UNLOCKSKIN =
        {
            ALREADYKNOWN = "That pattern looks familiar... I already know it.",
        },
        CARVEPUMPKIN =
        {
            INUSE = "Someone's already carving it.",
            BURNING = "Ow... way too hot for my hands.",
        },
        DECORATESNOWMAN =
        {
            INUSE = "Someone else is already decorating it.",
            HASHAT = "It already has a cozy hat.",
            STACKEDTOOHIGH = "Too tall for me to reach...",
            MELTING = "Oh no, it's melting... the cold never lasts long enough.",
        },
        MUTATE =
        {
            NOGHOST = "only_used_by_wendy",
            NONEWMOON = "only_used_by_wendy",
            NOFULLMOON = "only_used_by_wendy",
            NOTNIGHT = "only_used_by_wendy",
            CAVE = "only_used_by_wendy",
        },
        MODSLINGSHOT =
        {
            NOSLINGSHOT = "only_used_by_walter",
        },
        POUNCECAPTURE =
        {
            MISSED = "Ah... slipped right past me.",
        },
        DIVEGRAB =
        {
            MISSED = "Too slow... I'm better at drifting than diving.",
        },

        -- Winter 2025
        SOAKIN =
        {
            NOSPACE = "No room to float in there...",
        },
    },

    ANNOUNCE_CANNOT_BUILD =
    {
        NO_INGREDIENTS = "I'm missing a few pieces... no rush, I'll find them.",
        NO_TECH = "My head's drawing a blank... I need to figure this out first.",
        NO_STATION = "Can't make that out here... need the right spot.",
    },

	ACTIONFAIL_GENERIC = "Mm... I can't do that.",
    ANNOUNCE_BOAT_LEAK = "Water's seeping in... we should probably patch that.",
    ANNOUNCE_BOAT_SINK = "Down we go... I'd rather float than sink like this.",
    ANNOUNCE_PREFALLINVOID = "Oh... that's a very deep drop.",
    ANNOUNCE_DIG_DISEASE_WARNING = "There... feels a little calmer now.", --removed
    ANNOUNCE_PICK_DISEASE_WARNING = "Mm... that doesn't smell right.", --removed
    ANNOUNCE_ADVENTUREFAIL = "That didn't go so well... I'll try again, slowly.",
    ANNOUNCE_MOUNT_LOWHEALTH = "Hey... you look hurt. Let's take it easy.",

    --waxwell and wickerbottom specific strings
    ANNOUNCE_TOOMANYBIRDS = "only_used_by_waxwell_and_wicker",
    ANNOUNCE_WAYTOOMANYBIRDS = "only_used_by_waxwell_and_wicker",
    ANNOUNCE_NOWATERNEARBY = "only_used_by_waxwell_and_wicker",

    --waxwell specific
    ANNOUNCE_SHADOWLEVEL_ITEM = "only_used_by_waxwell",
    ANNOUNCE_EQUIP_SHADOWLEVEL_T1 = "only_used_by_waxwell",
    ANNOUNCE_EQUIP_SHADOWLEVEL_T2 = "only_used_by_waxwell",
    ANNOUNCE_EQUIP_SHADOWLEVEL_T3 = "only_used_by_waxwell",
    ANNOUNCE_EQUIP_SHADOWLEVEL_T4 = "only_used_by_waxwell",

    --wolfgang specific
    ANNOUNCE_NORMALTOMIGHTY = "only_used_by_wolfang",
    ANNOUNCE_NORMALTOWIMPY = "only_used_by_wolfang",
    ANNOUNCE_WIMPYTONORMAL = "only_used_by_wolfang",
    ANNOUNCE_MIGHTYTONORMAL = "only_used_by_wolfang",
    ANNOUNCE_EXITGYM = {
        MIGHTY = "only_used_by_wolfang",
        NORMAL = "only_used_by_wolfang",
        WIMPY = "only_used_by_wolfang",
    },

    ANNOUNCE_BEES = "Oh no... so loud and stingy!",
    ANNOUNCE_BOOMERANG = "Ow... I forgot it comes back.",
    ANNOUNCE_CHARLIE = "Someone's here in the dark... hello?",
    ANNOUNCE_CHARLIE_ATTACK = "Ow! Hey... I thought the dark was friendly...",
    ANNOUNCE_CHARLIE_MISSED = "only_used_by_winona", --winona specific
    ANNOUNCE_COLD = "Brrr... okay, even I have a limit for the cold.",
    ANNOUNCE_HOT = "Too hot... drying out... need shade...",
    ANNOUNCE_CRAFTING_FAIL = "Looks like I'm missing a few things...",
    ANNOUNCE_DEERCLOPS = "Something huge is coming... stay behind me.",
    ANNOUNCE_CAVEIN = "The ceiling's shaking... watch out!",
    ANNOUNCE_ANTLION_SINKHOLE =
    {
        "The ground's giving way...",
        "Everything's shaking!",
        "Whoa... steady, steady...",
    },
    ANNOUNCE_ANTLION_TRIBUTE =
    {
        "Here... maybe this will keep things quiet.",
        "A little gift, so we can all rest.",
        "That should calm it down for a while...",
    },
    ANNOUNCE_SACREDCHEST_YES = "Oh... it liked that.",
    ANNOUNCE_SACREDCHEST_NO = "Mm... guess it didn't want that.",
    ANNOUNCE_DUSK = "Ah... dusk. Everything's finally quieting down.",

    --wx-78 specific
    ANNOUNCE_CHARGE = "only_used_by_wx78",
    ANNOUNCE_DISCHARGE = "only_used_by_wx78",

    -- Winona specific
    ANNOUNCE_ROSEGLASSES =
    {
        "only_used_by_winona",
        "only_used_by_winona",
        "only_used_by_winona",
    },
    ANNOUNCE_CHARLIESAVE =
    {
        "only_used_by_winona",
    },
    ANNOUNCE_ENGINEERING_CAN_UPGRADE = "only_used_by_winona",
    ANNOUNCE_ENGINEERING_CAN_DOWNGRADE = "only_used_by_winona",
    ANNOUNCE_ENGINEERING_CAN_SIDEGRADE = "only_used_by_winona",

    ANNOUNCE_EAT =
    {
        GENERIC = "Mm... nice.",
        PAINFUL = "Ough....",
        SPOILED = "Blegh...",
        STALE = "A little flat... still edible, I guess.",
        INVALID = "I really shouldn't eat that...",
        YUCKY = "No thanks...",

        --Warly specific ANNOUNCE_EAT strings
        COOKED = "only_used_by_warly",
        DRIED = "only_used_by_warly",
        PREPARED = "only_used_by_warly",
        RAW = "only_used_by_warly",
        SAME_OLD_1 = "only_used_by_warly",
        SAME_OLD_2 = "only_used_by_warly",
        SAME_OLD_3 = "only_used_by_warly",
        SAME_OLD_4 = "only_used_by_warly",
        SAME_OLD_5 = "only_used_by_warly",
        TASTY = "only_used_by_warly",
    },

    ANNOUNCE_FOODMEMORY = "only_used_by_warly",

    ANNOUNCE_ENCUMBERED =
    {
        "Huff... so heavy...",
        "Why did I pick this up...",
        "One... slow... step...",
        "My arms aren't made for this...",
        "Wish I could just float it along...",
        "Almost... there... maybe...",
        "Oof... need a nap after this...",
        "Pant... too much weight...",
        "Slow and steady...",
    },
    ANNOUNCE_ATRIUM_DESTABILIZING =
    {
        "We should leave... now.",
        "That doesn't feel right...",
        "Too loud, too restless... time to go.",
    },
    ANNOUNCE_RUINS_RESET = "Everything seems like before...",
    ANNOUNCE_SNARED = "Ack! Sharp bones!",
    ANNOUNCE_SNARED_IVY = "Hey... I like plants, let go...",
    ANNOUNCE_REPELLED = "Blocked... solid shield.",
    ANNOUNCE_ENTER_DARK = "Nice and dark... feels quiet here.",
    ANNOUNCE_ENTER_LIGHT = "Oh... a little bright.",
    ANNOUNCE_FREEDOM = "Phew... free at last.",
    ANNOUNCE_HIGHRESEARCH = "Oh... everything clicks so clearly now.",
    ANNOUNCE_HOUNDS = "I hear barking... get ready.",
    ANNOUNCE_WORMS = "Something's rumbling under us...",
    ANNOUNCE_WORMS_BOSS = "That rumble feels... much bigger.",
    ANNOUNCE_ACIDBATS = "Fluttering overhead... watch out.",
    ANNOUNCE_HUNGRY = "My stomach's rumbling...",
    ANNOUNCE_HUNT_BEAST_NEARBY = "Fresh tracks... it's close.",
    ANNOUNCE_HUNT_LOST_TRAIL = "The trail faded away...",
    ANNOUNCE_HUNT_LOST_TRAIL_SPRING = "Too soggy to keep a footprint.",
    ANNOUNCE_HUNT_START_FORK = "This path feels a bit uneasy...",
    ANNOUNCE_HUNT_SUCCESSFUL_FORK = "Found it... slow and steady works.",
    ANNOUNCE_HUNT_WRONG_FORK = "Something's watching from the shadows...",
    ANNOUNCE_HUNT_AVOID_FORK = "This way looks a little calmer.",
    ANNOUNCE_INV_FULL = "My hands are full... can't carry any more.",
    ANNOUNCE_KNOCKEDOUT = "Ugh... my head's spinning...",
    ANNOUNCE_LOWRESEARCH = "Not much new there, I guess.",
    ANNOUNCE_MOSQUITOS = "Buzzing right by my ear... shoo!",
    ANNOUNCE_NOWARDROBEONFIRE = "Can't change while it's on fire...",
    ANNOUNCE_NODANGERGIFT = "Let's stay safe first, presents later.",
    ANNOUNCE_NOMOUNTEDGIFT = "I should hop down first.",
    ANNOUNCE_NODANGERSLEEP = "Too much noise and danger to sleep...",
    ANNOUNCE_NODAYSLEEP = "Way too bright out to rest...",
    ANNOUNCE_NODAYSLEEP_CAVE = "Not really sleepy right now.",
    ANNOUNCE_NOHUNGERSLEEP = "Too hungry to settle down...",
    ANNOUNCE_NOSLEEPONFIRE = "Definitely not sleeping in fire.",
    ANNOUNCE_NOSLEEPHASPERMANENTLIGHT = "only_used_by_wx78",
    ANNOUNCE_NODANGERSIESTA = "Not safe enough for a nap right now.",
    ANNOUNCE_NONIGHTSIESTA = "It's night... better to actually sleep.",
    ANNOUNCE_NONIGHTSIESTA_CAVE = "Can't really nap properly down here.",
    ANNOUNCE_NOHUNGERSIESTA = "My stomach's too loud for a nap...",
    ANNOUNCE_NO_TRAP = "Oh, that went smoothly.",
    ANNOUNCE_PECKED = "Ow! Hey, stop that...",
    ANNOUNCE_QUAKE = "Uh-oh... rocks are falling.",
    ANNOUNCE_RESEARCH = "Ooh... good to know.",
    ANNOUNCE_SHELTER = "Ah... nice, quiet shade.",
    ANNOUNCE_THORNS = "Ow... prickly.",
    ANNOUNCE_BURNT = "Yikes! Way too hot!",
    ANNOUNCE_TORCH_OUT = "The light went out... I don't really mind.",
    ANNOUNCE_THURIBLE_OUT = "All burned out... back to silence.",
    ANNOUNCE_FAN_OUT = "Aw... no more cool breeze.",
    ANNOUNCE_COMPASS_OUT = "Stopped pointing... guess we drift.",
    ANNOUNCE_TRAP_WENT_OFF = "Oops...",
    ANNOUNCE_UNIMPLEMENTED = "Ow... doesn't seem ready yet.",
    ANNOUNCE_WORMHOLE = "Ugh... my stomach's still back there.",
    ANNOUNCE_WORMHOLE_SAMESPOT = "only_used_by_winona",
    ANNOUNCE_TOWNPORTALTELEPORT = "Whoa... made it, at least.",
    ANNOUNCE_CANFIX = "\nI think I can patch this up...",
    ANNOUNCE_ACCOMPLISHMENT = "Hey... I actually did it.",
    ANNOUNCE_ACCOMPLISHMENT_DONE = "Wait till Wiltolion hears about this...",
    ANNOUNCE_INSUFFICIENTFERTILIZER = "Still a little hungry, huh?",
    ANNOUNCE_TOOL_SLIP = "Oops... slipped right out.",
    ANNOUNCE_LIGHTNING_DAMAGE_AVOIDED = "Phew... too bright, too close.",
    ANNOUNCE_TOADESCAPING = "It's getting bored and leaving...",
    ANNOUNCE_TOADESCAPED = "Gone back down into the dark.",


    ANNOUNCE_DAMP = "Wet...",
    ANNOUNCE_WET = "A little damp...",
    ANNOUNCE_WETTER = "Okay, getting a bit heavy now...",
    ANNOUNCE_SOAKED = "Completely drenched... even I have limits.",

    ANNOUNCE_WASHED_ASHORE = "Back on land... I almost preferred floating.",

    ANNOUNCE_DESPAWN = "Fading back into the quiet...",
    ANNOUNCE_BECOMEGHOST = "oOooOooo...",
    ANNOUNCE_GHOSTDRAIN = "My head feels fuzzy... slipping away...",
    ANNOUNCE_PETRIFED_TREES = "Did the trees just turn to stone...?",
    ANNOUNCE_KLAUS_ENRAGE = "Oh no... it's way too mad now!",
    ANNOUNCE_KLAUS_UNCHAINED = "The chains broke... stay back!",
    ANNOUNCE_KLAUS_CALLFORHELP = "More company... just what we needed.",

    ANNOUNCE_MOONALTAR_MINE =
    {
        GLASS_MED = "Something's tucked inside...",
        GLASS_LOW = "Almost free...",
        GLASS_REVEAL = "There you go.",
        IDOL_MED = "Something's tucked inside...",
        IDOL_LOW = "Almost free...",
        IDOL_REVEAL = "There you go.",
        SEED_MED = "Something's tucked inside...",
        SEED_LOW = "Almost free...",
        SEED_REVEAL = "There you go.",
    },

    --hallowed nights
    ANNOUNCE_SPOOKED = "Ah...!",
    ANNOUNCE_BRAVERY_POTION = "Okay... they don't look so scary anymore.",
    ANNOUNCE_MOONPOTION_FAILED = "Mm... didn't quite work.",

    --winter's feast
    ANNOUNCE_EATING_NOT_FEASTING = "I should share this with everyone first.",
    ANNOUNCE_WINTERS_FEAST_BUFF = "Warm and cozy... feels nice.",
    ANNOUNCE_IS_FEASTING = "Happy Winter's Feast, everyone...",
    ANNOUNCE_WINTERS_FEAST_BUFF_OVER = "That nice feeling faded away...",

    --lavaarena event
    ANNOUNCE_REVIVING_CORPSE = "Hold on... I've got you.",
    ANNOUNCE_REVIVED_OTHER_CORPSE = "There... take it slow.",
    ANNOUNCE_REVIVED_FROM_CORPSE = "Thanks... I needed that.",

    ANNOUNCE_FLARE_SEEN = "Someone sent up a light over there...",
    ANNOUNCE_MEGA_FLARE_SEEN = "That's a really bright flash... probably means trouble.",
    ANNOUNCE_OCEAN_SILHOUETTE_INCOMING = "Something big is swimming down there... not one of mine.",

    --willow specific
	ANNOUNCE_LIGHTFIRE =
	{
		"only_used_by_willow",
    },

    --winona specific
    ANNOUNCE_HUNGRY_SLOWBUILD =
    {
	    "only_used_by_winona",
    },
    ANNOUNCE_HUNGRY_FASTBUILD =
    {
	    "only_used_by_winona",
    },

    --wormwood specific
    ANNOUNCE_KILLEDPLANT =
    {
        "only_used_by_wormwood",
    },
    ANNOUNCE_GROWPLANT =
    {
        "only_used_by_wormwood",
    },
    ANNOUNCE_BLOOMING =
    {
        "only_used_by_wormwood",
    },

    --wortox specfic
    ANNOUNCE_SOUL_EMPTY =
    {
        "only_used_by_wortox",
    },
    ANNOUNCE_SOUL_EMPTY_NICE =
    {
        "only_used_by_wortox",
    },
    ANNOUNCE_SOUL_EMPTY_NAUGHTY =
    {
        "only_used_by_wortox",
    },
    ANNOUNCE_SOUL_FEW =
    {
        "only_used_by_wortox",
    },
    ANNOUNCE_SOUL_FEW_NICE =
    {
        "only_used_by_wortox",
    },
    ANNOUNCE_SOUL_FEW_NAUGHTY =
    {
        "only_used_by_wortox",
    },
    ANNOUNCE_SOUL_MANY =
    {
        "only_used_by_wortox",
    },
    ANNOUNCE_SOUL_MANY_NICE =
    {
        "only_used_by_wortox",
    },
    ANNOUNCE_SOUL_MANY_NAUGHTY =
    {
        "only_used_by_wortox",
    },
    ANNOUNCE_SOUL_OVERLOAD =
    {
        "only_used_by_wortox",
    },
    ANNOUNCE_SOUL_OVERLOAD_NICE =
    {
        "only_used_by_wortox",
    },
    ANNOUNCE_SOUL_OVERLOAD_NAUGHTY =
    {
        "only_used_by_wortox",
    },
    ANNOUNCE_SOUL_OVERLOAD_WARNING =
    {
        "only_used_by_wortox",
    },
    ANNOUNCE_SOUL_OVERLOAD_AVOIDED =
    {
        "only_used_by_wortox",
    },
    ANNOUNCE_PANFLUTE_BUFF_ACTIVE =
    {
        "only_used_by_wortox",
    },
    ANNOUNCE_PANFLUTE_BUFF_USED =
    {
        "only_used_by_wortox",
    },

    --walter specfic
	ANNOUNCE_AMMO_SLOT_OVERSTACKED = "only_used_by_walter",
	ANNOUNCE_SLINGHSOT_OUT_OF_AMMO =
	{
		"only_used_by_walter",
		"only_used_by_walter",
	},
	ANNOUNCE_SLINGHSOT_NO_AMMO_SKILL = "only_used_by_walter",
	ANNOUNCE_SLINGHSOT_NO_PARTS_SKILL = "only_used_by_walter",
	ANNOUNCE_STORYTELLING_ABORT_FIREWENTOUT =
	{
        "only_used_by_walter",
	},
	ANNOUNCE_STORYTELLING_ABORT_NOT_NIGHT =
	{
        "only_used_by_walter",
	},
	ANNOUNCE_WOBY_RETURN =
	{
		"only_used_by_walter",
	},
	ANNOUNCE_WOBY_SIT =
	{
		"only_used_by_walter",
	},
	ANNOUNCE_WOBY_FOLLOW =
	{
		"only_used_by_walter",
	},
	ANNOUNCE_WOBY_PRAISE =
	{
		"only_used_by_walter",
	},
	ANNOUNCE_WOBY_FORAGE =
	{
		"only_used_by_walter",
	},
	ANNOUNCE_WOBY_WORK =
	{
		"only_used_by_walter",
	},
	ANNOUNCE_WOBY_COURIER =
	{
		"only_used_by_walter",
	},
	ANNOUNCE_WOBY_REMEMBERCHEST_FAIL =
	{
		"only_used_by_walter",
	},

    -- wx specific
    ANNOUNCE_WX_SCANNER_NEW_FOUND = "only_used_by_wx78",
    ANNOUNCE_WX_SCANNER_FOUND_NO_DATA = "only_used_by_wx78",

    --quagmire event
    QUAGMIRE_ANNOUNCE_NOTRECIPE = "Mm... those didn't really go together.",
    QUAGMIRE_ANNOUNCE_MEALBURNT = "Oops... spaced out and burned it.",
    QUAGMIRE_ANNOUNCE_LOSE = "Oh... this doesn't feel good.",
    QUAGMIRE_ANNOUNCE_WIN = "Phew... let's head back.",

    ANNOUNCE_ROYALTY =
    {
        "Your Majesty...",
        "Your Highness...",
        "Uh, my liege...",
    },
    ANNOUNCE_ROYALTY_JOKER =
    {
        "Sure... your \"Majesty\".",
        "If you say so, your \"Highness\".",
        "Alright, my \"Liege\"...",
    },

    ANNOUNCE_ATTACH_BUFF_ELECTRICATTACK    = "Whoa... tingly. Way too much energy...",
    ANNOUNCE_ATTACH_BUFF_ATTACK            = "Feeling a little bolder now...",
    ANNOUNCE_ATTACH_BUFF_PLAYERABSORPTION  = "Nice and sturdy... I can take a hit.",
    ANNOUNCE_ATTACH_BUFF_WORKEFFECTIVENESS = "Huh... actually feeling motivated for once.",
    ANNOUNCE_ATTACH_BUFF_MOISTUREIMMUNITY  = "Completely dry... feels a little weird, honestly.",
    ANNOUNCE_ATTACH_BUFF_SLEEPRESISTANCE   = "Wide awake... I almost miss being sleepy.",

    ANNOUNCE_DETACH_BUFF_ELECTRICATTACK    = "Phew... the buzzing finally stopped.",
    ANNOUNCE_DETACH_BUFF_ATTACK            = "Back to my usual quiet self...",
    ANNOUNCE_DETACH_BUFF_PLAYERABSORPTION  = "That nice, safe feeling faded away...",
    ANNOUNCE_DETACH_BUFF_WORKEFFECTIVENESS = "Okay... back to taking things slow.",
    ANNOUNCE_DETACH_BUFF_MOISTUREIMMUNITY  = "Good, I didn't mind getting a little damp anyway.",
    ANNOUNCE_DETACH_BUFF_SLEEPRESISTANCE   = "Aaah... there's the yawns again...",

    ANNOUNCE_OCEANFISHING_LINESNAP = "Oh... it snapped. Swim free, little guy.",
    ANNOUNCE_OCEANFISHING_LINETOOLOOSE = "Line's too loose... should probably reel in.",
    ANNOUNCE_OCEANFISHING_GOTAWAY = "Slipped away... honestly, good for it.",
    ANNOUNCE_OCEANFISHING_BADCAST = "Oops... that was a pretty lazy cast.",
    ANNOUNCE_OCEANFISHING_IDLE_QUOTE =
    {
        "So peaceful out on the water...",
        "No rush... I don't mind just floating here.",
        "Maybe the fish are napping too.",
        "Almost makes me want to just dive in myself...",
    },

    ANNOUNCE_WEIGHT = "Weight: {weight}",
    ANNOUNCE_WEIGHT_HEAVY  = "Weight: {weight}\nWhoa... that's a really big one.",

    ANNOUNCE_WINCH_CLAW_MISS = "Missed... sank right past it.",
    ANNOUNCE_WINCH_CLAW_NO_ITEM = "Nothing down there... just empty water.",

    --Wurt announce strings
    ANNOUNCE_KINGCREATED = "only_used_by_wurt",
    ANNOUNCE_KINGDESTROYED = "only_used_by_wurt",
    ANNOUNCE_CANTBUILDHERE_THRONE = "only_used_by_wurt",
    ANNOUNCE_CANTBUILDHERE_HOUSE = "only_used_by_wurt",
    ANNOUNCE_CANTBUILDHERE_WATCHTOWER = "only_used_by_wurt",
    ANNOUNCE_READ_BOOK =
    {
        BOOK_SLEEP = "only_used_by_wurt",
        BOOK_BIRDS = "only_used_by_wurt",
        BOOK_TENTACLES =  "only_used_by_wurt",
        BOOK_BRIMSTONE = "only_used_by_wurt",
        BOOK_GARDENING = "only_used_by_wurt",
		BOOK_SILVICULTURE = "only_used_by_wurt",
		BOOK_HORTICULTURE = "only_used_by_wurt",

        BOOK_FISH = "only_used_by_wurt",
        BOOK_FIRE = "only_used_by_wurt",
        BOOK_WEB = "only_used_by_wurt",
        BOOK_TEMPERATURE = "only_used_by_wurt",
        BOOK_LIGHT = "only_used_by_wurt",
        BOOK_RAIN = "only_used_by_wurt",
        BOOK_MOON = "only_used_by_wurt",
        BOOK_BEES = "only_used_by_wurt",

        BOOK_HORTICULTURE_UPGRADED = "only_used_by_wurt",
        BOOK_RESEARCH_STATION = "only_used_by_wurt",
        BOOK_LIGHT_UPGRADED = "only_used_by_wurt",
    },

    ANNOUNCE_WEAK_RAT = "This carrat is in no shape to be training.",

    ANNOUNCE_CARRAT_START_RACE = "Let the experim- er, race begin!",

    ANNOUNCE_CARRAT_ERROR_WRONG_WAY = {
        "No, no! You're going the wrong way!",
        "Turn around, white eyes!",
    },
    ANNOUNCE_CARRAT_ERROR_FELL_ASLEEP = "Don't you dare! Wake up, we have a race to win!",
    ANNOUNCE_CARRAT_ERROR_WALKING = "Don't walk, RUN!",
    ANNOUNCE_CARRAT_ERROR_STUNNED = "Get up! GO GO!",

    ANNOUNCE_GHOST_QUEST = "only_used_by_wendy",
    ANNOUNCE_GHOST_HINT = "only_used_by_wendy",
    ANNOUNCE_GHOST_TOY_NEAR = {
        "only_used_by_wendy",
    },
	ANNOUNCE_SISTURN_FULL = "only_used_by_wendy",
    ANNOUNCE_SISTURN_FULL_EVIL = "only_used_by_wendy",
    ANNOUNCE_SISTURN_FULL_BLOSSOM = "only_used_by_wendy",
    ANNOUNCE_ABIGAIL_DEATH = "only_used_by_wendy",
    ANNOUNCE_ABIGAIL_RETRIEVE = "only_used_by_wendy",
	ANNOUNCE_ABIGAIL_LOW_HEALTH = "only_used_by_wendy",
    ANNOUNCE_ABIGAIL_SUMMON =
	{
		LEVEL1 = "only_used_by_wendy",
		LEVEL2 = "only_used_by_wendy",
		LEVEL3 = "only_used_by_wendy",
	},

    ANNOUNCE_GHOSTLYBOND_LEVELUP =
	{
		LEVEL2 = "only_used_by_wendy",
		LEVEL3 = "only_used_by_wendy",
	},

    ANNOUNCE_NOINSPIRATION = "only_used_by_wathgrithr",
    ANNOUNCE_NOTSKILLEDENOUGH = "only_used_by_wathgrithr",
    ANNOUNCE_BATTLESONG_INSTANT_TAUNT_BUFF = "only_used_by_wathgrithr",
    ANNOUNCE_BATTLESONG_INSTANT_PANIC_BUFF = "only_used_by_wathgrithr",
    ANNOUNCE_BATTLESONG_INSTANT_REVIVE_BUFF = "only_used_by_wathgrithr",

    ANNOUNCE_WANDA_YOUNGTONORMAL = "only_used_by_wanda",
    ANNOUNCE_WANDA_NORMALTOOLD = "only_used_by_wanda",
    ANNOUNCE_WANDA_OLDTONORMAL = "only_used_by_wanda",
    ANNOUNCE_WANDA_NORMALTOYOUNG = "only_used_by_wanda",

	ANNOUNCE_POCKETWATCH_PORTAL = "Oof... time travel is way too dizzying for me.",

    ANNOUNCE_POCKETWATCH_MARK = "only_used_by_wanda",
    ANNOUNCE_POCKETWATCH_RECALL = "only_used_by_wanda",
    ANNOUNCE_POCKETWATCH_OPEN_PORTAL = "only_used_by_wanda",
    ANNOUNCE_POCKETWATCH_OPEN_PORTAL_DIFFERENTSHARD = "only_used_by_wanda",

    ANNOUNCE_ARCHIVE_NEW_KNOWLEDGE = "Oh... quiet old memories, tucked into my head.",
    ANNOUNCE_ARCHIVE_OLD_KNOWLEDGE = "I already remember that one...",
    ANNOUNCE_ARCHIVE_NO_POWER = "All asleep... maybe it needs a spark.",

    ANNOUNCE_PLANT_RESEARCHED =
    {
        "I think I understand you a little better now...",
    },

    ANNOUNCE_PLANT_RANDOMSEED = "Let's see what you feel like growing into...",

    ANNOUNCE_FERTILIZER_RESEARCHED = "Mm... not very pleasant, but plants seem to like it.",

    ANNOUNCE_FIRENETTLE_TOXIN =
    {
        "Ow... burning up inside...",
        "Too hot, too hot... need cool water...",
    },
    ANNOUNCE_FIRENETTLE_TOXIN_DONE = "Phew... finally cooled down. Never touching those again.",

    ANNOUNCE_TALK_TO_PLANTS =
    {
        "Take your time... no rush to grow.",
        "Nice and quiet out here, isn't it?",
        "I'll keep the harsh stuff away from you...",
        "You're doing great, little sprout.",
        "Thank you for just listening...",
    },

    ANNOUNCE_KITCOON_HIDEANDSEEK_START = "3... 2... 1... okay, drifting over now.",
    ANNOUNCE_KITCOON_HIDEANDSEEK_JOIN = "Aww... a quiet little game of hide and seek.",
    ANNOUNCE_KITCOON_HIDANDSEEK_FOUND =
    {
        "There you are...",
        "Found you, little one.",
        "Good hiding spot, though.",
        "Peekaboo...",
    },
    ANNOUNCE_KITCOON_HIDANDSEEK_FOUND_ONE_MORE = "Just one last little hider left...",
    ANNOUNCE_KITCOON_HIDANDSEEK_FOUND_LAST_ONE = "Got the last one... good game.",
    ANNOUNCE_KITCOON_HIDANDSEEK_FOUND_LAST_ONE_TEAM = "{name} found the last one... nice job.",
    ANNOUNCE_KITCOON_HIDANDSEEK_TIME_ALMOST_UP = "They might be getting tired of waiting...",
    ANNOUNCE_KITCOON_HIDANDSEEK_LOSEGAME = "Aw... guess they wandered off to nap instead.",
    ANNOUNCE_KITCOON_HIDANDSEEK_TOOFAR = "Too far out... they probably stayed closer.",
    ANNOUNCE_KITCOON_HIDANDSEEK_TOOFAR_RETURN = "They should be tucked away nearby...",
    ANNOUNCE_KITCOON_FOUND_IN_THE_WILD = "Oh, hello... didn't mean to startle you.",

    ANNOUNCE_TICOON_START_TRACKING = "He caught a trail... lead the way.",
    ANNOUNCE_TICOON_NOTHING_TO_TRACK = "Nothing around, I guess...",
    ANNOUNCE_TICOON_WAITING_FOR_LEADER = "Oh, right... I'm coming, I'm coming.",
    ANNOUNCE_TICOON_GET_LEADER_ATTENTION = "Okay, okay... I'm following.",
    ANNOUNCE_TICOON_NEAR_KITCOON = "Looks like we're getting close...",
    ANNOUNCE_TICOON_LOST_KITCOON = "Oh... someone else beat us to it.",
    ANNOUNCE_TICOON_ABANDONED = "Alright... I'll look for them at my own pace.",
    ANNOUNCE_TICOON_DEAD = "Oh no... rest easy, little guy.",

    -- YOTB
    ANNOUNCE_CALL_BEEF = "Hey... come on over.",
    ANNOUNCE_CANTBUILDHERE_YOTB_POST = "Too far out of sight for the judge...",
    ANNOUNCE_YOTB_LEARN_NEW_PATTERN = "Ooh... that's a cozy little style.",

    -- AE4AE
    ANNOUNCE_EYEOFTERROR_ARRIVE = "Um... why is a giant eye staring at me?",
    ANNOUNCE_EYEOFTERROR_FLYBACK = "Oh, it came back...",
    ANNOUNCE_EYEOFTERROR_FLYAWAY = "Leaving already? Honestly, I don't mind...",

    -- PIRATES
    ANNOUNCE_CANT_ESCAPE_CURSE = "Of course it sticks around...",
    ANNOUNCE_MONKEY_CURSE_1 = "Ugh... feeling way too jittery...",
    ANNOUNCE_MONKEY_CURSE_CHANGE = "Wait... where did my fins go?! Too much fur!",
    ANNOUNCE_MONKEY_CURSE_CHANGEBACK = "Phew... back to normal. That was way too chaotic.",

    ANNOUNCE_PIRATES_ARRIVE = "Oh no... that singing means noisy company.",

    ANNOUNCE_BOOK_MOON_DAYTIME = "only_used_by_waxwell_and_wicker",

    ANNOUNCE_OFF_SCRIPT = "Mm... pretty sure that wasn't supposed to happen.",

    ANNOUNCE_COZY_SLEEP = "Mmm... that was such a good rest.",

    --
    ANNOUNCE_TOOL_TOOWEAK = "This isn't strong enough... need something sturdier.",

    ANNOUNCE_LUNAR_RIFT_MAX = "Ugh... that moonlight is way too bright and sharp.",
    ANNOUNCE_SHADOW_RIFT_MAX = "That darkness feels... wrong. Not peaceful at all.",

    ANNOUNCE_SCRAPBOOK_FULL = "I've already noted all of these down.",

    ANNOUNCE_CHAIR_ON_FIRE = "This is... definitely not fine. Too hot!",

    ANNOUNCE_HEALINGSALVE_ACIDBUFF_DONE = "The salve wore off... should probably put more on.",

    ANNOUNCE_COACH = 
    {
        "only_used_by_wolfgang",
        "only_used_by_wolfgang",
        "only_used_by_wolfgang",
        "only_used_by_wolfgang",
        "only_used_by_wolfgang",
        "only_used_by_wolfgang",
        "only_used_by_wolfgang",
        "only_used_by_wolfgang",
        "only_used_by_wolfgang",
    },
    ANNOUNCE_WOLFGANG_WIMPY_COACHING = "only_used_by_wolfgang",
    ANNOUNCE_WOLFGANG_MIGHTY_COACHING = "only_used_by_wolfgang",
    ANNOUNCE_WOLFGANG_BEGIN_COACHING = "only_used_by_wolfgang",
    ANNOUNCE_WOLFGANG_END_COACHING = "only_used_by_wolfgang",
    ANNOUNCE_WOLFGANG_NOTEAM = 
    {
        "only_used_by_wolfgang",
        "only_used_by_wolfgang",
        "only_used_by_wolfgang",
    },

    ANNOUNCE_YOTD_NOBOATS = "Should probably bring my boat a little closer...",
    ANNOUNCE_YOTD_NOCHECKPOINTS = "Need to set up some checkpoints first... no rush.",
    ANNOUNCE_YOTD_NOTENOUGHBOATS = "Looks like there's no room for anyone else.",

    ANNOUNCE_OTTERBOAT_OUTOFSHALLOWS = "Oops... this little boat doesn't belong in the deep.",
    ANNOUNCE_OTTERBOAT_DENBROKEN = "Oh... breaking that might've stirred things up.",

    ANNOUNCE_GATHER_MERM = "Looks like a merm thing... I'll stay out of the way.",

    -- rifts 4
    ANNOUNCE_EXIT_GELBLOB = "Ugh... that was way too sticky to swim through.",
    ANNOUNCE_SHADOWTHRALL_STEALTH = "Ow! Hey... where did it go?",
    ANNOUNCE_RABBITKING_AGGRESSIVE = "Something's clawing its way up... doesn't sound friendly.",
    ANNOUNCE_RABBITKING_PASSIVE = "Soft little paws shuffling under the dirt...",
    ANNOUNCE_RABBITKING_LUCKY = "Oh... what a strange little rabbit.",
    ANNOUNCE_RABBITKING_LUCKYCAUGHT = "Gotcha... gentle now.",
    ANNOUNCE_RABBITKINGHORN_BADSPAWNPOINT = "Guess the rabbits don't like this spot...",

    -- Hallowed Nights 2024
    ANNOUNCE_NOPUMPKINCARVINGONFIRE = "Too hot to carve... it's burning.",

    -- Winter's Feast 2024
    ANNOUNCE_SNOWBALL_TOO_BIG = "That's as big as it gets... nice and chilly.",
    ANNOUNCE_SNOWBALL_NO_SNOW = "Not enough snow here to roll one...",

    -- Meta 5
    ANNOUNCE_WENDY_BABYSITTER_SET = "only_used_by_wendy",
    ANNOUNCE_WENDY_BABYSITTER_STOP = "only_used_by_wendy",

    ANNOUNCE_WORTOX_REVIVER_FAILTELEPORT = "Hmm... guess that didn't quite work.",

    ANNOUNCE_NO_ABIGAIL_FLOWER = "only_used_by_wendy",

    ANNOUNCE_ELIXIR_BOOSTED = "Ooh... feeling strangely light.",
    ANNOUNCE_ELIXIR_GHOSTVISION = "Everything looks a little ghostly... kind of calm, actually.",
    ANNOUNCE_ELIXIR_PLAYER_SPEED = "Whoa... moving way faster than I'm used to.",

    ANNOUNCE_ELIXIR_TOO_SUPER = "Mm... that one feels a bit too intense.",

    -- Rift 5

    ANNOUNCE_LUNARGUARDIAN_INCOMING = "Oh no... it's back.",
    ANNOUNCE_FLOATER_HELD = "Oh... thanks for the lift. I don't mind floating, though.",
    ANNOUNCE_FLOATER_LETGO = "Wait, not so faaast—",

    -- rifts5.1
    ANNOUNCE_LUNARHAIL_BIRD_SOUNDS = "That's a lot of restless birds up there...",
    ANNOUNCE_LUNARHAIL_BIRD_CORPSES = "Oh... poor things are falling right out of the sky.",
    ANNOUNCE_FLOAT_SWIM_TIRED = "Ugh... even my fins are tired now.",
    ANOUNCE_MUTATED_BIRD_ATTACK = "Ack! Too many beaks!",

    -- Rift 6
    ANNOUNCE_WEAPON_TOOWEAK = "This isn't strong enough... need something sturdier.",
    ANNOUNCE_VAULT_TELEPORTER_DOES_NOTHING = "Nothing happened... maybe the other side's asleep.",

    -- Rift 6.1
    ANNOUNCE_LIGHTSOUT_SHADOWHAND = "Hey... what are you doing down here?",

    -- Hallowed Nights 2025
    ANNOUNCE_MUTATED_BUZZARD_ARRIVAL = "Uh... those birds don't look right. Stay close.", -- Mutated buzzards arrive to lurk and circle the player

    -- Winter's Feast 2025
    ANNOUNCE_HERMITCRAB_SHELL_BADTELEPORTPOINT = "Huh... didn't go anywhere.",
    ANNOUNCE_HERMITCRAB_SHELL_ARRIVE = "Ugh... dizzy. Definitely not my favorite way to travel.",

    -- Year of the Clockwork Knight
    ANNOUNCE_YOTH_ONCOOLDOWN = "They're resting right now... give them a moment.",
    -- Post-YOTH
    ANNOUNCE_MAX_CLOCKWORKS = "Two is plenty... any more would get too noisy.",

    -- wx specific
    ANNOUNCE_WX_SCANNER_HITDOWN_BY_CAT = "only_used_by_wx78",
    ANNOUNCE_WX_TASER_BUILDUP = "only_used_by_wx78", -- Wx is building up charge when getting hit, nearing EMP blast
    ANNOUNCE_WX_TASER_ABOUTTOEXPLODE = "only_used_by_wx78", -- Wx is fully charged and about to release it. Take cover!
    ANNOUNCE_WX_TASER_POSTEXPLOSION = "only_used_by_wx78", -- Wx has exploded and released all the build up, now they can say something about how invigorating it was.
    ANNOUNCE_WX_NIGHTMARECHARGE = "only_used_by_wx78", -- WX ate/used a nightmare fuel, giving them full charge temporarily
    ANNOUNCE_WX_NIGHTMAREDISCHARGE = "only_used_by_wx78", -- WX's temporary full charge ran out.

    -- Rifts 7

    ANNOUNCE_MITEGLAND_DEBUFF =
    {
        "Ow... burning up inside...",
        "Too hot... my stomach hates this...",
    },
    ANNOUNCE_MITEGLAND_DEBUFF_DONE = "Phew... finally cooled down.",
    ANNOUNCE_GOT_DECON_MISTED = "Whoa... missed me. Barely.",
    ANNOUNCE_VAULT_SHADOW_ASSIST = "Oh... thank you. Nice to meet friendly shadows.",
    ANNOUNCE_HEALINGSALVE_FUMAROLEBUFF_DONE = "The cooling balm wore off... better put more on.", --fire immunity expired
    ANNOUNCE_SECURITY_PULSE_FOLLOWING = "Um... it's following me. Please don't zap me.", -- Security spark attached to us due to us holding Waymark Compass.

    -- Rifts 8

    -- after the final fight when Charlie goes MIA and isn't the night monster anymore
    ANNOUNCE_GRUE_NOCHARLIE = "Someone's in the dark... wait, that doesn't feel familiar.",
    ANNOUNCE_GRUE_NOCHARLIE_ATTACK = "Ow! Hey, stop biting!",
    ANNOUNCE_GRUE_NOCHARLIE_MISSED = "only_used_by_winona", --winona specific

    ANNOUNCE_STOMP_SHROUDEN = "There... stay down now.",

    ANNOUNCE_DREADSTONE_SPIKE_EXPLODING = "Too bright, it's going to burst—get back!", -- exploding because of enlightenment.

    -- Winter's Feast 2026

    ANNOUNCE_ATTACH_BUFF_FREEZEATTACK = "Ooh... nice and frosty. Feels right at home.", -- players attack builds up freeze on enemy slightly when attacking
    ANNOUNCE_DETACH_BUFF_FREEZEATTACK = "Aw... the chill faded away.", -- it's worn off now.

    ANNOUNCE_ARMOR_WINTERSFEASTBUG_RUNG = "Loud... but at least it blocked the hit.",
    ANNOUNCE_WINTERSFEASTBUG_BUGBELL_TOOMANYBUGS = "That's plenty of bugs already...",
    ANNOUNCE_WINTERSFEASTBUG_BUGBELL_UNDERGROUND = "Guess they don't like coming down here.", -- can't summon them underground.

    ANNOUNCE_WINTERSFEASTCANDLE_EVENT_BEGIN = "All that jingling... I think the candle called them over.", -- the candle event is starting, the bugs are coming (they heard a bunch of jingling)

    ANNOUNCE_CAN_ICESKATE = "Oh, nice... almost feels like gliding through water.",

    BATTLECRY =
    {
        GENERIC = "Please just stay back...",
        PIG = "Sorry... you didn't leave me a choice.",
        PREY = "I'm sorry, little one...",
        SPIDER = "Shoo... leave us alone.",
        SPIDER_WARRIOR = "Back off... I won't let you hurt anyone.",
        DEER = "Sorry... I really need to do this.",
    },
    COMBAT_QUIT =
    {
        GENERIC = "Phew... glad that's over.",
        PIG = "Yeah... let's both just walk away.",
        PREY = "Too fast for me... that's fine.",
        SPIDER = "Good... stay over there.",
        SPIDER_WARRIOR = "Go on, shoo...",
    },

	DESCRIBE =
    {
        MULTIPLAYER_PORTAL = "So that's how we all drifted in here...",
        MULTIPLAYER_PORTAL_MOONROCK = "It hums a little quieter now... still feels strange.",
        MOONROCKIDOL = "Cold stone... doesn't feel very welcoming.",
        CONSTRUCTION_PLANS = "Step-by-step plans... guess I can take it slow.",

        ANTLION =
        {
            GENERIC = "It's waiting for a gift... better keep it calm.",
            VERYHAPPY = "Nice and peaceful now. Good.",
            UNHAPPY = "Oh no... it looks really restless.",
        },
        ANTLIONTRINKET = "A shiny little keepsake... someone might like it.",
        SANDSPIKE = "Whoa... too sharp, too close.",
        SANDBLOCK = "Dry and scratchy... not a fan of sand.",
        GLASSSPIKE = "Frozen in place... at least it didn't hit me.",
        GLASSBLOCK = "Smooth and still... much nicer than loose sand.",
        ABIGAIL_FLOWER =
        {
            GENERIC = "A quiet little bloom... feels a bit like home.",
            LEVEL1 = "Shh... she just needs some quiet time.",
            LEVEL2 = "She's drifting a little closer now...",
            LEVEL3 = "She looks ready to protect her sister.",

            -- deprecated
            LONG = "Something gentle is resting inside...",
            MEDIUM = "It's humming softly...",
            SOON = "Almost awake now...",
            HAUNTED_POCKET = "I think it wants to be set down.",
            HAUNTED_GROUND = "It floats right above the dirt...",
        },

        BALLOONS_EMPTY = "Little deflated rubber pouches...",
        BALLOON = "Just drifting on the breeze... I can relate.",
        BALLOONPARTY = "Too bright and likely to pop... makes me flinch.",
        BALLOONSPEED =
        {
            DEFLATED = "All out of air... back to being still.",
            GENERIC = "Helps you glide faster... handy, I suppose.",
        },
        BALLOONVEST = "Squeaks way too much... and I float fine on my own.",
        BALLOONHAT = "A bit silly... and way too squeaky near my ears.",

        BERNIE_INACTIVE =
        {
            BROKEN = "Poor little bear... all worn out.",
            GENERIC = "A little singed, but clearly well-loved.",
        },

        BERNIE_ACTIVE = "Oh... he's walking around. Good on him.",
        BERNIE_BIG = "Whoa... okay, I'll stay out of his way.",

        BOOKSTATION =
        {
            GENERIC = "Nice and quiet... like a cozy little library.",
            BURNT = "All turned to ash... what a shame.",
        },
        BOOK_BIRDS = "A whole book of loud, fluttering things...",
        BOOK_TENTACLES = "Reminds me of deeper waters... the unfriendly parts.",
        BOOK_GARDENING = "Ooh... tips for keeping plants happy.",
        BOOK_SILVICULTURE = "Stories about helping trees grow strong... I like that.",
        BOOK_HORTICULTURE = "Good reading for a quiet afternoon in the garden.",
        BOOK_SLEEP = "Just looking at the cover makes me yawn...",
        BOOK_BRIMSTONE = "Way too hot and loud for my taste.",

        BOOK_FISH = "Hey... some of these look almost like distant cousins.",
        BOOK_FIRE = "Nope... keeping that one closed.",
        BOOK_WEB = "Full of skittering legs... maybe later.",
        BOOK_TEMPERATURE = "Hopefully there's a chapter on staying cool.",
        BOOK_LIGHT = "Too bright... I'd have to squint just to read it.",
        BOOK_RAIN = "Now that sounds like a lovely read.",
        BOOK_MOON = "Cold and pale... a little unsettling, honestly.",
        BOOK_BEES = "I can almost hear the buzzing through the pages...",

        BOOK_HORTICULTURE_UPGRADED = "Even more garden secrets... Wilto would've liked reading this with me.",
        BOOK_RESEARCH_STATION = "So many neat little notes tucked inside...",
        BOOK_LIGHT_UPGRADED = "Even brighter... my eyes hurt just thinking about it.",

        FIREPEN = "A pen that burns? Definitely not holding that.",

        PLAYER =
        {
            GENERIC = "Hey there, %s...",
            ATTACKER = "%s is acting a little tense...",
            MURDERER = "Stay back, %s... I won't let you hurt anyone.",
            REVIVER = "Thanks for looking out for us, %s.",
            GHOST = "Hold on, %s... let's get you back.",
            FIRESTARTER = "Please don't burn everything down, %s...",
        },
        WILSON =
        {
            GENERIC = "Hey, %s... working on something new?",
            ATTACKER = "Easy there, %s... take a breath.",
            MURDERER = "That's not science, %s... stay away.",
            REVIVER = "Good to have a clever head around, %s.",
            GHOST = "Don't worry, %s... I'll go find a heart.",
            FIRESTARTER = "Did an experiment catch fire again, %s?",
        },
        WOLFGANG =
        {
            GENERIC = "Hi, %s... feeling strong today?",
            ATTACKER = "Um... %s looks a bit too fired up.",
            MURDERER = "I don't want to fight you, %s... but I will.",
            REVIVER = "Big guy with a really gentle heart... thanks, %s.",
            GHOST = "Even the strongest need a hand sometimes, %s.",
            FIRESTARTER = "Careful with the flames, %s... too hot.",
        },
        WAXWELL =
        {
            GENERIC = "Hello, %s... your shadows feel a bit sharp today.",
            ATTACKER = "I don't like that look, %s...",
            MURDERER = "Your kind of darkness is cruel, %s. Back off.",
            REVIVER = "Oh... thank you, %s. That was actually kind.",
            GHOST = "Need a hand, %s? I'll get a heart... no rush.",
            FIRESTARTER = "Trying to light up the dark, %s?",
        },
        WX78 =
        {
            GENERIC = "Hi, %s... try not to spark near me, okay?",
            ATTACKER = "%s is making angry whirring noises...",
            MURDERER = "Stop right there, %s. You're going too far.",
            REVIVER = "Huh... maybe you're softer inside than you act, %s.",
            GHOST = "Even metal things need a heart sometimes, %s.",
            FIRESTARTER = "Careful, %s... you'll overheat.",
        },
        WILLOW =
        {
            GENERIC = "Hi, %s... please keep the lighter away from my fins.",
            ATTACKER = "%s is fidgeting with that lighter again...",
            MURDERER = "Too far, %s! Put the fire out!",
            REVIVER = "Thanks, %s... warmer heart than I expected.",
            GHOST = "Hold still, %s... I'll bring you back.",
            FIRESTARTER = "Why does it always have to be fire, %s...",
        },
        WENDY =
        {
            GENERIC = "Hey, %s... nice and quiet today, isn't it?",
            ATTACKER = "%s looks a little too serious...",
            MURDERER = "I thought we understood each other, %s... stop.",
            REVIVER = "Thank you, %s. You're always gentle with spirits.",
            GHOST = "Wait right there, %s... Abigail misses you.",
            FIRESTARTER = "Wasn't expecting flames from you, %s...",
        },
        WOODIE =
        {
            GENERIC = "Hey, %s... take it easy on the trees, okay?",
            ATTACKER = "%s is gripping that axe a little tight...",
            MURDERER = "Put the axe down, %s. I mean it.",
            REVIVER = "Thanks, %s. Solid as an old oak.",
            GHOST = "Hang tight, %s... I'll get you patched up.",
            BEAVER = "Whoa... %s is way too busy chewing right now.",
            BEAVERGHOST = "Even giant beavers need a rest, %s...",
            MOOSE = "Big, loud, and antlered... staying out of %s's way.",
            MOOSEGHOST = "Let's get you back to normal, %s...",
            GOOSE = "Looks like %s is gliding along nicely.",
            GOOSEGHOST = "Poor thing... hold on, %s.",
            FIRESTARTER = "Hey, %s... fire's bad for the woods.",
        },
        WICKERBOTTOM =
        {
            GENERIC = "Hello, %s... reading anything interesting?",
            ATTACKER = "Uh-oh... %s looks like she's about to scold me.",
            MURDERER = "Please stop, %s... I don't want to hurt you.",
            REVIVER = "Thank you, %s. Always calm and prepared.",
            GHOST = "Stay right there, %s... I'll fetch a heart.",
            FIRESTARTER = "That doesn't seem very safe for your books, %s.",
        },
        WES =
        {
            GENERIC = "Hey, %s... feeling alright?",
            ATTACKER = "Silent... and suddenly a bit scary, %s.",
            MURDERER = "I'm not letting you hurt anyone, %s.",
            REVIVER = "Not a word, just helping out... thanks, %s.",
            GHOST = "Don't worry, %s... I understand. I'll get a heart.",
            FIRESTARTER = "You didn't say a word, and yet... fire, %s.",
        },
        WEBBER =
        {
            GENERIC = "Hi, %s... staying cozy?",
            ATTACKER = "Hey, easy now, %s...",
            MURDERER = "Stop it, %s! I won't let you bite anyone!",
            REVIVER = "You're such a sweet kid, %s. Thank you.",
            GHOST = "Aw, poor thing... I'll bring you back soon, %s.",
            FIRESTARTER = "Fire and webs don't mix, %s... be careful.",
        },
        WATHGRITHR =
        {
            GENERIC = "Hi, %s... you're always so loud and ready to go.",
            ATTACKER = "Um... please don't point that spear at me, %s.",
            MURDERER = "I'll block every swing if I have to, %s!",
            REVIVER = "Thank you, %s... sturdy as ever.",
            GHOST = "Not time for Valhalla yet, %s... hang on.",
            FIRESTARTER = "A little too dramatic with the flames, %s...",
        },
        WINONA =
        {
            GENERIC = "Hey, %s... working hard as usual?",
            ATTACKER = "%s looks ready to swing that wrench...",
            MURDERER = "Back off, %s... I won't let you through.",
            REVIVER = "Always fixing things—and us. Thanks, %s.",
            GHOST = "Take a breather, %s... I'll go get a heart.",
            FIRESTARTER = "Pretty sure that's a safety violation, %s...",
        },
        WORTOX =
        {
            GENERIC = "Hi, %s... please don't sneak up on me, okay?",
            ATTACKER = "%s's grin looks a little too sharp today...",
            MURDERER = "No more tricks, %s. Stay back.",
            REVIVER = "Thanks, %s... you're nicer than you let on.",
            GHOST = "Wait... how does an imp even become a ghost, %s?",
            FIRESTARTER = "That's not a very funny prank, %s...",
        },
        WORMWOOD =
        {
            GENERIC = "Hey, %s... how's the soil feeling today?",
            ATTACKER = "Easy, %s... you're getting prickly.",
            MURDERER = "I love plants, %s, but I can't let you hurt anyone.",
            REVIVER = "Thank you, %s... always looking after your friends.",
            GHOST = "Hang in there, little sprout... I'll help, %s.",
            FIRESTARTER = "Careful, %s! You really shouldn't play with fire!",
        },
        WARLY =
        {
            GENERIC = "Hey, %s... something smells really comforting.",
            ATTACKER = "%s looks a little stressed out...",
            MURDERER = "Stay back, %s... I don't want to fight you.",
            REVIVER = "Always taking care of everyone... thank you, %s.",
            GHOST = "Don't worry, %s... I'll get a heart for you.",
            FIRESTARTER = "I think the stove got away from you, %s...",
        },

        WURT =
        {
            GENERIC = "Hi, %s... nice to see another water friend.",
            ATTACKER = "Hey, easy with the claws, %s...",
            MURDERER = "Stop, %s! I won't let you hurt my friends!",
            REVIVER = "Thank you, %s... you're a good friend.",
            GHOST = "Hold on, %s... let's get you back in the water.",
            FIRESTARTER = "Fire dries out scales, %s... be careful!",
        },

        WALTER =
        {
            GENERIC = "Hey, %s... tell Woby I said hi.",
            ATTACKER = "Please don't aim that slingshot over here, %s...",
            MURDERER = "That's not very scout-like, %s. Stay back.",
            REVIVER = "Always ready to help out... thanks, %s.",
            GHOST = "Don't worry, %s... I'll find a heart before Woby gets sad.",
            FIRESTARTER = "That's way too big to be a campfire, %s...",
        },

        WANDA =
        {
            GENERIC = "Hey, %s... always in such a hurry.",
            ATTACKER = "Whoa, slow down, %s... take a breath.",
            MURDERER = "I'm not letting you hurt anyone, %s.",
            REVIVER = "Right on time... thank you, %s.",
            GHOST = "No rush... well, okay, a little rush. I'll get a heart, %s.",
            FIRESTARTER = "Did the timeline really need that on fire, %s?",
        },

        WONKEY =
        {
            GENERIC = "Oh... a very noisy little monkey.",
            ATTACKER = "Hey, quit throwing things...",
            MURDERER = "Okay, too chaotic—stay back!",
            REVIVER = "Wait... thank you, little monkey.",
            GHOST = "Even as a ghost, it looks restless...",
            FIRESTARTER = "Please don't hand monkeys fire...",
        },

        MIGRATION_PORTAL =
        {
        --    GENERIC = "If I had any friends, this could take me to them.",
        --    OPEN = "If I step through, will I still be me?",
        --    FULL = "It seems to be popular over there.",
        },
        GLOMMER =
        {
            GENERIC = "It's cute, in a gross kind of way.",
            SLEEPING = "Snug as a bug.",
        },
        GLOMMERFLOWER =
        {
            GENERIC = "The petals shimmer in the light.",
            DEAD = "The petals droop and shimmer in the light.",
        },
        GLOMMERWINGS = "These would look empirically amazing on a helmet!",
        GLOMMERFUEL = "This goop smells foul.",
        BELL = "Dingalingaling.",
        STATUEGLOMMER =
        {
            GENERIC = "I'm not sure what that's supposed to be.",
            EMPTY = "I broke it. For science.",
        },

        LAVA_POND_ROCK = "As gneiss a place as any.",

		WEBBERSKULL = "Poor little guy. He deserves a proper funeral.",
		WORMLIGHT = "Looks delicious.",
		WORMLIGHT_LESSER = "Kinda wrinkled.",
		WORM =
		{
		    PLANT = "Seems safe to me.",
		    DIRT = "Just looks like a pile of dirt.",
		    WORM = "It's a worm!",
		},
        WORMLIGHT_PLANT = "Seems safe to me.",
		MOLE =
		{
			HELD = "Nowhere left to dig, my friend.",
			UNDERGROUND = "Something's under there, searching for minerals.",
			ABOVEGROUND = "I'd sure like to whack that mole... thing.",
		},
		MOLEHILL = "What a nice, homey hole in the ground!",
		MOLEHAT = "A wretched stench, but excellent visibility.",

		EEL = "This will make a delicious meal.",
		EEL_COOKED = "Smells great!",
		UNAGI = "I hope this doesn't make anyone eel!",
		EYETURRET = "I hope it doesn't turn on me.",
		EYETURRET_ITEM = "I think it's sleeping.",
		MINOTAURHORN = "Wow! I'm glad that didn't gore me!",
		MINOTAURCHEST = "It may contain a bigger something fantastic! Or horrible.",
		THULECITE_PIECES = "It's some smaller chunks of Thulecite.",
		POND_ALGAE = "Some algae by a pond.",
		GREENSTAFF = "This will come in handy.",
		GIFT = "Is that for me?",
        GIFTWRAP = "That's a wrap!",
		POTTEDFERN = "A fern in a pot.",
        SUCCULENT_POTTED = "A succulent in a pot.",
		SUCCULENT_PLANT = "Aloe there.",
		SUCCULENT_PICKED = "I could eat that, but I'd rather not.",
		SENTRYWARD = "That's an entirely scientific mapping tool.",
        TOWNPORTAL =
        {
			GENERIC = "This pyramid controls the sands.",
			ACTIVE = "Ready for departiculation.",
		},
        TOWNPORTALTALISMAN =
        {
			GENERIC = "A mini departiculator.",
			ACTIVE = "A more sane person would walk.",
		},
        WETPAPER = "I hope it dries off soon.",
        WETPOUCH = "This package is barely holding together.",
        MOONROCK_PIECES = "I could probably break that.",
        MOONBASE =
        {
            GENERIC = "There's a hole in the middle for something to go in.",
            BROKEN = "It's all smashed up.",
            STAFFED = "Now what?",
            WRONGSTAFF = "I have a distinct feeling this isn't right.",
            MOONSTAFF = "The stone lit it up somehow.",
        },
        MOONDIAL =
        {
			GENERIC = "Water amplifies the science, allowing us to measure the moon.",
			NIGHT_NEW = "It's a new moon.",
			NIGHT_WAX = "The moon is waxing.",
			NIGHT_FULL = "It's a full moon.",
			NIGHT_WANE = "The moon is waning.",
			CAVE = "There's no moon down here to measure.",
			WEREBEAVER = "only_used_by_woodie", --woodie specific
			GLASSED = "I have the strangest feeling I'm being watched.",
        },
		THULECITE = "I wonder where this is from?",
		ARMORRUINS = "It's oddly light.",
		ARMORSKELETON = "No bones about it.",
		SKELETONHAT = "It gives me terrible visions.",
		RUINS_BAT = "It has quite a heft to it.",
		RUINSHAT = "How's my hair?",
		NIGHTMARE_TIMEPIECE =
		{
            CALM = "All is well.",
            WARN = "Getting pretty magical around here.",
            WAXING = "It's becoming more concentrated!",
            STEADY = "It seems to be staying steady.",
            WANING = "Feels like it's receding.",
            DAWN = "The nightmare is almost gone!",
            NOMAGIC = "There's no magic around here.",
		},
		BISHOP_NIGHTMARE = "It's falling apart!",
		ROOK_NIGHTMARE = "Terrifying!",
		KNIGHT_NIGHTMARE = "It's a knightmare!",
		MINOTAUR = "That thing doesn't look happy.",
		SPIDER_DROPPER = "Note to self: Don't look up.",
		NIGHTMARELIGHT = "I wonder what function this served.",
		NIGHTSTICK = "It's electric!",
		GREENGEM = "It's green and gemmy.",
		MULTITOOL_AXE_PICKAXE = "It's brilliant!",
		ORANGESTAFF = "This beats walking.",
		YELLOWAMULET = "Warm to the touch.",
		GREENAMULET = "No base should be without one!",
		SLURPERPELT = "Doesn't look all that much different dead.",

		SLURPER = "It's so hairy!",
		SLURPER_PELT = "Doesn't look all that much different dead.",
		ARMORSLURPER = "A soggy, sustaining, succulent suit.",
		ORANGEAMULET = "Teleportation can be so useful.",
		YELLOWSTAFF = "A genius invention... a gem on a stick.",
		YELLOWGEM = "This gem is yellow.",
		ORANGEGEM = "It's an orange gem.",
        OPALSTAFF = "It's scientifically proven that gems look better on top of sticks.",
        OPALPRECIOUSGEM = "This gem seems special.",
        TELEBASE =
		{
			VALID = "It's ready to go.",
			GEMS = "It needs more purple gems.",
		},
		GEMSOCKET =
		{
			VALID = "Looks ready.",
			GEMS = "It needs a gem.",
		},
		STAFFLIGHT = "That seems really dangerous.",
        STAFFCOLDLIGHT = "Brr! Chilling.",

        ANCIENT_ALTAR = "An ancient and mysterious structure.",

        ANCIENT_ALTAR_BROKEN = "This seems to be broken.",

        ANCIENT_STATUE = "It seems to throb out of tune with the world.",

        LICHEN = "Only a cyanobacteria could grow in this light.",
		CUTLICHEN = "Nutritious, but it won't last long.",

		CAVE_BANANA = "It's mushy.",
		CAVE_BANANA_COOKED = "Yum!",
		CAVE_BANANA_TREE = "It's dubiously photosynthetical.",
        ROCKY =
        {
            GENERIC = "It has terrifying claws.",
            BOULDER = "It wouldn't fit in my pocket.", -- in boulder state, it looks like a normal boulder
            ACID = "Did it get smaller?", -- in acid form
        },

		COMPASS =
		{
			GENERIC="Which way am I facing?",
			N = "North.",
			S = "South.",
			E = "East.",
			W = "West.",
			NE = "Northeast.",
			SE = "Southeast.",
			NW = "Northwest.",
			SW = "Southwest.",
		},

        HOUNDSTOOTH = "It's sharp!",
        ARMORSNURTLESHELL = "It sticks to your back when you wear it.",
        BAT =
        {
            GENERIC = "Ack! That's terrifying!",
            ACID = "A creature of the nitre!", -- in acid form
        },
        BATBAT = "I bet I could fly if I held two of them.",
        BATWING = "I hate those things, even when they're dead.",
        BATWING_COOKED = "At least it's not coming back.",
        BATCAVE = "I don't want to wake them.",
        BEDROLL_FURRY = "It's so warm and comfy.",
        BUNNYMAN = "I am filled with an irresistible urge to do science.",
        FLOWER_CAVE = "Science makes it glow.",
        GUANO = "Another flavor of poop.",
        LANTERN = "A more civilized light.",
        LIGHTBULB = "It's strangely tasty looking.",
        MANRABBIT_TAIL = "I feel a lil better when I hold one.",
        MUSHROOMHAT = "Makes the wearer look like a fun guy.",
        MUSHROOM_LIGHT2 =
        {
            ON = "Blue is obviously the most scientific color.",
            OFF = "We could make a prime light source with some primary colors.",
            BURNT = "I didn't mildew it, I swear.",
        },
        MUSHROOM_LIGHT =
        {
            ON = "Science makes it light up.",
            OFF = "It's a big, science-y 'shroom.",
            BURNT = "Comboletely burnt.",
        },
        SLEEPBOMB = "It makes snooze circles when I throw it.",
        MUSHROOMBOMB = "A mushroom cloud in the making!",
        SHROOM_SKIN = "Warts and all!",
        TOADSTOOL_CAP =
        {
            EMPTY = "Just a hole in the ground.",
            INGROUND = "There's something poking out.",
            GENERIC = "That toadstool's just asking to be cut down.",
        },
        TOADSTOOL =
        {
            GENERIC = "Yeesh! I'm not kissing that!",
            RAGE = "He's hopping mad now!",
        },
        MUSHROOMSPROUT =
        {
            GENERIC = "How scientific!",
            BURNT = "How im-morel!",
        },
        MUSHTREE_TALL =
        {
            GENERIC = "That mushroom got too big for its own good.",
            BLOOM = "You can't tell from far away, but it's quite smelly.",
            ACIDCOVERED = "It's covered in acid.",
        },
        MUSHTREE_MEDIUM =
        {
            GENERIC = "These used to grow in my bathroom.",
            BLOOM = "I'm mildly offended by this.",
            ACIDCOVERED = "It's covered in acid.",
        },
        MUSHTREE_SMALL =
        {
            GENERIC = "A magic mushroom?",
            BLOOM = "It's trying to reproduce.",
            ACIDCOVERED = "It's covered in acid.",
        },
        MUSHTREE_TALL_WEBBED =
        {
            GENERIC = "The spiders thought this one was important.",
            ACIDCOVERED = "It's covered in acid.",
        },
        SPORE_TALL =
        {
            GENERIC = "It's just drifting around.",
            HELD = "I'll keep a little light in my pocket.",
        },
        SPORE_MEDIUM =
        {
            GENERIC = "Hasn't a care in the world.",
            HELD = "I'll keep a little light in my pocket.",
        },
        SPORE_SMALL =
        {
            GENERIC = "That's a sight for spore eyes.",
            HELD = "I'll keep a little light in my pocket.",
        },
        RABBITHOUSE =
        {
            GENERIC = "That's not a real carrot.",
            BURNT = "That's not a real roasted carrot.",
        },
        SLURTLE = "Ew. Just ew.",
        SLURTLE_SHELLPIECES = "A puzzle with no solution.",
        SLURTLEHAT = "That would mess up my hair.",
        SLURTLEHOLE = "A den of \"ew\".",
        SLURTLESLIME = "If it wasn't useful, I wouldn't touch it.",
        SNURTLE = "He's less gross, but still gross.",
        SPIDER_HIDER = "Gah! More spiders!",
        SPIDER_SPITTER = "I hate spiders!",
        SPIDERHOLE = "It's encrusted with old webbing.",
        SPIDERHOLE_ROCK = "It's encrusted with old webbing.",
        STALAGMITE = "Looks like a rock to me.",
        STALAGMITE_TALL = "Rocks, rocks, rocks, rocks...",

        TURF_CARPETFLOOR = "It's surprisingly scratchy.",
        TURF_CHECKERFLOOR = "These are pretty snazzy.",
        TURF_DIRT = "A chunk of ground.",
        TURF_FOREST = "A chunk of ground.",
        TURF_GRASS = "A chunk of ground.",
        TURF_MARSH = "A chunk of ground.",
        TURF_METEOR = "A chunk of moon ground.",
        TURF_PEBBLEBEACH = "A chunk of beach.",
        TURF_ROAD = "Hastily cobbled stones.",
        TURF_ROCKY = "A chunk of ground.",
        TURF_SAVANNA = "A chunk of ground.",
        TURF_WOODFLOOR = "These are floorboards.",

		TURF_CAVE="Yet another ground type.",
		TURF_FUNGUS="Yet another ground type.",
		TURF_FUNGUS_MOON = "Yet another ground type.",
		TURF_ARCHIVE = "Yet another ground type.",
        TURF_VAULT = "Yet another ground type.",
        TURF_VENT = "Yet another ground type.",
		TURF_SINKHOLE="Yet another ground type.",
		TURF_UNDERROCK="Yet another ground type.",
		TURF_MUD="Yet another ground type.",

		TURF_DECIDUOUS = "Yet another ground type.",
		TURF_SANDY = "Yet another ground type.",
		TURF_BADLANDS = "Yet another ground type.",
		TURF_DESERTDIRT = "A chunk of ground.",
		TURF_FUNGUS_GREEN = "A chunk of ground.",
		TURF_FUNGUS_RED = "A chunk of ground.",
		TURF_DRAGONFLY = "Do you want proof that it's fireproof?",

        TURF_SHELLBEACH = "A chunk of beach.",

		TURF_RUINSBRICK = "Yet another ground type.",
		TURF_RUINSBRICK_GLOW = "Yet another ground type.",
		TURF_RUINSTILES = "Yet another ground type.",
		TURF_RUINSTILES_GLOW = "Yet another ground type.",
		TURF_RUINSTRIM = "Yet another ground type.",
		TURF_RUINSTRIM_GLOW = "Yet another ground type.",

        TURF_MONKEY_GROUND = "A chunk of sand.",

        TURF_CARPETFLOOR2 = "It's surprisingly soft.",
        TURF_MOSAIC_GREY = "Yet another ground type.",
        TURF_MOSAIC_RED = "Yet another ground type.",
        TURF_MOSAIC_BLUE = "Yet another ground type.",

        TURF_BEARD_RUG = "I made it from my beard!",

		POWCAKE = "Science help us.",
        CAVE_ENTRANCE = "I wonder if that rock could be moved.",
        CAVE_ENTRANCE_RUINS = "It's probably hiding something.",

       	CAVE_ENTRANCE_OPEN =
        {
            GENERIC = "The earth itself rejects me!",
            OPEN = "I bet there's all sorts of things to discover down there.",
            FULL = "I'll have to wait until someone leaves to enter.",
        },
        CAVE_EXIT =
        {
            GENERIC = "I'll just stay down here, I suppose.",
            OPEN = "I've had enough discovery for now.",
            FULL = "The surface is too crowded!",
        },

		MAXWELLPHONOGRAPH = "So that's where the music was coming from.",--single player
		BOOMERANG = "Aerodynamical!",
		PIGGUARD = "He doesn't look as friendly as the others.",
		ABIGAIL =
		{
            LEVEL1 =
            {
                "Awww, she has a cute little bow.",
                "Awww, she has a cute little bow.",
            },
            LEVEL2 =
            {
                "Awww, she has a cute little bow.",
                "Awww, she has a cute little bow.",
            },
            LEVEL3 =
            {
                "Awww, she has a cute little bow.",
                "Awww, she has a cute little bow.",
            },
        },

		ADVENTURE_PORTAL = "I'm not sure I want to fall for that a second time.",
		AMULET = "I feel so safe when I get to wear it.",
		ANIMAL_TRACK = "Tracks left by food. I mean... an animal.",
		ARMORGRASS = "Hopefully there aren't any bugs in it.",
		ARMORMARBLE = "That looks really heavy.",
		ARMORWOOD = "That is a perfectly reasonable piece of clothing.",
		ARMOR_SANITY = "Wearing that makes me feel safe and insecure.",
		ASH =
		{
			GENERIC = "All that's left after the fire has done its job.",
			REMAINS_GLOMMERFLOWER = "The flower was consumed by fire in the teleportation!",
			REMAINS_EYE_BONE = "The eyebone was consumed by fire in the teleportation!",
			REMAINS_THINGIE = "There's a perfectly scientific explanation for that.",
		},
		AXE = "A trusty axe.",
		BABYBEEFALO =
		{
			GENERIC = "Awwww. So cute!",
		    SLEEPING = "Sweet dreams, smelly.",
        },
        BUNDLE = "Our supplies are in there!",
        BUNDLEWRAP = "Wrapping things up should make them easier to carry.",
		BACKPACK = "You could fit a whole lot of science in there.",
		BACONEGGS = "The perfect breakfast for a man of science.",
		BANDAGE = "Seems sterile enough.",
		BASALT = "That's too strong to break through!", --removed
		BEARDHAIR = "It's only gross when they're not your own.",
		BEARGER = "What a bear of a badger.",
		BEARGERVEST = "Welcome to the hibernation station!",
		ICEPACK = "The fur keeps the temperature inside stable.",
		BEARGER_FUR = "A mat of thick fur.",
		BEDROLL_STRAW = "Looks comfy, but it smells like mildew.",
		BEEQUEEN = "Keep that stinger away from me!",
		BEEQUEENHIVE =
		{
			GENERIC = "It's too sticky to walk on.",
			GROWING = "Was that there before?",
		},
        BEEQUEENHIVEGROWN = "How in science did it get so big?!",
        BEEGUARD = "It's guarding the queen.",
        HIVEHAT = "The world seems a little less crazy when I wear it.",
        MINISIGN =
        {
            GENERIC = "I could draw better than that!",
            UNDRAWN = "We should draw something on there.",
        },
        MINISIGN_ITEM = "It's not much use like this. We should place it.",
		BEE =
		{
			GENERIC = "To bee or not to bee.",
			HELD = "Careful!",
		},
		BEEBOX =
		{
			READY = "It's full of honey.",
			FULLHONEY = "It's full of honey.",
			GENERIC = "Bees!",
			NOHONEY = "It's empty.",
			SOMEHONEY = "Need to wait a bit.",
			BURNT = "How did it get burned?!!",
		},
		MUSHROOM_FARM =
		{
			STUFFED = "That's a lot of mushrooms!",
			LOTS = "The mushrooms have really taken to the log.",
			SOME = "It should keep growing now.",
			EMPTY = "It could use a spore. Or a mushroom transplant.",
			ROTTEN = "The log is dead. We should replace it with a live one.",
			BURNT = "The power of science compelled it.",
			SNOWCOVERED = "I don't think it can grow in this cold.",
		},
		BEEFALO =
		{
			FOLLOWER = "He's coming along peacefully.",
			GENERIC = "It's a beefalo!",
			NAKED = "Aww, he's so sad.",
			SLEEPING = "These guys are really heavy sleepers.",
            --Domesticated states:
            DOMESTICATED = "This one is slightly less smelly than the others.",
            ORNERY = "It looks deeply angry.",
            RIDER = "This fellow appears quite ridable.",
            PUDGY = "Hmmm, there may be too much food inside it.",
            MYPARTNER = "We're beef friends forever.",
            DEAD = "It was a tough one.",
            DEAD_MYPARTNER = "I hope we meat again.",
		},

		BEEFALOHAT = "That's a case of hat-hair waiting to happen.",
		BEEFALOWOOL = "It smells like beefalo tears.",
		BEEHAT = "Protects your skin, but squashes your meticulous coiffure.",
        BEESWAX = "Beeswax is a scientifically proven preservative!",
		BEEHIVE = "It's buzzing with activity.",
		BEEMINE = "It buzzes when shaken.",
		BEEMINE_MAXWELL = "Bottled mosquito rage!",--removed
		BERRIES = "Red berries taste the best.",
		BERRIES_COOKED = "I don't think heat improved them.",
        BERRIES_JUICY = "Extra tasty, though they won't last long.",
        BERRIES_JUICY_COOKED = "Better eat them before they spoil!",
		BERRYBUSH =
		{
			BARREN = "I think it needs to be fertilized.",
			WITHERED = "Nothing will grow in this heat.",
			GENERIC = "I think those are the edible kind.",
			PICKED = "Maybe they'll grow back?",
			DISEASED = "It looks pretty sick.",--removed
			DISEASING = "Err, something's not right.",--removed
			BURNING = "It's very much on fire.",
		},
		BERRYBUSH_JUICY =
		{
			BARREN = "It won't make any berries in this state.",
			WITHERED = "The heat even dehydrated the juicy berries!",
			GENERIC = "I should leave them there until it's time to eat.",
			PICKED = "The bush is working hard on the next batch.",
			DISEASED = "It looks pretty sick.",--removed
			DISEASING = "Err, something's not right.",--removed
			BURNING = "It's very much on fire.",
		},
		BIGFOOT = "That is one biiig foot.",--removed
		BIRDCAGE =
		{
			GENERIC = "Now it just needs a bird.",
			OCCUPIED = "Who's a good bird?",
			SLEEPING = "Awwww, he's asleep.",
			HUNGRY = "He's looking a bit peckish.",
			STARVING = "Has no one fed you in awhile?",
			DEAD = "Maybe he's just resting?",
			SKELETON = "That bird is definitely deceased.",
		},
		BIRDTRAP = "Gives me a net advantage!",
		CAVE_BANANA_BURNT = "Not my fault!",
		BIRD_EGG = "A small, normal egg.",
		BIRD_EGG_COOKED = "Sunny side yum!",
		BISHOP = "Back off, preacherman!",
		BLOWDART_FIRE = "This seems fundamentally unsafe.",
		BLOWDART_SLEEP = "Just don't breathe in.",
		BLOWDART_PIPE = "Good practice for my birthday cake!",
		BLOWDART_YELLOW = "It has shocking accuracy.",
		BLUEAMULET = "Cool as ice!",
		BLUEGEM = "It sparkles with cold energy.",
		BLUEPRINT =
		{
            COMMON = "It's scientific!",
            RARE = "It's REALLY scientific!",
        },
        SKETCH = "A picture of a sculpture. We'll need somewhere to make it.",
		COOKINGRECIPECARD =
		{
			GENERIC = "Science help me, I can't decipher this handwriting.",
		},
		BLUE_CAP = "It's weird and gooey.",
		BLUE_CAP_COOKED = "It's different now...",
		BLUE_MUSHROOM =
		{
			GENERIC = "It's a mushroom.",
			INGROUND = "It's sleeping.",
			PICKED = "I wonder if it will come back?",
		},
		BOARDS = "Boards.",
		BONESHARD = "Bits of bone.",
		BONESTEW = "A stew to put some meat on your bones.",
		BUGNET = "For catching bugs.",
		BUSHHAT = "It's kind of scratchy.",
		BUTTER = "I can't believe it's butter!",
		BUTTERFLY =
		{
			GENERIC = "Butterfly, flutter by.",
			HELD = "Now I have you!",
		},
		BUTTERFLYMUFFIN = "We threw the recipe away and just kind of winged it.",
		BUTTERFLYWINGS = "Without these, it's just a butter.",
		BUZZARD = "What a bizarre buzzard!",

		SHADOWDIGGER = "Oh good. Now there's more of him.",
        SHADOWDANCER = "Some things you can never unsee...",

		CACTUS =
		{
			GENERIC = "Sharp but delicious.",
			PICKED = "Deflated, but still spiny.",
		},
		CACTUS_MEAT_COOKED = "Grilled fruit of the desert.",
		CACTUS_MEAT = "There are still some spines between me and a tasty meal.",
		CACTUS_FLOWER = "A pretty flower from a prickly plant.",

		COLDFIRE =
		{
			EMBERS = "That fire needs more fuel or it's going to go out.",
			GENERIC = "Sure beats darkness.",
			HIGH = "That fire is getting out of hand!",
			LOW = "The fire's getting a bit low.",
			NORMAL = "Nice and comfy.",
			OUT = "Well, that's over.",
		},
		CAMPFIRE =
		{
			EMBERS = "That fire needs more fuel or it's going to go out.",
			GENERIC = "Sure beats darkness.",
			HIGH = "That fire is getting out of hand!",
			LOW = "The fire's getting a bit low.",
			NORMAL = "Nice and comfy.",
			OUT = "Well, that's over.",
		},
		CANE = "Technically walking is just controlled falling.",
		CATCOON = "A playful little thing.",
		CATCOONDEN =
		{
			GENERIC = "It's a den in a stump.",
			EMPTY = "Its owner ran out of lives.",
		},
		CATCOONHAT = "Ears hat!",
		COONTAIL = "I think it's still swishing.",
		CARROT = "Yuck. This vegetable came out of the dirt.",
		CARROT_COOKED = "Mushy.",
		CARROT_PLANTED = "The earth is making plantbabies.",
		CARROT_SEEDS = "It's a seed.",
		CARTOGRAPHYDESK =
		{
			GENERIC = "Now I can show everyone what I found!",
			BURNING = "So much for that.",
			BURNT = "Nothing but ash now.",
		},
		WATERMELON_SEEDS = "It's a seed.",
		CAVE_FERN = "It's a fern.",
		CHARCOAL = "It's small, dark, and smells like burnt wood.",
        CHESSPIECE_PAWN = "I can relate.",
        CHESSPIECE_ROOK =
        {
            GENERIC = "It's even heavier than it looks.",
            STRUGGLE = "The chess pieces are moving themselves!",
        },
        CHESSPIECE_KNIGHT =
        {
            GENERIC = "It's a horse, of course.",
            STRUGGLE = "The chess pieces are moving themselves!",
        },
        CHESSPIECE_BISHOP =
        {
            GENERIC = "It's a stone bishop.",
            STRUGGLE = "The chess pieces are moving themselves!",
        },
        CHESSPIECE_MUSE = "Hmm... Looks familiar.",
        CHESSPIECE_FORMAL = "Doesn't seem very \"kingly\" to me.",
        CHESSPIECE_HORNUCOPIA = "Makes my stomach rumble just looking at it.",
        CHESSPIECE_PIPE = "That was never really my thing.",
        CHESSPIECE_DEERCLOPS = "It feels like its eye follows you.",
        CHESSPIECE_BEARGER = "It was a lot bigger up close.",
        CHESSPIECE_MOOSEGOOSE =
        {
            "Eurgh. It's so lifelike.",
        },
        CHESSPIECE_DRAGONFLY = "Ah, that brings back memories. Bad ones.",
		CHESSPIECE_MINOTAUR = "Now you're the one scared stiff!",
        CHESSPIECE_BUTTERFLY = "It looks nice, doesn't it?",
        CHESSPIECE_ANCHOR = "It's as heavy as it looks.",
        CHESSPIECE_MOON = "I've been feeling pretty inspired lately.",
        CHESSPIECE_CARRAT = "We have a winner!",
        CHESSPIECE_MALBATROSS = "It's not so bad when it isn't trying to kill you.",
        CHESSPIECE_CRABKING = "Still not as crabby as Maxwell.",
        CHESSPIECE_TOADSTOOL = "Not really a great stool though, is it?",
        CHESSPIECE_STALKER = "Exactly as stationary as a skeleton should be.",
        CHESSPIECE_KLAUS = "Can I invoke the \"no holiday decorations\" Klaus?",
        CHESSPIECE_BEEQUEEN = "Very statuesque.",
        CHESSPIECE_ANTLION = "A stagn-antlion.",
        CHESSPIECE_BEEFALO = "This sculpture is pretty beefy.",
		CHESSPIECE_KITCOON = "These ones are much easier to find.",
		CHESSPIECE_CATCOON = "It would probably make a great scratching post.",
        CHESSPIECE_MANRABBIT = "I want to hug it, but the stone chafes.",
        CHESSPIECE_GUARDIANPHASE3 = "I much prefer it this way.",
        CHESSPIECE_EYEOFTERROR = "It's giving me a stony stare.",
        CHESSPIECE_TWINSOFTERROR = "That was a terrible night of very uncomfortable eye contact.",
        CHESSPIECE_DAYWALKER = "Now he's off who-knows-were.",
        CHESSPIECE_DAYWALKER2 = "This belongs in a junkpile!",
        CHESSPIECE_DEERCLOPS_MUTATED = "This sculpture is a bit of an eyesore.",
        CHESSPIECE_WARG_MUTATED = "It's just missing that horrible breath.",
        CHESSPIECE_BEARGER_MUTATED = "Somehow it seems crankier than the real one.",
        CHESSPIECE_SHARKBOI = "There's just some-fin about it.",
        CHESSPIECE_WORMBOSS = "It still shakes me up.",
        CHESSPIECE_YOTS = "I usually try to stay away from gold diggers.",
        CHESSPIECE_WAGBOSS_ROBOT = "Great design, questionable execution.",
        CHESSPIECE_WAGBOSS_LUNAR = "I'm over the moon.",
        CHESSPIECE_YOTH = "That was a rough knight.",
        CHESSPIECE_VAULT_PILLAR_GUARD = "This one is short on height.",
        CHESSPIECE_BATBOSS_SHADOW = "That was a draining experience.",
        CHESSPIECE_ROCKYBOSS_SHADOW = "That lobster went bad.",
        CHESSPIECE_WORMBOSS_SHADOW = "I'll never worm up to it.",
        CHESSPIECE_CHARLIE_BOSS = "She was definitely up to nothing good.",
        CHESSPIECE_SHROUDEN = "I never want to see that again.",
        CHESSPIECE_WINTERSFEASTBUG = "I still hear that ringing in my ears.",

        CHESSJUNK1 = "A pile of broken chess pieces.",
        CHESSJUNK2 = "Another pile of broken chess pieces.",
        CHESSJUNK3 = "Even more broken chess pieces.",
		CHESTER = "Otto von Chesterfield, Esq.",
		CHESTER_EYEBONE =
		{
			GENERIC = "It's looking at me.",
			WAITING = "It went to sleep.",
		},
		COOKEDMANDRAKE = "Poor little guy.",
		COOKEDMEAT = "Charbroiled to perfection.",
		COOKEDMONSTERMEAT = "That's only somewhat more appetizing than when it was raw.",
		COOKEDSMALLMEAT = "Now there's no reason to worry about getting worms!",
		COOKPOT =
		{
			COOKING_LONG = "This is going to take a while.",
			COOKING_SHORT = "It's almost done!",
			DONE = "Mmmmm! It's ready to eat!",
			EMPTY = "It makes me hungry just to look at it.",
			BURNT = "The pot got cooked.",
		},
		CORN = "High in fructose!",
		CORN_COOKED = "Cooked and high in fructose!",
		CORN_SEEDS = "It's a seed.",
        CANARY =
		{
			GENERIC = "Some sort of yellow creature made of science.",
			HELD = "I'm not squishing you, am I?",
		},
        CANARY_POISONED = "It's probably fine.",

		CRITTERLAB = "Is there something in there?",
        CRITTER_GLOMLING = "What an aerodynamical creature!",
        CRITTER_DRAGONLING = "It's wyrmed its way into my heart.",
		CRITTER_LAMB = "Much less mucusy than its momma.",
        CRITTER_PUPPY = "Pretty cute for a lil monster!",
        CRITTER_KITTEN = "You'd make a good lab assistant.",
        CRITTER_PERDLING = "My feathered friend.",
		CRITTER_LUNARMOTHLING = "I keep her around because she's good at mothematics.",
        CRITTER_BULBIN = "You'd never do anything rotten, would you?",
        CRITTER_EETS = "Behold, a man.",

		CROW =
		{
			GENERIC = "Creepy!",
			HELD = "He's not very happy in there.",
		},
		CUTGRASS = "Cut grass, ready for arts and crafts.",
		CUTREEDS = "Cut reeds, ready for crafting and hobbying.",
		CUTSTONE = "Seductively smooth.",
		DEADLYFEAST = "A most potent dish.", --unimplemented
		DEER =
		{
			GENERIC = "Is it staring at me? ...No, I guess not.",
			ANTLER = "What an impressive antler!",
		},
        DEER_ANTLER = "Was that supposed to come off?",
        DEER_GEMMED = "It's being controlled by that beast!",
		DEERCLOPS = "It's enormous!!",
		DEERCLOPS_EYEBALL = "This is really gross.",
		EYEBRELLAHAT =	"It watches over the wearer.",
		DEPLETED_GRASS =
		{
			GENERIC = "It's probably a tuft of grass.",
		},
        GOGGLESHAT = "What a stylish pair of goggles.",
        DESERTHAT = "Quality eye protection.",
        ANTLIONHAT = "It's a groundbreaking scientific achievement.",
		DEVTOOL = "It smells of bacon!",
		DEVTOOL_NODEV = "I'm not strong enough to wield it.",
		DIRTPILE = "It's a pile of dirt... or IS it?",
		DIVININGROD =
		{
			COLD = "The signal is very faint.", --singleplayer
			GENERIC = "It's some kind of homing device.", --singleplayer
			HOT = "This thing's going crazy!", --singleplayer
			WARM = "I'm headed in the right direction.", --singleplayer
			WARMER = "Must be getting pretty close.", --singleplayer
		},
		DIVININGRODBASE =
		{
			GENERIC = "I wonder what it does.", --singleplayer
			READY = "It looks like it needs a large key.", --singleplayer
			UNLOCKED = "Now the machine can work!", --singleplayer
		},
		DIVININGRODSTART = "That rod looks useful!", --singleplayer
		DRAGONFLY = "That's one fly dragon!",
		ARMORDRAGONFLY = "Hot mail!",
		DRAGON_SCALES = "They're still warm.",
		DRAGONFLYCHEST =
		{
			GENERIC = "Next best thing to a lockbox!",
            UPGRADED_STACKSIZE = "The amount of storage is off the scale!",
		},
		DRAGONFLYFURNACE =
		{
			HAMMERED = "I don't think it's supposed to look like that.",
			GENERIC = "Produces a lot of heat, but not much light.", --no gems
			NORMAL = "Is it winking at me?", --one gem
			HIGH = "It's scalding!", --two gems
		},

        HUTCH = "Hutch Danglefish, P.I.",
        HUTCH_FISHBOWL =
        {
            GENERIC = "I always wanted one of these.",
            WAITING = "Maybe he needs some science?",
        },
		LAVASPIT =
		{
			HOT = "Hot spit!",
			COOL = "I like to call it \"Basaliva\".",
		},
		LAVA_POND = "Magmificent!",
		LAVAE = "Too hot to handle.",
		LAVAE_COCOON = "Cooled off and chilled out.",
		LAVAE_PET =
		{
			STARVING = "Poor thing must be starving.",
			HUNGRY = "I hear a tiny stomach grumbling.",
			CONTENT = "It seems happy.",
			GENERIC = "Aww. Who's a good monster?",
		},
		LAVAE_EGG =
		{
			GENERIC = "There's a faint warmth coming from inside.",
		},
		LAVAE_EGG_CRACKED =
		{
			COLD = "I don't think that egg is warm enough.",
			COMFY = "I never thought I would see a happy egg.",
		},
		LAVAE_TOOTH = "It's an egg tooth!",

		DRAGONFRUIT = "What a weird fruit.",
		DRAGONFRUIT_COOKED = "The fruit's still weird.",
		DRAGONFRUIT_SEEDS = "It's a seed.",
		DRAGONPIE = "The dragonfruit is very filling.",
		DRUMSTICK = "Ready for gobbling.",
		DRUMSTICK_COOKED = "Even better for gobbling!",
		DUG_BERRYBUSH = "Now it can be taken anywhere.",
		DUG_BERRYBUSH_JUICY = "This could be replanted closer to home.",
		DUG_GRASS = "It can be planted anywhere now.",
		DUG_MARSH_BUSH = "This needs to be planted.",
		DUG_SAPLING = "This needs to be planted.",
		DURIAN = "Oh, it smells!",
		DURIAN_COOKED = "Now it smells even worse!",
		DURIAN_SEEDS = "It's a seed.",
		EARMUFFSHAT = "Makes you warm and fuzzy inside. Outside, too.",
		EGGPLANT = "It doesn't look like an egg.",
		EGGPLANT_COOKED = "It's even less eggy.",
		EGGPLANT_SEEDS = "It's a seed.",

		ENDTABLE =
		{
			BURNT = "A burnt vase on a burnt table.",
			GENERIC = "A flower in a vase on a table.",
			EMPTY = "I should put something in there.",
			WILTED = "Not looking too fresh.",
			FRESHLIGHT = "It's nice to have a little light.",
			OLDLIGHT = "Did we remember to pick up new bulbs?", -- will be wilted soon, light radius will be very small at this point
		},
		DECIDUOUSTREE =
		{
			BURNING = "What a waste of wood.",
			BURNT = "I feel like I could have prevented that.",
			CHOPPED = "Take that, nature!",
			POISON = "It looks unhappy about me stealing those birchnuts!",
			GENERIC = "It's all leafy. Most of the time.",
		},
		ACORN = "There's definitely something inside there.",
        ACORN_SAPLING = "It'll be a tree soon!",
		ACORN_COOKED = "Roasted to perfection.",
		BIRCHNUTDRAKE = "A mad little nut.",
		EVERGREEN =
		{
			BURNING = "What a waste of wood.",
			BURNT = "I feel like I could have prevented that.",
			CHOPPED = "Take that, nature!",
			GENERIC = "It's all piney.",
		},
		EVERGREEN_SPARSE =
		{
			BURNING = "What a waste of wood.",
			BURNT = "I feel like I could have prevented that.",
			CHOPPED = "Take that, nature!",
			GENERIC = "This sad tree has no cones.",
		},
		TWIGGYTREE =
		{
			BURNING = "What a waste of wood.",
			BURNT = "I feel like I could have prevented that.",
			CHOPPED = "Take that, nature!",
			GENERIC = "It's all stick-y.",
			DISEASED = "It looks sick. More so than usual.", --unimplemented
		},
		TWIGGY_NUT_SAPLING = "It doesn't need any help to grow.",
        TWIGGY_OLD = "That tree looks pretty wimpy.",
		TWIGGY_NUT = "There's a stick-y tree inside it that wants to get out.",
		EYEPLANT = "I think I'm being watched.",
		INSPECTSELF = "Am I still in one piece?",
		FARMPLOT =
		{
			GENERIC = "I should try planting some crops.",
			GROWING = "Go plants go!",
			NEEDSFERTILIZER = "I think it needs to be fertilized.",
			BURNT = "I don't think anything will grow in a pile of ash.",
		},
		FEATHERHAT = "BECOME THE BIRD!",
		FEATHER_CROW = "A feather from a black bird.",
		FEATHER_ROBIN = "A redbird feather.",
		FEATHER_ROBIN_WINTER = "A snowbird feather.",
		FEATHER_CANARY = "A canary feather.",
		FEATHERPENCIL = "The feather increases the scientific properties of the writing.",
        COOKBOOK = "I've always been hungry for knowledge.",
		FEM_PUPPET = "She's trapped!", --single player
		FIREFLIES =
		{
			GENERIC = "If only I could catch them!",
			HELD = "They make my pocket glow!",
		},
		FIREHOUND = "That one is glowy.",
		FIREPIT =
		{
			EMBERS = "I should put something on the fire before it goes out.",
			GENERIC = "Sure beats darkness.",
			HIGH = "Good thing it's contained!",
			LOW = "The fire's getting a bit low.",
			NORMAL = "Nice and comfy.",
			OUT = "At least I can start it up again.",
		},
		COLDFIREPIT =
		{
			EMBERS = "I should put something on the fire before it goes out.",
			GENERIC = "Sure beats darkness.",
			HIGH = "Good thing it's contained!",
			LOW = "The fire's getting a bit low.",
			NORMAL = "Nice and comfy.",
			OUT = "At least I can start it up again.",
		},
		FIRESTAFF = "I don't want to set the world on fire.",
		FIRESUPPRESSOR =
		{
			ON = "Fling on!",
			OFF = "All quiet on the flinging front.",
			LOWFUEL = "The fuel tank is getting a bit low.",
		},

		FISH = "Now I shall eat for a day.",
		FISHINGROD = "Hook, line and stick!",
		FISHSTICKS = "Sticks to your ribs.",
		FISHTACOS = "Crunchy and delicious!",
		FISH_COOKED = "Grilled to perfection.",
		FLINT = "It's a very sharp rock.",
		FLOWER =
		{
            GENERIC = "It's pretty, but it smells like a common laborer.",
            ROSE = "To match my rosy cheeks.",
        },
        FLOWER_WITHERED = "I don't think it got enough sun.",
		FLOWERHAT = "It smells like prettiness.",
		FLOWER_EVIL = "Augh! It's so evil!",
		FOLIAGE = "Some leafy greens.",
		FOOTBALLHAT = "I don't like sports.",
        FOSSIL_PIECE = "Science bones! We should put them back together.",
        FOSSIL_STALKER =
        {
			GENERIC = "Still missing some pieces.",
			FUNNY = "My scientific instincts say this isn't quite right.",
			COMPLETE = "It's alive! Oh wait, no, it's not.",
        },
        STALKER = "The skeleton fused with the shadows!",
        STALKER_ATRIUM = "Why'd it have to be so big?",
        STALKER_MINION = "Anklebiters!",
        THURIBLE = "It smells like chemicals.",
        ATRIUM_OVERGROWTH = "I don't recognize any of these symbols.",
		FROG =
		{
			DEAD = "He's croaked.",
			GENERIC = "He's so cute!",
			SLEEPING = "Aww, look at him sleep!",
		},
		FROGGLEBUNWICH = "A very leggy sandwich.",
		FROGLEGS = "I've heard it's a delicacy.",
		FROGLEGS_COOKED = "Tastes like chicken.",
		FRUITMEDLEY = "Fruity.",
		FURTUFT = "Black and white fur.",
		GEARS = "A pile of mechanical parts.",
		GHOST = "This offends me as a scientist.",
		GOLDENAXE = "That's one fancy axe.",
		GOLDENPICKAXE = "Hey, isn't gold really soft?",
		GOLDENPITCHFORK = "Why did I even make a pitchfork this fancy?",
		GOLDENSHOVEL = "I can't wait to dig holes.",
		GOLDNUGGET = "I can't eat it, but it sure is shiny.",
		GRASS =
		{
			BARREN = "It needs poop.",
			WITHERED = "It's not going to grow back while it's so hot.",
			BURNING = "That's burning fast!",
			GENERIC = "It's a tuft of grass.",
			PICKED = "It was cut down in the prime of its life.",
			DISEASED = "It looks pretty sick.", --unimplemented
			DISEASING = "Err, something's not right.", --unimplemented
		},
		GRASSGEKKO =
		{
			GENERIC = "It's an extra leafy lizard.",
			DISEASED = "It looks really sick.", --unimplemented
		},
		GREEN_CAP = "It seems pretty normal.",
		GREEN_CAP_COOKED = "It's different now...",
		GREEN_MUSHROOM =
		{
			GENERIC = "It's a mushroom.",
			INGROUND = "It's sleeping.",
			PICKED = "I wonder if it will come back?",
		},
		GUNPOWDER = "It looks like pepper.",
		HAMBAT = "This seems unsanitary.",
		HAMMER = "Stop! It's time! To hammer things!",
		HEALINGSALVE = "The stinging means that it's working.",
		HEATROCK =
		{
			FROZEN = "It's colder than ice.",
			COLD = "That's a cold stone.",
			GENERIC = "I could manipulate its temperature.",
			WARM = "It's quite warm and cuddly... for a rock!",
			HOT = "Nice and toasty hot!",
		},
		HOME = "Someone must live here.",
		HOMESIGN =
		{
			GENERIC = "It says \"You are here\".",
            UNWRITTEN = "The sign is currently blank.",
			BURNT = "\"Don't play with matches.\"",
		},
		ARROWSIGN_POST =
		{
			GENERIC = "It says \"Thataway\".",
            UNWRITTEN = "The sign is currently blank.",
			BURNT = "\"Don't play with matches.\"",
		},
		ARROWSIGN_PANEL =
		{
			GENERIC = "It says \"Thataway\".",
            UNWRITTEN = "The sign is currently blank.",
			BURNT = "\"Don't play with matches.\"",
		},
		HONEY = "Looks delicious!",
		HONEYCOMB = "Bees used to live in this.",
		HONEYHAM = "Sweet and savory.",
		HONEYNUGGETS = "Tastes like chicken, but I don't think it is.",
		HORN = "It sounds like a beefalo field in there.",
		HOUND = "You ain't nothing, hound dog!",
		HOUNDCORPSE =
		{
			GENERIC = "The smell is not the most pleasant.",
			BURNING = "I think we're safe now.",
			REVIVING = "Science save us!",
		},
		HOUNDBONE = "Creepy.",
		HOUNDMOUND = "I've got no bones to pick with the owner. Really.",
		ICEBOX = "I have harnessed the power of cold!",
		ICEHAT = "Stay cool, boy.",
		ICEHOUND = "Are there hounds for every season?",
		INSANITYROCK =
		{
			ACTIVE = "TAKE THAT, SANE SELF!",
			INACTIVE = "It's more of a pyramid than an obelisk.",
		},
		JAMMYPRESERVES = "Probably should have made a jar.",

		KABOBS = "Lunch on a stick.",
		KILLERBEE =
		{
			GENERIC = "Oh no! It's a killer bee!",
			HELD = "This seems dangerous.",
		},
		KNIGHT = "Check it out!",
		KOALEFANT_SUMMER = "Adorably delicious.",
		KOALEFANT_WINTER = "It looks warm and full of meat.",
		KOALEFANT_CARCASS = "Adorably dead.",
		KRAMPUS = "He's going after my stuff!",
		KRAMPUS_SACK = "Ew. It has Krampus slime all over it.",
		LEIF = "He's huge!",
		LEIF_SPARSE = "He's huge!",
		LIGHTER  = "It's her lucky lighter.",
		LIGHTNING_ROD =
		{
			CHARGED = "The power is mine!",
			GENERIC = "To harness the heavens!",
		},
		LIGHTNINGGOAT =
		{
			GENERIC = "\"Baaaah\" yourself!",
			CHARGED = "I don't think it liked being struck by lightning.",
		},
		LIGHTNINGGOATHORN = "It's like a miniature lightning rod.",
		GOATMILK = "It's buzzing with tastiness!",
		LITTLE_WALRUS = "He won't be cute and cuddly forever.",
		LIVINGLOG = "It looks worried.",
		LOG =
		{
			BURNING = "That's some hot wood!",
			GENERIC = "It's big, it's heavy, and it's wood.",
		},
		LUCY = "That's a prettier axe than I'm used to.",
		LUREPLANT = "It's so alluring.",
		LUREPLANTBULB = "Now I can start my very own meat farm.",
		MALE_PUPPET = "He's trapped!", --single player

		MANDRAKE_ACTIVE = "Cut it out!",
		MANDRAKE_PLANTED = "I've heard strange things about those plants.",
		MANDRAKE = "Mandrake roots have strange properties.",

        MANDRAKESOUP = "Well, he won't be waking up again.",
        MANDRAKE_COOKED = "It doesn't seem so strange anymore.",
        MAPSCROLL = "A blank map. Doesn't seem very useful.",
        MARBLE = "Fancy!",
        MARBLEBEAN = "I traded the old family cow for it.",
        MARBLEBEAN_SAPLING = "It looks carved.",
        MARBLESHRUB = "Makes sense to me.",
        MARBLEPILLAR = "I think I could use that.",
        MARBLETREE = "I don't think an axe will cut it.",
        MARSH_BUSH =
        {
			BURNT = "One less thorn patch to worry about.",
            BURNING = "That's burning fast!",
            GENERIC = "It looks thorny.",
            PICKED = "Ouch.",
        },
        BURNT_MARSH_BUSH = "It's all burnt up.",
        MARSH_PLANT = "It's a plant.",
        MARSH_TREE =
        {
            BURNING = "Spikes and fire!",
            BURNT = "Now it's burnt and spiky.",
            CHOPPED = "Not so spiky now!",
            GENERIC = "Those spikes look sharp!",
        },
        MAXWELL = "I hate that guy.",--single player
        MAXWELLHEAD = "I can see into his pores.",--removed
        MAXWELLLIGHT = "I wonder how they work.",--single player
        MAXWELLLOCK = "Looks almost like a key hole.",--single player
        MAXWELLTHRONE = "That doesn't look very comfortable.",--single player
        MEAT = "It's a bit gamey, but it'll do.",
        MEATBALLS = "It's just a big wad of meat.",
        MEATRACK =
        {
            DONE = "Jerky time!",
            DRYING = "Meat takes a while to dry.",
            DRYINGINRAIN = "Meat takes even longer to dry in rain.",
            GENERIC = "I should dry some meats.",
            BURNT = "The rack got dried.",
            DONE_NOTMEAT = "In laboratory terms, we would call that \"dry\".",
            DRYING_NOTMEAT = "Drying things is not an exact science.",
            DRYINGINRAIN_NOTMEAT = "Rain, rain, go away. Be wet again another day.",
        },
        MEAT_DRIED = "Just jerky enough.",
        MERM = "Smells fishy!",
        MERMHEAD =
        {
            GENERIC = "The stinkiest thing I'll smell all day.",
            BURNT = "Burnt merm flesh somehow smells even worse.",
        },
        MERMHOUSE =
        {
            GENERIC = "Who would live here?",
            BURNT = "Nothing to live in, now.",
        },
        MINERHAT = "A hands-free way to brighten your day.",
        MONKEY = "Curious little guy.",
        MONKEYBARREL = "Did that just move?",
        MONSTERLASAGNA = "It's an affront to science.",
        FLOWERSALAD = "A bowl of foliage.",
        ICECREAM = "I scream for ice cream!",
        WATERMELONICLE = "Cryogenic watermelon.",
        TRAILMIX = "A healthy, natural snack.",
        HOTCHILI = "Five alarm!",
        GUACAMOLE = "Avogadro's favorite dish.",
        MONSTERMEAT = "Ugh. I don't think I should eat that.",
        MONSTERMEAT_DRIED = "Strange-smelling jerky.",
        MOOSE = "I don't exactly know what that thing is.",
        MOOSE_NESTING_GROUND = "It puts its babies there.",
        MOOSEEGG = "The babies are like excited electrons trying to escape.",
        MOSSLING = "Aaah! You are definitely not an electron!",
        FEATHERFAN = "Down, to bring the temperature down.",
        MINIFAN = "Somehow the breeze comes out the back twice as fast.",
        GOOSE_FEATHER = "Fluffy!",
        STAFF_TORNADO = "Spinning doom.",
        MOSQUITO =
        {
            GENERIC = "Disgusting little bloodsucker.",
            HELD = "Hey, is that my blood?",
        },
        MOSQUITOSACK = "It's probably someone else's blood...",
        MOUND =
        {
            DUG = "He probably deserved it.",
            GENERIC = "I bet there's all sorts of good stuff down there!",
        },
        NIGHTLIGHT = "It gives off a spooky light.",
        NIGHTMAREFUEL = "This stuff is crazy!",
        NIGHTSWORD = "Why would anyone make this? It's terrifying.",
        NITRE = "I'm not a geologist.",
        ONEMANBAND = "We should add a beefalo bell.",
        OASISLAKE =
		{
			GENERIC = "Is that a mirage?",
			EMPTY = "It's dry as a bone.",
		},
        PANDORASCHEST = "It may contain something fantastic! Or horrible.",
        PANFLUTE = "To serenade the animals.",
        PAPYRUS = "Some sheets of paper.",
        WAXPAPER = "Some sheets of wax paper.",
        PENGUIN = "Must be breeding season.",
        PERD = "Stupid bird! Stay away from those berries!",
        PEROGIES = "These turned out pretty good.",
        PETALS = "Sure showed those flowers who's boss!",
        PETALS_EVIL = "I'm not sure I want to hold those.",
        PHLEGM = "It's thick and pliable. And salty.",
        PICKAXE = "Iconic, isn't it?",
        PIGGYBACK = "This little piggy's gone... \"home\".",
        PIGHEAD =
        {
            GENERIC = "Looks like an offering to the beast.",
            BURNT = "Crispy.",
        },
        PIGHOUSE =
        {
            FULL = "I can see a snout pressed up against the window.",
            GENERIC = "These pigs have pretty fancy houses.",
            LIGHTSOUT = "Come ON! I know you're home!",
            BURNT = "Not so fancy now, pig!",
        },
        PIGKING = "Ewwww, he smells!",
        PIGMAN =
        {
            DEAD = "Someone should tell its family.",
            FOLLOWER = "You're part of my entourage.",
            GENERIC = "They kind of creep me out.",
            GUARD = "Looks serious.",
            WEREPIG = "Not a friendly pig!!",
        },
        PIGSKIN = "It still has the tail on it.",
        PIGTENT = "Smells like bacon.",
        PIGTORCH = "Sure looks cozy.",
        PINECONE = "I can hear a tiny tree inside it, trying to get out.",
        PINECONE_SAPLING = "It'll be a tree soon!",
        LUMPY_SAPLING = "How did this tree even reproduce?",
        PITCHFORK = "Now I just need an angry mob to join.",
        PLANTMEAT = "That doesn't look very appealing.",
        PLANTMEAT_COOKED = "At least it's warm now.",
        PLANT_NORMAL =
        {
            GENERIC = "Leafy!",
            GROWING = "Guh! It's growing so slowly!",
            READY = "Mmmm. Ready to harvest.",
            WITHERED = "The heat killed it.",
        },
        POMEGRANATE = "It looks like the inside of an alien's brain.",
        POMEGRANATE_COOKED = "Haute Cuisine!",
        POMEGRANATE_SEEDS = "It's a seed.",
        POND = "I can't see the bottom!",
        POOP = "I should fill my pockets!",
        FERTILIZER = "That is definitely a bucket full of poop.",
        PUMPKIN = "It's as big as my head!",
        PUMPKINCOOKIE = "That's a pretty gourd cookie!",
        PUMPKIN_COOKED = "How did it not turn into a pie?",
        PUMPKIN_LANTERN = "Spooky!",
        PUMPKIN_SEEDS = "It's a seed.",
        PURPLEAMULET = "It's whispering to me.",
        PURPLEGEM = "It contains the mysteries of the universe.",
        RABBIT =
        {
            GENERIC = "He's looking for carrots.",
            HELD = "Do you like science?",
        },
        RABBITHOLE =
        {
            GENERIC = "That must lead to the Kingdom of the Bunnymen.",
            SPRING = "The Kingdom of the Bunnymen is closed for the season.",
        },
        RAINOMETER =
        {
            GENERIC = "It measures cloudiness.",
            BURNT = "The measuring parts went up in a cloud of smoke.",
        },
        RAINCOAT = "Keeps the rain where it ought to be. Outside your body.",
        RAINHAT = "Messy hair... the terrible price of dryness.",
        RATATOUILLE = "An excellent source of fiber.",
        RAZOR = "A sharpened rock tied to a stick. For hygiene!",
        REDGEM = "It sparkles with inner warmth.",
        RED_CAP = "It smells funny.",
        RED_CAP_COOKED = "It's different now...",
        RED_MUSHROOM =
        {
            GENERIC = "It's a mushroom.",
            INGROUND = "It's sleeping.",
            PICKED = "I wonder if it will come back?",
        },
        REEDS =
        {
            BURNING = "That's really burning!",
            GENERIC = "It's a clump of reeds.",
            PICKED = "All the useful reeds have already been picked.",
        },
        RELIC = "Ancient household goods.",
        RUINS_RUBBLE = "This can be fixed.",
        RUBBLE = "Just bits and pieces of rock.",
        RESEARCHLAB =
        {
            GENERIC = "It breaks down objects into their scientific components.",
            BURNT = "It won't be doing much science now.",
        },
        RESEARCHLAB2 =
        {
            GENERIC = "It's even more science-y than the last one!",
            BURNT = "The extra science didn't keep it alive.",
        },
        RESEARCHLAB3 =
        {
            GENERIC = "What have I created?",
            BURNT = "Whatever it was, it's burnt now.",
        },
        RESEARCHLAB4 =
        {
            GENERIC = "Who would name something that?",
            BURNT = "Fire doesn't really solve naming issues...",
        },
        RESURRECTIONSTATUE =
        {
            GENERIC = "What a handsome devil!",
            BURNT = "Not much use anymore.",
        },
        RESURRECTIONSTONE = "It's always a good idea to touch base.",
        ROBIN =
        {
            GENERIC = "Does that mean winter is gone?",
            HELD = "He likes my pocket.",
        },
        ROBIN_WINTER =
        {
            GENERIC = "Life in the frozen wastes.",
            HELD = "It's so soft.",
        },
        ROBOT_PUPPET = "They're trapped!", --single player
        ROCK_LIGHT =
        {
            GENERIC = "A crusted over lava pit.",--removed
            OUT = "Looks fragile.",--removed
            LOW = "The lava's crusting over.",--removed
            NORMAL = "Nice and comfy.",--removed
        },
        CAVEIN_BOULDER =
        {
            GENERIC = "I think I can lift this one.",
            RAISED = "It's out of reach.",
        },
        ROCK = "It wouldn't fit in my pocket.",
        PETRIFIED_TREE = "It looks scared stiff.",
        ROCK_PETRIFIED_TREE = "It looks scared stiff.",
        ROCK_PETRIFIED_TREE_OLD = "It looks scared stiff.",
        ROCK_ICE =
        {
            GENERIC = "Ice to meet you.",
            MELTED = "Won't be useful until it freezes again.",
        },
        ROCK_ICE_MELTED = "Won't be useful until it freezes again.",
        ICE = "Ice to meet you.",
        ROCKS = "We could make stuff with these.",
        ROOK = "Storm the castle!",
        ROPE = "Some short lengths of rope.",
        ROTTENEGG =
        {
            GENERIC = "Ew! It stinks!",
            CAN_PROCESS = "only_used_by_wx78",
        },
        ROYAL_JELLY = "It infuses the eater with the power of science!",
        JELLYBEAN = "One part jelly, one part bean.",
        SADDLE_BASIC = "That'll allow the mounting of some smelly animal.",
        SADDLE_RACE = "This saddle really flies!",
        SADDLE_WAR = "The only problem is the saddle sores.",
        SADDLEHORN = "This could take a saddle off.",
        SALTLICK = "How many licks does it take to get to the center?",
        BRUSH = "I bet the beefalo really like this.",
		SANITYROCK =
		{
			ACTIVE = "That's a CRAZY looking rock!",
			INACTIVE = "Where did the rest of it go?",
		},
		SAPLING =
		{
			BURNING = "That's burning fast!",
			WITHERED = "It might be okay if it cooled down.",
			GENERIC = "Baby trees are so cute!",
			PICKED = "That'll teach him.",
			DISEASED = "It looks pretty sick.", --removed
			DISEASING = "Err, something's not right.", --removed
		},
   		SCARECROW =
   		{
			GENERIC = "All dressed up and no where to crow.",
			BURNING = "Someone made that strawman eat crow.",
			BURNT = "Someone MURDERed that scarecrow!",
   		},
   		SCULPTINGTABLE=
   		{
			EMPTY = "We can make stone sculptures with this.",
			BLOCK = "Ready for sculpting.",
			SCULPTURE = "A masterpiece!",
			BURNT = "Burnt right down.",
   		},
        SCULPTURE_KNIGHTHEAD = "Where's the rest of it?",
		SCULPTURE_KNIGHTBODY =
		{
			COVERED = "It's an odd marble statue.",
			UNCOVERED = "I guess he cracked under the pressure.",
			FINISHED = "At least it's back in one piece now.",
			READY = "Something's moving inside.",
		},
        SCULPTURE_BISHOPHEAD = "Is that a head?",
		SCULPTURE_BISHOPBODY =
		{
			COVERED = "It looks old, but it feels new.",
			UNCOVERED = "There's a big piece missing.",
			FINISHED = "Now what?",
			READY = "Something's moving inside.",
		},
        SCULPTURE_ROOKNOSE = "Where did this come from?",
		SCULPTURE_ROOKBODY =
		{
			COVERED = "It's some sort of marble statue.",
			UNCOVERED = "It's not in the best shape.",
			FINISHED = "All patched up.",
			READY = "Something's moving inside.",
		},
        GARGOYLE_HOUND = "I don't like how it's looking at me.",
        GARGOYLE_WEREPIG = "It looks very lifelike.",
		SEEDS = "Each one is a tiny mystery.",
		SEEDS_COOKED = "That cooked the life right out of 'em!",
		SEWING_KIT = "Darn it! Darn it all to heck!",
		SEWING_TAPE = "Good for mending.",
		SHOVEL = "There's a lot going on underground.",
		SILK = "It comes from a spider's butt.",
		SKELETON = "Better you than me.",
		SCORCHED_SKELETON = "Spooky.",
        SKELETON_NOTPLAYER = "These are not human bones.",
		SKULLCHEST = "I'm not sure if I want to open it.", --removed
		SMALLBIRD =
		{
			GENERIC = "That's a rather small bird.",
			HUNGRY = "It looks hungry.",
			STARVING = "It must be starving.",
			SLEEPING = "It's barely making a peep.",
		},
		SMALLMEAT = "A tiny chunk of dead animal.",
		SMALLMEAT_DRIED = "A little jerky.",
		SPAT = "What a crusty looking animal.",
		SPEAR = "That's one pointy stick.",
		SPEAR_WATHGRITHR = "It feels very stabby.",
		WATHGRITHRHAT = "Pretty fancy hat, that.",
		SPIDER =
		{
			DEAD = "Ewwww!",
			GENERIC = "I hate spiders.",
			SLEEPING = "I'd better not be here when he wakes up.",
		},
		SPIDERDEN = "Sticky!",
		SPIDEREGGSACK = "I hope these don't hatch. Period.",
		SPIDERGLAND = "It has a tangy, antiseptic smell.",
		SPIDERHAT = "I hope I got all of the spider goo out of it.",
		SPIDERQUEEN = "AHHHHHHHH! That spider is huge!",
		SPIDER_WARRIOR =
		{
			DEAD = "Good riddance!",
			GENERIC = "Looks even meaner than usual.",
			SLEEPING = "I should keep my distance.",
		},
        SPOILED_FOOD =
        {
            GENERIC = "It's a furry ball of rotten food.",
            CAN_PROCESS = "only_used_by_wx78",
        },
        STAGEHAND =
        {
			AWAKE = "Just keep your hand to yourself, alright?",
			HIDING = "Something's odd here, but I can't put my finger on it.",
        },
        STATUE_MARBLE =
        {
            GENERIC = "It's a fancy marble statue.",
            TYPE1 = "Don't lose your head now!",
            TYPE2 = "Statuesque.",
            TYPE3 = "I wonder who the artist is.", --bird bath type statue
        },
		STATUEHARP = "What happened to the head?",
		STATUEMAXWELL = "He's a lot shorter in person.",
		STEELWOOL = "Scratchy metal fibers.",
		STINGER = "Looks sharp!",
		STRAWHAT = "Hats always ruin my hair.",
		STUFFEDEGGPLANT = "It's really stuffing!",
		SWEATERVEST = "This vest is dapper as all get-out.",
		REFLECTIVEVEST = "Keep off, evil sun!",
		HAWAIIANSHIRT = "It's not lab-safe!",
		TAFFY = "If I had a dentist they'd be mad I ate stuff like that.",
		TALLBIRD = "That's a tall bird!",
		TALLBIRDEGG = "Will it hatch?",
		TALLBIRDEGG_COOKED = "Delicious and nutritious.",
		TALLBIRDEGG_CRACKED =
		{
			COLD = "Is it shivering or am I?",
			GENERIC = "Looks like it's hatching!",
			HOT = "Are eggs supposed to sweat?",
			LONG = "I have a feeling this is going to take a while...",
			SHORT = "It should hatch any time now.",
		},
		TALLBIRDNEST =
		{
			GENERIC = "That's quite an egg!",
			PICKED = "The nest is empty.",
		},
		TEENBIRD =
		{
			GENERIC = "Not a very tall bird.",
			HUNGRY = "You need some food and quick, huh?",
			STARVING = "It has a dangerous look in its eye.",
			SLEEPING = "It's getting some shut-eye",
		},
		TELEPORTATO_BASE =
		{
			ACTIVE = "With this I can surely pass through space and time!", --single player
			GENERIC = "This appears to be a nexus to another world!", --single player
			LOCKED = "There's still something missing.", --single player
			PARTIAL = "Soon, the invention will be complete!", --single player
		},
		TELEPORTATO_BOX = "This may control the polarity of the whole universe.", --single player
		TELEPORTATO_CRANK = "Tough enough to handle the most intense experiments.", --single player
		TELEPORTATO_POTATO = "This metal potato contains great and fearful power...", --single player
		TELEPORTATO_RING = "A ring that could focus dimensional energies.", --single player
		TELESTAFF = "That could reveal the world.",
		TENT =
		{
			GENERIC = "I get sort of crazy when I don't sleep.",
			BURNT = "Nothing left to sleep in.",
		},
		SIESTAHUT =
		{
			GENERIC = "A nice place for an afternoon rest, safely out of the heat.",
			BURNT = "It won't provide much shade now.",
		},
		TENTACLE = "That looks dangerous.",
		TENTACLESPIKE = "It's pointy and slimy.",
		TENTACLESPOTS = "I think these were its genitalia.",
		TENTACLE_PILLAR = "A slimy pole.",
        TENTACLE_PILLAR_HOLE = "Seems stinky, but worth exploring.",
		TENTACLE_PILLAR_ARM = "Little slippery arms.",
		TENTACLE_GARDEN = "Yet another slimy pole.",
		TOPHAT = "What a nice hat.",
		TORCH = "Something to hold back the night.",
		TRANSISTOR = "It's whirring with electricity.",
		TRAP = "I wove it real tight.",
		TRAP_TEETH = "This is a nasty surprise.",
		TRAP_TEETH_MAXWELL = "I'll want to avoid stepping on that!", --single player
		TREASURECHEST =
		{
			GENERIC = "It's a tickle trunk!",
			BURNT = "That trunk was truncated.",
            UPGRADED_STACKSIZE = "It's been sizably improved.",
		},
		TREASURECHEST_TRAP = "How convenient!",
        CHESTUPGRADE_STACKSIZE = "The laws of physics are surprisingly flexible.", -- Describes the kit upgrade item.
		COLLAPSEDCHEST = "The laws of physics have been bent and broken.",
		SACRED_CHEST =
		{
			GENERIC = "I hear whispers. It wants something.",
			LOCKED = "It's passing its judgment.",
		},
		TREECLUMP = "It's almost like someone is trying to prevent me from going somewhere.", --removed

		TRINKET_1 = "Melted. Maybe Willow had some fun with them?", --Melted Marbles
		TRINKET_2 = "What's kazoo with you?", --Fake Kazoo
		TRINKET_3 = "The knot is stuck. Forever.", --Gord's Knot
		TRINKET_4 = "It must be some kind of religious artifact.", --Gnome
		TRINKET_5 = "Sadly it's too small for me to escape on.", --Toy Rocketship
		TRINKET_6 = "Their electricity carrying days are over.", --Frazzled Wires
		TRINKET_7 = "There's no time for fun and games!", --Ball and Cup
		TRINKET_8 = "Great. All of my tub stopping needs are met.", --Rubber Bung
		TRINKET_9 = "I'm more of a zipper person, myself.", --Mismatched Buttons
		TRINKET_10 = "They've quickly become Wes' favorite prop.", --Dentures
		TRINKET_11 = "Hal whispers beautiful lies to me.", --Lying Robot
		TRINKET_12 = "That's just asking to be experimented on.", --Dessicated Tentacle
		TRINKET_13 = "It must be some kind of religious artifact.", --Gnomette
		TRINKET_14 = "Now if I only had some tea...", --Leaky Teacup
		TRINKET_15 = "...Maxwell left his stuff out again.", --Pawn
		TRINKET_16 = "...Maxwell left his stuff out again.", --Pawn
		TRINKET_17 = "A horrifying utensil fusion. Maybe science *can* go too far.", --Bent Spork
		TRINKET_18 = "I wonder what it's hiding?", --Trojan Horse
		TRINKET_19 = "It doesn't spin very well.", --Unbalanced Top
		TRINKET_20 = "Wigfrid keeps jumping out and hitting me with it?!", --Backscratcher
		TRINKET_21 = "This egg beater is all bent out of shape.", --Egg Beater
		TRINKET_22 = "I have a few theories about this string.", --Frayed Yarn
		TRINKET_23 = "I can put my shoes on without help, thanks.", --Shoehorn
		TRINKET_24 = "I think Wickerbottom had a cat.", --Lucky Cat Jar
		TRINKET_25 = "It smells kind of stale.", --Air Unfreshener
		TRINKET_26 = "Food and a cup! The ultimate survival container.", --Potato Cup
		TRINKET_27 = "If you unwound it you could poke someone from really far away.", --Coat Hanger
		TRINKET_28 = "How Machiavellian.", --Rook
        TRINKET_29 = "How Machiavellian.", --Rook
        TRINKET_30 = "Honestly, he just leaves them out wherever.", --Knight
        TRINKET_31 = "Honestly, he just leaves them out wherever.", --Knight
        TRINKET_32 = "I know someone who'd have a ball with this!", --Cubic Zirconia Ball
        TRINKET_33 = "I hope this doesn't attract spiders.", --Spider Ring
        TRINKET_34 = "Let's make a wish. For science.", --Monkey Paw
        TRINKET_35 = "Hard to find a good flask around here.", --Empty Elixir
        TRINKET_36 = "I might need these after all that candy.", --Faux fangs
        TRINKET_37 = "I don't believe in the supernatural.", --Broken Stake
        TRINKET_38 = "I think it came from another world. One with grifts.", -- Binoculars Griftlands trinket
        TRINKET_39 = "I wonder where the other one is?", -- Lone Glove Griftlands trinket
        TRINKET_40 = "Holding it makes me feel like bartering.", -- Snail Scale Griftlands trinket
        TRINKET_41 = "It's a little warm to the touch.", -- Goop Canister Hot Lava trinket
        TRINKET_42 = "It's full of someone's childhood memories.", -- Toy Cobra Hot Lava trinket
        TRINKET_43= "It's not very good at jumping.", -- Crocodile Toy Hot Lava trinket
        TRINKET_44 = "It's some sort of plant specimen.", -- Broken Terrarium ONI trinket
        TRINKET_45 = "It's picking up frequencies from another world.", -- Odd Radio ONI trinket
        TRINKET_46 = "Maybe a tool for testing aerodynamics?", -- Hairdryer ONI trinket

        -- The numbers align with the trinket numbers above.
        LOST_TOY_1  = "I'm sure there's a perfectly scientific explanation for that.",
        LOST_TOY_2  = "I'm sure there's a perfectly scientific explanation for that.",
        LOST_TOY_7  = "I'm sure there's a perfectly scientific explanation for that.",
        LOST_TOY_10 = "I'm sure there's a perfectly scientific explanation for that.",
        LOST_TOY_11 = "I'm sure there's a perfectly scientific explanation for that.",
        LOST_TOY_14 = "I'm sure there's a perfectly scientific explanation for that.",
        LOST_TOY_18 = "I'm sure there's a perfectly scientific explanation for that.",
        LOST_TOY_19 = "I'm sure there's a perfectly scientific explanation for that.",
        LOST_TOY_42 = "I'm sure there's a perfectly scientific explanation for that.",
        LOST_TOY_43 = "I'm sure there's a perfectly scientific explanation for that.",

        HALLOWEENCANDY_1 = "The cavities are probably worth it, right?",
        HALLOWEENCANDY_2 = "What corruption of science grew these?",
        HALLOWEENCANDY_3 = "It's... corn.",
        HALLOWEENCANDY_4 = "They wriggle on the way down.",
        HALLOWEENCANDY_5 = "My teeth are going to have something to say about this tomorrow.",
        HALLOWEENCANDY_6 = "I... don't think I'll be eating those.",
        HALLOWEENCANDY_7 = "Everyone'll be raisin' a fuss over these.",
        HALLOWEENCANDY_8 = "Only a sucker wouldn't love this.",
        HALLOWEENCANDY_9 = "Sticks to your teeth.",
        HALLOWEENCANDY_10 = "Only a sucker wouldn't love this.",
        HALLOWEENCANDY_11 = "Much better tasting than the real thing.",
        HALLOWEENCANDY_12 = "Did that candy just move?", --ONI meal lice candy
        HALLOWEENCANDY_13 = "Oh, my poor jaw.", --Griftlands themed candy
        HALLOWEENCANDY_14 = "I don't do well with spice.", --Hot Lava pepper candy
        CANDYBAG = "It's some sort of delicious pocket dimension for sugary treats.",

		HALLOWEEN_ORNAMENT_1 = "A spectornament I could hang in a tree.",
		HALLOWEEN_ORNAMENT_2 = "Completely batty decoration.",
		HALLOWEEN_ORNAMENT_3 = "This wood look good hanging somewhere.",
		HALLOWEEN_ORNAMENT_4 = "Almost i-tentacle to the real ones.",
		HALLOWEEN_ORNAMENT_5 = "Eight-armed adornment.",
		HALLOWEEN_ORNAMENT_6 = "Everyone's raven about tree decorations these days.",

		HALLOWEENPOTION_DRINKS_WEAK = "I was hoping for something bigger.",
		HALLOWEENPOTION_DRINKS_POTENT = "A potent potion.",
        HALLOWEENPOTION_BRAVERY = "Full of grit.",
		HALLOWEENPOTION_MOON = "Infused with transforming such-and-such.",
		HALLOWEENPOTION_FIRE_FX = "Crystallized inferno.",
		MADSCIENCE_LAB = "Sanity is a small price to pay for science!",
		LIVINGTREE_ROOT = "Something's in there! I'll have to root it out.",
		LIVINGTREE_SAPLING = "It'll grow up big and horrifying.",

        DRAGONHEADHAT = "So who gets to be the head?",
        DRAGONBODYHAT = "I'm middling on this middle piece.",
        DRAGONTAILHAT = "Someone has to bring up the rear.",
        PERDSHRINE =
        {
            GENERIC = "I feel like it wants something.",
            EMPTY = "I've got to plant something there.",
            BURNT = "That won't do at all.",
        },
        REDLANTERN = "This lantern feels more special than the others.",
        LUCKY_GOLDNUGGET = "What a lucky find!",
        FIRECRACKERS = "Filled with explosion science!",
        PERDFAN = "It's inordinately large.",
        REDPOUCH = "Is there something inside?",
        WARGSHRINE =
        {
            GENERIC = "I should make something fun.",
            EMPTY = "I need to put a torch in it.",
            BURNING = "I should make something fun.", --for willow to override
            BURNT = "It burned down.",
        },
        CLAYWARG =
        {
            GENERIC = "A terror cotta monster!",
            STATUE = "Did it just move?",
        },
        CLAYHOUND =
        {
            GENERIC = "It's been unleashed!",
            STATUE = "It looks so real.",
        },
        HOUNDWHISTLE = "This'd stop a dog in its tracks.",
        CHESSPIECE_CLAYHOUND = "That thing's the leashed of my worries.",
        CHESSPIECE_CLAYWARG = "And I didn't even get eaten!",

		PIGSHRINE =
		{
            GENERIC = "More stuff to make.",
            EMPTY = "It's hungry for meat.",
            BURNT = "Burnt out.",
		},
		PIG_TOKEN = "This looks important.",
		PIG_COIN = "This'll pay off in a fight.",
		YOTP_FOOD1 = "A feast fit for me.",
		YOTP_FOOD2 = "A meal only a beast would love.",
		YOTP_FOOD3 = "Nothing fancy.",

		PIGELITE1 = "What are you looking at?", --BLUE
		PIGELITE2 = "He's got gold fever!", --RED
		PIGELITE3 = "Here's mud in your eye!", --WHITE
		PIGELITE4 = "Wouldn't you rather hit someone else?", --GREEN

		PIGELITEFIGHTER1 = "What are you looking at?", --BLUE
		PIGELITEFIGHTER2 = "He's got gold fever!", --RED
		PIGELITEFIGHTER3 = "Here's mud in your eye!", --WHITE
		PIGELITEFIGHTER4 = "Wouldn't you rather hit someone else?", --GREEN

		CARRAT_GHOSTRACER = "That's... disconcerting.",

        YOTC_CARRAT_RACE_START = "It's a good enough place to start.",
        YOTC_CARRAT_RACE_CHECKPOINT = "You've made your point.",
        YOTC_CARRAT_RACE_FINISH =
        {
            GENERIC = "It's really more of a finish circle than a line.",
            BURNT = "It's all gone up in flames!",
            I_WON = "Ha HA! Science prevails!",
            SOMEONE_ELSE_WON = "Sigh... congratulations, {winner}.",
        },

		YOTC_CARRAT_RACE_START_ITEM = "Well, it's a start.",
        YOTC_CARRAT_RACE_CHECKPOINT_ITEM = "That checks out.",
		YOTC_CARRAT_RACE_FINISH_ITEM = "The end's in sight.",

		YOTC_SEEDPACKET = "Looks pretty seedy, if you ask me.",
		YOTC_SEEDPACKET_RARE = "Hey there, fancy-plants!",

		MINIBOATLANTERN = "How illuminating!",

        YOTC_CARRATSHRINE =
        {
            GENERIC = "What to make...",
            EMPTY = "Hm... what does a carrat like to eat?",
            BURNT = "Smells like roasted carrots.",
        },

        YOTC_CARRAT_GYM_DIRECTION =
        {
            GENERIC = "This'll get things moving in the right direction.",
            RAT = "You would make an excellent lab rat.",
            BURNT = "My training regimen crashed and burned.",
        },
        YOTC_CARRAT_GYM_SPEED =
        {
            GENERIC = "I need to get my carrat up to speed.",
            RAT = "Faster... faster!",
            BURNT = "I may have overdone it.",
        },
        YOTC_CARRAT_GYM_REACTION =
        {
            GENERIC = "Let's train those carrat-like reflexes!",
            RAT = "The subject's response time is steadily improving!",
            BURNT = "A small loss to take in the pursuit of science.",
        },
        YOTC_CARRAT_GYM_STAMINA =
        {
            GENERIC = "Getting strong now!",
            RAT = "This carrat... will be unstoppable!!",
            BURNT = "You can't stop progress! But this will delay it...",
        },

        YOTC_CARRAT_GYM_DIRECTION_ITEM = "I'd better get training!",
        YOTC_CARRAT_GYM_SPEED_ITEM = "I'd better get this assembled.",
        YOTC_CARRAT_GYM_STAMINA_ITEM = "This should help improve my carrat's stamina",
        YOTC_CARRAT_GYM_REACTION_ITEM = "This should improve my carrat's reaction time considerably.",

        YOTC_CARRAT_SCALE_ITEM = "This will help car-rate my car-rat.",
        YOTC_CARRAT_SCALE =
        {
            GENERIC = "Hopefully the scales tip in my favor.",
            CARRAT = "I suppose no matter what, it's still just a sentient vegetable.",
            CARRAT_GOOD = "This carrat looks ripe for racing!",
            BURNT = "What a mess.",
        },

        YOTB_BEEFALOSHRINE =
        {
            GENERIC = "What to make...",
            EMPTY = "Hm... what makes a beefalo?",
            BURNT = "Smells like barbeque.",
        },

        BEEFALO_GROOMER =
        {
            GENERIC = "There's no beefalo here to groom.",
            OCCUPIED = "Let's beautify this beefalo!",
            BURNT = "I styled my beefalo in the hottest fashions... and paid the price.",
        },
        BEEFALO_GROOMER_ITEM = "I'd better set this up somewhere.",

        YOTR_RABBITSHRINE =
        {
            GENERIC = "What to make...",
            EMPTY = "That rabbit looks hungry.",
            BURNT = "Smells like veggie barbecue.",
        },

        NIGHTCAPHAT = "No more bedhead for this scientist!",

        YOTR_FOOD1 = "It's made with carrots, so science says it must be healthy.",
        YOTR_FOOD2 = "Blue is the most scientific flavor.",
        YOTR_FOOD3 = "A jiggly treat.",
        YOTR_FOOD4 = "Bunny-hop right into my mouth!",

        YOTR_TOKEN = "I should be careful who I hand this out to.",

        COZY_BUNNYMAN = "They look so cozy.",

        HANDPILLOW_BEEFALOWOOL = "If only it didn't also smell like a beefalo.",
        HANDPILLOW_KELP = "It's soggier than I would like.",
        HANDPILLOW_PETALS = "At least it smells nicer than the beefalo pillow.",
        HANDPILLOW_STEELWOOL = "Who would sleep on this?",

        BODYPILLOW_BEEFALOWOOL = "If only it didn't also smell like a beefalo.",
        BODYPILLOW_KELP = "It's soggier than I would like.",
        BODYPILLOW_PETALS = "At least it smells nicer than the beefalo pillow.",
        BODYPILLOW_STEELWOOL = "Who would sleep on this?",

		BISHOP_CHARGE_HIT = "Ow!",
		TRUNKVEST_SUMMER = "Wilderness casual.",
		TRUNKVEST_WINTER = "Winter survival gear.",
		TRUNK_COOKED = "Somehow even more nasal than before.",
		TRUNK_SUMMER = "A light breezy trunk.",
		TRUNK_WINTER = "A thick, hairy trunk.",
		TUMBLEWEED = "Who knows what that tumbleweed has picked up.",
		TURKEYDINNER = "Mmmm.",
		TWIGS = "It's a bunch of small twigs.",
		UMBRELLA = "I always hate when my hair gets wet and poofy.",
		GRASS_UMBRELLA = "My hair looks good wet... it's when it dries that's the problem.",
		UNIMPLEMENTED = "It doesn't look finished! It could be dangerous.",
		WAFFLES = "I'm waffling on whether it needs more syrup.",
		WALL_HAY =
		{
			GENERIC = "Hmmmm. I guess that'll have to do.",
			BURNT = "That won't do at all.",
		},
		WALL_HAY_ITEM = "This seems like a bad idea.",
		WALL_STONE = "That's a nice wall.",
		WALL_STONE_ITEM = "They make me feel so safe.",
		WALL_RUINS = "An ancient piece of wall.",
		WALL_RUINS_ITEM = "A solid piece of history.",
		WALL_WOOD =
		{
			GENERIC = "Pointy!",
			BURNT = "Burnt!",
		},
		WALL_WOOD_ITEM = "Pickets!",
		WALL_MOONROCK = "Spacey and smooth!",
		WALL_MOONROCK_ITEM = "Very light, but surprisingly tough.",
		WALL_DREADSTONE = "I feel so... safe?",
		WALL_DREADSTONE_ITEM = "What could go wrong?",
        WALL_SCRAP = "It's made of garbage.",
        WALL_SCRAP_ITEM = "It's like a bundle wrap, of scrap.",
		FENCE = "It's just a wood fence.",
        FENCE_ITEM = "All we need to build a nice, sturdy fence.",
        FENCE_GATE = "It opens. And closes sometimes, too.",
        FENCE_GATE_ITEM = "All we need to build a nice, sturdy gate.",
		WALRUS = "Walruses are natural predators.",
		WALRUSHAT = "It's covered with walrus hairs.",
		WALRUS_CAMP =
		{
			EMPTY = "Looks like somebody was camping here.",
			GENERIC = "It looks warm and cozy inside.",
		},
		WALRUS_TUSK = "I'm sure I'll find a use for it eventually.",
		WARDROBE =
		{
			GENERIC = "It holds dark, forbidden secrets...",
            BURNING = "That's burning fast!",
			BURNT = "It's out of style now.",
		},
		WARG = "You might be something to reckon with, big dog.",
        WARGLET = "It's going to be one of those days...",

		WASPHIVE = "I think those bees are mad.",
		WATERBALLOON = "What a scientific marvel!",
		WATERMELON = "Sticky sweet.",
		WATERMELON_COOKED = "Juicy and warm.",
		WATERMELONHAT = "Let the juice run down your face.",
		WAXWELLJOURNAL =
		{
			GENERIC = "Spooky.",
			NEEDSFUEL = "only_used_by_waxwell",
		},
		WETGOOP = "It tastes like nothing.",
        WHIP = "Nothing like loud noises to help keep the peace.",
		WINTERHAT = "It'll be good for when winter comes.",
		WINTEROMETER =
		{
			GENERIC = "Mercurial.",
			BURNT = "Its measuring days are over.",
		},

        WINTER_TREE =
        {
            BURNT = "That puts a damper on the festivities.",
            BURNING = "That was a mistake, I think.",
            CANDECORATE = "Happy Winter's Feast!",
            YOUNG = "It's almost Winter's Feast!",
        },
		WINTER_TREESTAND =
		{
			GENERIC = "I need a pine cone for that.",
            BURNT = "That puts a damper on the festivities.",
		},
        WINTER_ORNAMENT = "Every scientist appreciates a good bauble.",
        WINTER_ORNAMENTLIGHT = "A tree's not complete without some electricity.",
        WINTER_ORNAMENTBOSS = "This one is especially impressive.",
		WINTER_ORNAMENTFORGE = "I should hang this one over a fire.",
		WINTER_ORNAMENTGORGE = "For some reason it makes me hungry.",
        WINTER_ORNAMENTPEARL = "Really fine work considering she has claws.",

        WINTER_FOOD1 = "The anatomy's not right, but I'll overlook it.", --gingerbread cookie
        WINTER_FOOD2 = "I'm going to eat forty. For science.", --sugar cookie
        WINTER_FOOD3 = "A Yuletide toothache waiting to happen.", --candy cane
        WINTER_FOOD4 = "That experiment may have been a tiny bit unethical.", --fruitcake
        WINTER_FOOD5 = "It's nice to eat something other than berries for once.", --yule log cake
        WINTER_FOOD6 = "I'm puddin' that straight in my mouth!", --plum pudding
        WINTER_FOOD7 = "It's a hollowed apple filled with yummy juice.", --apple cider
        WINTER_FOOD8 = "How does it stay warm? A thermodynamical mug?", --hot cocoa
        WINTER_FOOD9 = "Can science explain why it tastes so good?", --eggnog
        WINTER_FOOD10 = "Orange, you into sweets?", --chocolate orange

		WINTERSFEASTOVEN =
		{
			GENERIC = "A festive furnace for flame-grilled foodstuffs!",
			COOKING = "Cooking really is a science.",
			ALMOST_DONE_COOKING = "The science is almost done!",
			DISH_READY = "Science says it's done.",
		},
		BERRYSAUCE = "Equal parts merry and berry.",
		BIBINGKA = "Soft and spongy.",
		CABBAGEROLLS = "The meat hides inside the cabbage to avoid predators.",
		FESTIVEFISH = "I wouldn't mind sampling some seasonal seafood.",
		GRAVY = "It's all gravy.",
		LATKES = "I could eat a latke more of these.",
		LUTEFISK = "Is there any trumpetfisk?",
		MULLEDDRINK = "This punch has a kick to it.",
		PANETTONE = "This Yuletide bread really rose to the occasion.",
		PAVLOVA = "I lova good Pavlova.",
		PICKLEDHERRING = "You won't be herring any complaints from me.",
		POLISHCOOKIE = "I'll polish off this whole plate!",
		PUMPKINPIE = "I should probably just eat the whole thing... for science.",
		ROASTTURKEY = "I see a big juicy drumstick with my name on it.",
		STUFFING = "That's the good stuff!",
		SWEETPOTATO = "Science has created a hybrid between dinner and dessert.",
		TAMALES = "If I eat much more I'm going to start feeling a bit husky.",
		TOURTIERE = "Pleased to eat you.",

		TABLE_WINTERS_FEAST =
		{
			GENERIC = "A feastival table.",
			HAS_FOOD = "Time to eat!",
			WRONG_TYPE = "It's not the season for that.",
			BURNT = "Who would do such a thing?",
		},

		GINGERBREADWARG = "Time to desert this dessert.",
		GINGERBREADHOUSE = "Room and board all rolled into one.",
		GINGERBREADPIG = "I'd better follow him.",
		CRUMBS = "A crummy way to hide yourself.",
		WINTERSFEASTFUEL = "The spirit of the season!",

        KLAUS = "What on earth is that thing!",
        KLAUS_SACK = "We should definitely open that.",
		KLAUSSACKKEY = "It's really fancy for a deer antler.",
		WORMHOLE =
		{
			GENERIC = "Soft and undulating.",
			OPEN = "Science compels me to jump in.",
		},
		WORMHOLE_LIMITED = "Guh, that thing looks worse off than usual.",
		ACCOMPLISHMENT_SHRINE = "I want to use it, and I want the world to know that I did.", --single player
		LIVINGTREE = "Is it watching me?",
		ICESTAFF = "It's cold to the touch.",
		REVIVER = "The beating of this hideous heart will bring a ghost back to life!",
		SHADOWHEART = "The power of science must have reanimated it...",
        ATRIUM_RUBBLE =
        {
			LINE_1 = "It depicts an old civilization. The people look hungry and scared.",
			LINE_2 = "This tablet is too worn to make out.",
			LINE_3 = "Something dark creeps over the city and its people.",
			LINE_4 = "The people are shedding their skins. They look different underneath.",
			LINE_5 = "It shows a massive, technologically advanced city.",
		},
        ATRIUM_STATUE = "It doesn't seem fully real.",
        ATRIUM_LIGHT =
        {
			ON = "A truly unsettling light.",
			OFF = "Something must power it.",
		},
        ATRIUM_GATE =
        {
			ON = "Back in working order.",
			OFF = "The essential components are still intact.",
			CHARGING = "It's gaining power.",
			DESTABILIZING = "The gateway is destabilizing.",
			COOLDOWN = "It needs time to recover. Me too.",
            RITUAL_SUMMONING = "Fascinating... and deeply, deeply concerning.", -- ritual is actively summoning, shrouden has appeared through the gate in the form of the eye, its looks between players, and charlie.
        },
        ATRIUM_KEY = "There is power emanating from it.",
		LIFEINJECTOR = "A scientific breakthrough! The cure!",
		SKELETON_PLAYER =
		{
			MALE = "%s must've died performing an experiment with %s.",
			FEMALE = "%s must've died performing an experiment with %s.",
			ROBOT = "%s must've died performing an experiment with %s.",
			DEFAULT = "%s must've died performing an experiment with %s.",
		},
		HUMANMEAT = "Flesh is flesh. Where do I draw the line?",
		HUMANMEAT_COOKED = "Cooked nice and pink, but still morally gray.",
		HUMANMEAT_DRIED = "Letting it dry makes it not come from a human, right?",
		ROCK_MOON = "That rock came from the moon.",
		MOONROCKNUGGET = "That rock came from the moon.",
		MOONROCKCRATER = "I should stick something shiny in it. For research.",
		MOONROCKSEED = "There's science inside!",

        REDMOONEYE = "It can see and be seen for miles!",
        PURPLEMOONEYE = "Makes a good marker, but I wish it'd stop looking at me.",
        GREENMOONEYE = "That'll keep a watchful eye on the place.",
        ORANGEMOONEYE = "No one could get lost with that thing looking out for them.",
        YELLOWMOONEYE = "That ought to show everyone the way.",
        BLUEMOONEYE = "It's always smart to keep an eye out.",

        --Arena Event
        LAVAARENA_BOARLORD = "That's the guy in charge here.",
        BOARRIOR = "You sure are big!",
        BOARON = "I can take him!",
        PEGHOOK = "That spit is corrosive!",
        TRAILS = "He's got a strong arm on him.",
        TURTILLUS = "Its shell is so spiky!",
        SNAPPER = "This one's got bite.",
		RHINODRILL = "He's got a nose for this kind of work.",
		BEETLETAUR = "I can smell him from here!",

        LAVAARENA_PORTAL =
        {
            ON = "I'll just be going now.",
            GENERIC = "That's how we got here. Hopefully how we get back, too.",
        },
        LAVAARENA_KEYHOLE = "It needs a key.",
		LAVAARENA_KEYHOLE_FULL = "That should do it.",
        LAVAARENA_BATTLESTANDARD = "Everyone, break the Battle Standard!",
        LAVAARENA_SPAWNER = "This is where those enemies are coming from.",

        HEALINGSTAFF = "It conducts regenerative energy.",
        FIREBALLSTAFF = "It calls a meteor from above.",
        HAMMER_MJOLNIR = "It's a heavy hammer for hitting things.",
        SPEAR_GUNGNIR = "I could do a quick charge with that.",
        BLOWDART_LAVA = "That's a weapon I could use from range.",
        BLOWDART_LAVA2 = "It uses a strong blast of air to propel a projectile.",
        LAVAARENA_LUCY = "That weapon's for throwing.",
        WEBBER_SPIDER_MINION = "I guess they're fighting for us.",
        BOOK_FOSSIL = "This'll keep those monsters held for a little while.",
		LAVAARENA_BERNIE = "He might make a good distraction for us.",
		SPEAR_LANCE = "It gets to the point.",
		BOOK_ELEMENTAL = "I can't make out the text.",
		LAVAARENA_ELEMENTAL = "It's a rock monster!",

   		LAVAARENA_ARMORLIGHT = "Light, but not very durable.",
		LAVAARENA_ARMORLIGHTSPEED = "Lightweight and designed for mobility.",
		LAVAARENA_ARMORMEDIUM = "It offers a decent amount of protection.",
		LAVAARENA_ARMORMEDIUMDAMAGER = "That could help me hit a little harder.",
		LAVAARENA_ARMORMEDIUMRECHARGER = "I'd have energy for a few more stunts wearing that.",
		LAVAARENA_ARMORHEAVY = "That's as good as it gets.",
		LAVAARENA_ARMOREXTRAHEAVY = "This armor has been petrified for maximum protection.",

		LAVAARENA_FEATHERCROWNHAT = "Those fluffy feathers make me want to run!",
        LAVAARENA_HEALINGFLOWERHAT = "The blossom interacts well with healing magic.",
        LAVAARENA_LIGHTDAMAGERHAT = "My strikes would hurt a little more wearing that.",
        LAVAARENA_STRONGDAMAGERHAT = "It looks like it packs a wallop.",
        LAVAARENA_TIARAFLOWERPETALSHAT = "Looks like it amplifies healing expertise.",
        LAVAARENA_EYECIRCLETHAT = "It has a gaze full of science.",
        LAVAARENA_RECHARGERHAT = "Those crystals will quicken my abilities.",
        LAVAARENA_HEALINGGARLANDHAT = "This garland will restore a bit of my vitality.",
        LAVAARENA_CROWNDAMAGERHAT = "That could cause some major destruction.",

		LAVAARENA_ARMOR_HP = "That should keep me safe.",

		LAVAARENA_FIREBOMB = "It smells like brimstone.",
		LAVAARENA_HEAVYBLADE = "A sharp looking instrument.",

        --Quagmire
        QUAGMIRE_ALTAR =
        {
        	GENERIC = "We'd better start cooking some offerings.",
        	FULL = "It's in the process of digestinating.",
    	},
		QUAGMIRE_ALTAR_STATUE1 = "It's an old statue.",
		QUAGMIRE_PARK_FOUNTAIN = "Been a long time since it was hooked up to water.",

        QUAGMIRE_HOE = "It's a farming instrument.",

        QUAGMIRE_TURNIP = "It's a raw turnip.",
        QUAGMIRE_TURNIP_COOKED = "Cooking is science in practice.",
        QUAGMIRE_TURNIP_SEEDS = "A handful of odd seeds.",

        QUAGMIRE_GARLIC = "The number one breath enhancer.",
        QUAGMIRE_GARLIC_COOKED = "Perfectly browned.",
        QUAGMIRE_GARLIC_SEEDS = "A handful of odd seeds.",

        QUAGMIRE_ONION = "Looks crunchy.",
        QUAGMIRE_ONION_COOKED = "A successful chemical reaction.",
        QUAGMIRE_ONION_SEEDS = "A handful of odd seeds.",

        QUAGMIRE_POTATO = "The apples of the earth.",
        QUAGMIRE_POTATO_COOKED = "A successful temperature experiment.",
        QUAGMIRE_POTATO_SEEDS = "A handful of odd seeds.",

        QUAGMIRE_TOMATO = "It's red because it's full of science.",
        QUAGMIRE_TOMATO_COOKED = "Cooking's easy if you understand chemistry.",
        QUAGMIRE_TOMATO_SEEDS = "A handful of odd seeds.",

        QUAGMIRE_FLOUR = "Ready for baking.",
        QUAGMIRE_WHEAT = "It looks a bit grainy.",
        QUAGMIRE_WHEAT_SEEDS = "A handful of odd seeds.",
        --NOTE: raw/cooked carrot uses regular carrot strings
        QUAGMIRE_CARROT_SEEDS = "A handful of odd seeds.",

        QUAGMIRE_ROTTEN_CROP = "I don't think the altar will want that.",

		QUAGMIRE_SALMON = "Mm, fresh fish.",
		QUAGMIRE_SALMON_COOKED = "Ready for the dinner table.",
		QUAGMIRE_CRABMEAT = "No imitations here.",
		QUAGMIRE_CRABMEAT_COOKED = "I can put a meal together in a pinch.",
		QUAGMIRE_SUGARWOODTREE =
		{
			GENERIC = "It's full of delicious, delicious sap.",
			STUMP = "Where'd the tree go? I'm stumped.",
			TAPPED_EMPTY = "Here sappy, sappy, sap.",
			TAPPED_READY = "Sweet golden sap.",
			TAPPED_BUGS = "That's how you get ants.",
			WOUNDED = "It looks ill.",
		},
		QUAGMIRE_SPOTSPICE_SHRUB =
		{
			GENERIC = "It reminds me of those tentacle monsters.",
			PICKED = "I can't get anymore out of that shrub.",
		},
		QUAGMIRE_SPOTSPICE_SPRIG = "I could grind it up to make a spice.",
		QUAGMIRE_SPOTSPICE_GROUND = "Flavorful.",
		QUAGMIRE_SAPBUCKET = "We can use it to gather sap from the trees.",
		QUAGMIRE_SAP = "It tastes sweet.",
		QUAGMIRE_SALT_RACK =
		{
			READY = "Salt has gathered on the rope.",
			GENERIC = "Science takes time.",
		},

		QUAGMIRE_POND_SALT = "A little salty spring.",
		QUAGMIRE_SALT_RACK_ITEM = "For harvesting salt from the pond.",

		QUAGMIRE_SAFE =
		{
			GENERIC = "It's a safe. For keeping things safe.",
			LOCKED = "It won't open without the key.",
		},

		QUAGMIRE_KEY = "Safe bet this'll come in handy.",
		QUAGMIRE_KEY_PARK = "I'll park it in my pocket until I get to the park.",
        QUAGMIRE_PORTAL_KEY = "This looks science-y.",


		QUAGMIRE_MUSHROOMSTUMP =
		{
			GENERIC = "Are those mushrooms? I'm stumped.",
			PICKED = "I don't think it's growing back.",
		},
		QUAGMIRE_MUSHROOMS = "These are edible mushrooms.",
        QUAGMIRE_MEALINGSTONE = "The daily grind.",
		QUAGMIRE_PEBBLECRAB = "That rock's alive!",


		QUAGMIRE_RUBBLE_CARRIAGE = "On the road to nowhere.",
        QUAGMIRE_RUBBLE_CLOCK = "Someone beat the clock. Literally.",
        QUAGMIRE_RUBBLE_CATHEDRAL = "Preyed upon.",
        QUAGMIRE_RUBBLE_PUBDOOR = "No longer a-door-able.",
        QUAGMIRE_RUBBLE_ROOF = "Someone hit the roof.",
        QUAGMIRE_RUBBLE_CLOCKTOWER = "That clock's been punched.",
        QUAGMIRE_RUBBLE_BIKE = "Must have mis-spoke.",
        QUAGMIRE_RUBBLE_HOUSE =
        {
            "No one's here.",
            "Something destroyed this town.",
            "I wonder who they angered.",
        },
        QUAGMIRE_RUBBLE_CHIMNEY = "Something put a damper on that chimney.",
        QUAGMIRE_RUBBLE_CHIMNEY2 = "Something put a damper on that chimney.",
        QUAGMIRE_MERMHOUSE = "What an ugly little house.",
        QUAGMIRE_SWAMPIG_HOUSE = "It's seen better days.",
        QUAGMIRE_SWAMPIG_HOUSE_RUBBLE = "Some pig's house was ruined.",
        QUAGMIRE_SWAMPIGELDER =
        {
            GENERIC = "I guess you're in charge around here?",
            SLEEPING = "It's sleeping, for now.",
        },
        QUAGMIRE_SWAMPIG = "It's a super hairy pig.",

        QUAGMIRE_PORTAL = "Another dead end.",
        QUAGMIRE_SALTROCK = "Salt. The tastiest mineral.",
        QUAGMIRE_SALT = "It's full of salt.",
        --food--
        QUAGMIRE_FOOD_BURNT = "That one was an experiment.",
        QUAGMIRE_FOOD =
        {
        	GENERIC = "I should offer it on the Altar of Gnaw.",
            MISMATCH = "That's not what it wants.",
            MATCH = "Science says this will appease the sky God.",
            MATCH_BUT_SNACK = "It's more of a light snack, really.",
        },

        QUAGMIRE_FERN = "Probably chock full of vitamins.",
        QUAGMIRE_FOLIAGE_COOKED = "We cooked the foliage.",
        QUAGMIRE_COIN1 = "I'd like more than a penny for my thoughts.",
        QUAGMIRE_COIN2 = "A decent amount of coin.",
        QUAGMIRE_COIN3 = "Seems valuable.",
        QUAGMIRE_COIN4 = "We can use these to reopen the Gateway.",
        QUAGMIRE_GOATMILK = "Good if you don't think about where it came from.",
        QUAGMIRE_SYRUP = "Adds sweetness to the mixture.",
        QUAGMIRE_SAP_SPOILED = "Might as well toss it on the fire.",
        QUAGMIRE_SEEDPACKET = "Sow what?",

        QUAGMIRE_POT = "This pot holds more ingredients.",
        QUAGMIRE_POT_SMALL = "Let's get cooking!",
        QUAGMIRE_POT_SYRUP = "I need to sweeten this pot.",
        QUAGMIRE_POT_HANGER = "It has hang-ups.",
        QUAGMIRE_POT_HANGER_ITEM = "For suspension-based cookery.",
        QUAGMIRE_GRILL = "Now all I need is a backyard to put it in.",
        QUAGMIRE_GRILL_ITEM = "I'll have to grill someone about this.",
        QUAGMIRE_GRILL_SMALL = "Barbecurious.",
        QUAGMIRE_GRILL_SMALL_ITEM = "For grilling small meats.",
        QUAGMIRE_OVEN = "It needs ingredients to make the science work.",
        QUAGMIRE_OVEN_ITEM = "For scientifically burning things.",
        QUAGMIRE_CASSEROLEDISH = "A dish for all seasonings.",
        QUAGMIRE_CASSEROLEDISH_SMALL = "For making minuscule motleys.",
        QUAGMIRE_PLATE_SILVER = "A silver plated plate.",
        QUAGMIRE_BOWL_SILVER = "A bright bowl.",
        QUAGMIRE_CRATE = "Kitchen stuff.",

        QUAGMIRE_MERM_CART1 = "Any science in there?", --sammy's wagon
        QUAGMIRE_MERM_CART2 = "I could use some stuff.", --pipton's cart
        QUAGMIRE_PARK_ANGEL = "Take that, creature!",
        QUAGMIRE_PARK_ANGEL2 = "So lifelike.",
        QUAGMIRE_PARK_URN = "Ashes to ashes.",
        QUAGMIRE_PARK_OBELISK = "A monumental monument.",
        QUAGMIRE_PARK_GATE =
        {
            GENERIC = "Turns out a key was the key to getting in.",
            LOCKED = "Locked tight.",
        },
        QUAGMIRE_PARKSPIKE = "The scientific term is: \"Sharp pointy thing\".",
        QUAGMIRE_CRABTRAP = "A crabby trap.",
        QUAGMIRE_TRADER_MERM = "Maybe they'd be willing to trade.",
        QUAGMIRE_TRADER_MERM2 = "Maybe they'd be willing to trade.",

        QUAGMIRE_GOATMUM = "Reminds me of my old nanny.",
        QUAGMIRE_GOATKID = "This goat's much smaller.",
        QUAGMIRE_PIGEON =
        {
            DEAD = "They're dead.",
            GENERIC = "He's just winging it.",
            SLEEPING = "It's sleeping, for now.",
        },
        QUAGMIRE_LAMP_POST = "Huh. Reminds me of home.",

        QUAGMIRE_BEEFALO = "Science says it should have died by now.",
        QUAGMIRE_SLAUGHTERTOOL = "Laboratory tools for surgical butchery.",

        QUAGMIRE_SAPLING = "I can't get anything else out of that.",
        QUAGMIRE_BERRYBUSH = "Those berries are all gone.",

        QUAGMIRE_ALTAR_STATUE2 = "What are you looking at?",
        QUAGMIRE_ALTAR_QUEEN = "A monumental monument.",
        QUAGMIRE_ALTAR_BOLLARD = "As far as posts go, this one is adequate.",
        QUAGMIRE_ALTAR_IVY = "Kind of clingy.",

        QUAGMIRE_LAMP_SHORT = "Enlightening.",

        --v2 Winona
        WINONA_CATAPULT =
        {
        	GENERIC = "She's made a sort of automatic defense system.",
        	OFF = "It needs some electricity.",
        	BURNING = "It's on fire!",
        	BURNT = "Science couldn't save it.",
			SLEEP = "She's made a sort of automatic defense system.",
        },
        WINONA_SPOTLIGHT =
        {
        	GENERIC = "What an ingenious idea!",
        	OFF = "It needs some electricity.",
        	BURNING = "It's on fire!",
        	BURNT = "Science couldn't save it.",
			SLEEP = "What an ingenious idea!",
        },
        WINONA_BATTERY_LOW =
        {
        	GENERIC = "Looks science-y. How does it work?",
        	LOWPOWER = "It's getting low on power.",
        	OFF = "I could get it working, if Winona's busy.",
        	BURNING = "It's on fire!",
        	BURNT = "Science couldn't save it.",
        },
        WINONA_BATTERY_HIGH =
        {
			GENERIC = "Hey! That's not science!",
			LOWPOWER = "It'll turn off soon.",
			OFF = "Science beats magic, every time.",
			BURNING = "It's on fire!",
			BURNT = "Science couldn't save it.",
			OVERLOADED = "It's about to explode! ...Sorry, old habit from my lab days.",
        },
		--v3 Winona
		WINONA_REMOTE =
		{
			GENERIC = "I think she forgot to attach these buttons to her machine.",
			OFF = "It needs some electricity.",
			CHARGING = "I think she forgot to attach these buttons to her machine.",
			CHARGED = "I think she forgot to attach these buttons to her machine.",
		},
		WINONA_TELEBRELLA =
		{
			GENERIC = "Winona's been brainstorming.",
            MISSINGSKILL = "only_used_by_winona",
			OFF = "It needs some electricity.",
			CHARGING = "Winona's been brainstorming.",
			CHARGED = "Winona's been brainstorming.",
		},
		WINONA_TELEPORT_PAD_ITEM =
		{
			GENERIC = "It uses displacement theory - things go from displace to datplace.",
            MISSINGSKILL = "only_used_by_winona",
			OFF = "It needs some electricity.",
			BURNING = "It's on fire!",
			BURNT = "Science couldn't save it.",
		},
		WINONA_STORAGE_ROBOT =
		{
			GENERIC = "Aren't you the cutest little bucket of bolts?",
			OFF = "Taking a break? Winona must be going easy on you.",
			SLEEP = "Aren't you the cutest little bucket of bolts?",
			CHARGING = "Taking a break? Winona must be going easy on you.",
			CHARGED = "Taking a break? Winona must be going easy on you.",
		},
		INSPECTACLESBOX = "only_used_by_winona",
		INSPECTACLESBOX2 = "only_used_by_winona",
		INSPECTACLESHAT = 
        {
            GENERIC = "Winona always struck me as someone with a vision for the future.",
            MISSINGSKILL = "only_used_by_winona",
        },
		ROSEGLASSESHAT =
        {
            GENERIC = "They don't seem like Winona's usual style.",
            MISSINGSKILL = "only_used_by_winona",
        },
		CHARLIERESIDUE = "only_used_by_winona",
		CHARLIEROSE = "only_used_by_winona",
        WINONA_MACHINEPARTS_1 = "only_used_by_winona",
        WINONA_MACHINEPARTS_2 = "only_used_by_winona",
		WINONA_RECIPESCANNER = "only_used_by_winona",
		WINONA_HOLOTELEPAD = "only_used_by_winona",
		WINONA_HOLOTELEBRELLA = "only_used_by_winona",

        --Wormwood
        COMPOSTWRAP = "Wormwood offered me a bite, but I respectfully declined.",
        ARMOR_BRAMBLE = "The best offense is a good defense.",
        TRAP_BRAMBLE = "It'd really poke whoever stepped on it.",

        BOATFRAGMENT03 = "Not much left of it.",
        BOATFRAGMENT04 = "Not much left of it.",
        BOATFRAGMENT05 = "Not much left of it.",
		BOAT_LEAK = "I should patch that up before we sink.",
        MAST = "Avast! A mast!",
        SEASTACK = "It's a rock.",
        FISHINGNET = "Nothing but net.", --unimplemented
        ANTCHOVIES = "Yeesh. Can I toss it back?", --unimplemented
        STEERINGWHEEL = "I could have been a sailor in another life.",
        ANCHOR = "I wouldn't want my boat to float away.",
        BOATPATCH = "Just in case of disaster.",
        DRIFTWOOD_TREE =
        {
            BURNING = "That driftwood's burning!",
            BURNT = "Doesn't look very useful anymore.",
            CHOPPED = "There might still be something worth digging up.",
            GENERIC = "A dead tree that washed up on shore.",
        },

        DRIFTWOOD_LOG = "It floats on water.",

        MOON_TREE =
        {
            BURNING = "The tree is burning!",
            BURNT = "The tree burned down.",
            CHOPPED = "That was a pretty thick tree.",
            GENERIC = "I didn't know trees grew on the moon.",
        },
		MOON_TREE_BLOSSOM = "It fell from the moon tree.",

        MOONBUTTERFLY =
        {
        	GENERIC = "My vast scientific knowledge tells me it's... a moon butterfly.",
        	HELD = "I've got you now.",
        },
		MOONBUTTERFLYWINGS = "We're really winging it now.",
        MOONBUTTERFLY_SAPLING = "A moth turned into a tree? Lunacy!",
        ROCK_AVOCADO_FRUIT = "I'd shatter my teeth on that.",
        ROCK_AVOCADO_FRUIT_RIPE = "Uncooked stone fruit is the pits.",
        ROCK_AVOCADO_FRUIT_RIPE_COOKED = "It's actually soft enough to eat now.",
        ROCK_AVOCADO_FRUIT_SPROUT = "It's growing.",
        ROCK_AVOCADO_BUSH =
        {
        	BARREN = "Its fruit growing days are over.",
			WITHERED = "It's pretty hot out.",
			GENERIC = "It's a bush... from the moon!",
			PICKED = "It'll take awhile to grow more fruit.",
			DISEASED = "It looks pretty sick.", --unimplemented
            DISEASING = "Err, something's not right.", --unimplemented
			BURNING = "It's burning!",
		},
        DEAD_SEA_BONES = "That's what they get for coming up on land.",
        HOTSPRING =
        {
        	GENERIC = "If only I could soak my weary bones.",
        	BOMBED = "Just a simple chemical reaction.",
        	GLASS = "Water turns to glass under the moon. That's just science.",
			EMPTY = "I'll just have to wait for it to fill up again.",
        },
        MOONGLASS = "It's very sharp.",
        MOONGLASS_CHARGED = "I should put this to scientific use before the energy fades!",
        MOONGLASS_ROCK = "I can practically see my reflection in it.",
        BATHBOMB = "It's just textbook chemistry.",
        TRAP_STARFISH =
        {
            GENERIC = "Aw, what a cute little starfish!",
            CLOSED = "It tried to chomp me!",
        },
        DUG_TRAP_STARFISH = "It's not fooling anyone now.",
        SPIDER_MOON =
        {
        	GENERIC = "Oh good. The moon mutated it.",
        	SLEEPING = "Thank science, it stopped moving.",
        	DEAD = "Is it really dead?",
        },
        MOONSPIDERDEN = "That's not a normal spider den.",
		FRUITDRAGON =
		{
			GENERIC = "It's cute, but it's not ripe yet.",
			RIPE = "I think it's ripe now.",
			SLEEPING = "It's snoozing.",
		},
        PUFFIN =
        {
            GENERIC = "I've never seen a live puffin before!",
            HELD = "Catching one ain't puffin to brag about.",
            SLEEPING = "Peacefully huffin' and puffin'.",
        },

		MOONGLASSAXE = "I've made it extra effective.",
		GLASSCUTTER = "I'm not really cut out for fighting.",

        ICEBERG =
        {
            GENERIC = "Let's steer clear of that.", --unimplemented
            MELTED = "It's completely melted.", --unimplemented
        },
        ICEBERG_MELTED = "It's completely melted.", --unimplemented

        MINIFLARE = "I can light it to let everyone know I'm here.",
        MEGAFLARE = "It will let everything know I'm here. Everything.",

		MOON_FISSURE =
		{
			GENERIC = "My brain pulses with peace and terror.",
			NOLIGHT = "The cracks in this place are starting to show.",
		},
        MOON_ALTAR =
        {
            MOON_ALTAR_WIP = "It wants to be finished.",
            GENERIC = "Hm? What did you say?",
        },

        MOON_ALTAR_IDOL = "I feel compelled to carry it somewhere.",
        MOON_ALTAR_GLASS = "It doesn't want to be on the ground.",
        MOON_ALTAR_SEED = "It wants me to give it a home.",

        MOON_ALTAR_ROCK_IDOL = "There's something trapped inside.",
        MOON_ALTAR_ROCK_GLASS = "There's something trapped inside.",
        MOON_ALTAR_ROCK_SEED = "There's something trapped inside.",

        MOON_ALTAR_CROWN = "I fished it up, now to find a fissure!",
        MOON_ALTAR_COSMIC = "It feels like it's waiting for something.",

        MOON_ALTAR_ASTRAL = "It seems to be part of a larger mechanism.",
        MOON_ALTAR_ICON = "I think I know just where you belong.",
        MOON_ALTAR_WARD = "It wants to be with the others.",

        SEAFARING_PROTOTYPER =
        {
            GENERIC = "I think tanks are in order.",
            BURNT = "The science has been lost to sea.",
        },
        BOAT_ITEM = "It would be nice to do some experiments on the water.",
        BOAT_GRASS_ITEM = "It's technically a boat.",
        STEERINGWHEEL_ITEM = "That's going to be the steering wheel.",
        ANCHOR_ITEM = "Now I can build an anchor.",
        MAST_ITEM = "Now I can build a mast.",
        MUTATEDHOUND =
        {
        	DEAD = "Now I can breathe easy.",
        	GENERIC = "Science save us!",
        	SLEEPING = "I have a very strong desire to run.",
        },

        MUTATED_PENGUIN =
        {
			DEAD = "That's the end of that.",
			GENERIC = "That thing's terrifying!",
			SLEEPING = "Thank goodness. It's sleeping.",
		},
        CARRAT =
        {
        	DEAD = "That's the end of that.",
        	GENERIC = "Are carrots supposed to have legs?",
        	HELD = "You're kind of ugly up close.",
        	SLEEPING = "It's almost cute.",
        },

		BULLKELP_PLANT =
        {
            GENERIC = "Welp. It's kelp.",
            PICKED = "I just couldn't kelp myself.",
        },
		BULLKELP_ROOT = "I can plant it in deep water.",
        KELPHAT = "Sometimes you have to feel worse to feel better.",
		KELP = "It gets my pockets all wet and gross.",
		KELP_COOKED = "It's closer to a liquid than a solid.",
		KELP_DRIED = "The sodium content's kinda high.",

		GESTALT = "They're promising me... knowledge.",
        GESTALT_GUARD = "They're promising me... a good smack if I get too close.",

		COOKIECUTTER = "I don't like the way it's looking at my boat...",
		COOKIECUTTERSHELL = "A shell of its former self.",
		COOKIECUTTERHAT = "At least my hair will stay dry.",
		SALTSTACK =
		{
			GENERIC = "Are those natural formations?",
			MINED_OUT = "It's mined... it's all mined!",
			GROWING = "I guess it just grows like that.",
		},
		SALTROCK = "Science compels me to lick it.",
		SALTBOX = "Just the cure for spoiling food!",

		TACKLESTATION = "Time to tackle my reel problems.",
		TACKLESKETCH = "A picture of some fishing tackle. I bet I could make this...",

        MALBATROSS = "A fowl beast indeed!",
        MALBATROSS_FEATHER = "Plucked from a fine feathered fiend.",
        MALBATROSS_BEAK = "Smells fishy.",
        MAST_MALBATROSS_ITEM = "It's lighter than it looks.",
        MAST_MALBATROSS = "Spread my wings and sail away!",
		MALBATROSS_FEATHERED_WEAVE = "I'm making a quill-t!",

        GNARWAIL =
        {
            GENERIC = "My, what a big horn you have.",
            BROKENHORN = "Got your nose!",
            FOLLOWER = "This is all whale and good.",
            BROKENHORN_FOLLOWER = "That's what happens when you nose around!",
        },
        GNARWAIL_HORN = "Gnarly!",

        WALKINGPLANK = "Couldn't we have just made a lifeboat?",
        WALKINGPLANK_GRASS = "Couldn't we have just made a lifeboat?",
        OAR = "Manual ship acceleration.",
		OAR_DRIFTWOOD = "Manual ship acceleration.",

		OCEANFISHINGROD = "Now this is the reel deal!",
		OCEANFISHINGBOBBER_NONE = "A bobber might improve its accuracy.",
        OCEANFISHINGBOBBER_BALL = "The fish will have a ball with this.",
        OCEANFISHINGBOBBER_OVAL = "Those fish won't give me the slip this time!",
		OCEANFISHINGBOBBER_CROW = "I'd rather eat fish than crow.",
		OCEANFISHINGBOBBER_ROBIN = "Hopefully it won't attract any red herrings.",
		OCEANFISHINGBOBBER_ROBIN_WINTER = "The snowbird quill helps me stay frosty.",
		OCEANFISHINGBOBBER_CANARY = "Say y'ello to my little friend!",
		OCEANFISHINGBOBBER_GOOSE = "You're going down, fish!",
		OCEANFISHINGBOBBER_MALBATROSS = "Where there's a quill, there's a way.",

		OCEANFISHINGLURE_SPINNER_RED = "Some fish might find this a-luring!",
		OCEANFISHINGLURE_SPINNER_GREEN = "Some fish might find this a-luring!",
		OCEANFISHINGLURE_SPINNER_BLUE = "Some fish might find this a-luring!",
		OCEANFISHINGLURE_SPOON_RED = "Some smaller fish might find this a-luring!",
		OCEANFISHINGLURE_SPOON_GREEN = "Some smaller fish might find this a-luring!",
		OCEANFISHINGLURE_SPOON_BLUE = "Some smaller fish might find this a-luring!",
		OCEANFISHINGLURE_HERMIT_RAIN = "Soaking myself might help me think like a fish...",
		OCEANFISHINGLURE_HERMIT_SNOW = "The fish won't snow what hit them!",
		OCEANFISHINGLURE_HERMIT_DROWSY = "My brain is protected by a thick layer of hard science!",
		OCEANFISHINGLURE_HERMIT_HEAVY = "This feels a bit heavy handed.",

		OCEANFISH_SMALL_1 = "Looks like the runt of its school.",
		OCEANFISH_SMALL_2 = "I won't win any bragging rights with this one.",
		OCEANFISH_SMALL_3 = "It's a bit on the small side.",
		OCEANFISH_SMALL_4 = "A fish this size won't tide me over for long.",
		OCEANFISH_SMALL_5 = "I can't wait to pop it in my mouth.",
		OCEANFISH_SMALL_6 = "You have to sea it to beleaf it.",
		OCEANFISH_SMALL_7 = "I finally caught this bloomin' fish!",
		OCEANFISH_SMALL_8 = "It's a scorcher!",
        OCEANFISH_SMALL_9 = "Just spit-balling, but I might have a use for you...",

		OCEANFISH_MEDIUM_1 = "I certainly hope it tastes better than it looks.",
		OCEANFISH_MEDIUM_2 = "I went to a lot of treble to catch it.",
		OCEANFISH_MEDIUM_3 = "I wasn't lion about my aptitude for fishing!",
		OCEANFISH_MEDIUM_4 = "I'm sure this won't bring me any bad luck.",
		OCEANFISH_MEDIUM_5 = "This one seems kind of corny.",
		OCEANFISH_MEDIUM_6 = "Now that's the real McKoi!",
		OCEANFISH_MEDIUM_7 = "Now that's the real McKoi!",
		OCEANFISH_MEDIUM_8 = "Ice bream, youse bream.",
        OCEANFISH_MEDIUM_9 = "That's the sweet smell of a successful fishing trip.",

		PONDFISH = "Now I shall eat for a day.",
		PONDEEL = "This will make a delicious meal.",

        FISHMEAT = "A chunk of fish meat.",
        FISHMEAT_COOKED = "Grilled to perfection.",
        FISHMEAT_SMALL = "A small bit of fish.",
        FISHMEAT_SMALL_COOKED = "A small bit of cooked fish.",
		SPOILED_FISH =
        {
            GENERIC = "I'm not terribly curious about the smell.",
            CAN_PROCESS = "only_used_by_wx78",
        },

		FISH_BOX = "They're stuffed in there like sardines!",
        POCKET_SCALE = "A scaled-down weighing device.",

		TACKLECONTAINER = "This extra storage space has me hooked!",
		SUPERTACKLECONTAINER = "I had to shell out quite a bit to get this.",

		TROPHYSCALE_FISH =
		{
			GENERIC = "I wonder how my catch of the day will measure up!",
			HAS_ITEM = "Weight: {weight}\nCaught by: {owner}",
			HAS_ITEM_HEAVY = "Weight: {weight}\nCaught by: {owner}\nWhat a catch!",
			BURNING = "On a scale of 1 to on fire... that's pretty on fire.",
			BURNT = "All my bragging rights, gone up in flames!",
			OWNER = "Not to throw my weight around, buuut...\nWeight: {weight}\nCaught by: {owner}",
			OWNER_HEAVY = "Weight: {weight}\nCaught by: {owner}\nIt's the one that DIDN'T get away!",
		},

		OCEANFISHABLEFLOTSAM = "Just some muddy grass.",

		CALIFORNIAROLL = "But I don't have chopsticks.",
		SEAFOODGUMBO = "It's a jumbo seafood gumbo.",
		SURFNTURF = "It's perf!",

        WOBSTER_SHELLER = "What a wascally Wobster.",
        WOBSTER_DEN = "It's a rock with Wobsters in it.",
        WOBSTER_SHELLER_DEAD = "You should cook up nicely.",
        WOBSTER_SHELLER_DEAD_COOKED = "I can't wait to eat you.",

        LOBSTERBISQUE = "Could use more salt, but that's none of my bisque-ness.",
        LOBSTERDINNER = "If I eat it in the morning is it still dinner?",

        WOBSTER_MOONGLASS = "What a wascally Lunar Wobster.",
        MOONGLASS_WOBSTER_DEN = "It's a chunk of moonglass with Lunar Wobsters in it.",

		TRIDENT = "This is going to be a blast!",

		WINCH =
		{
			GENERIC = "It'll do in a pinch.",
			RETRIEVING_ITEM = "I'll let it do the heavy lifting.",
			HOLDING_ITEM = "What do we have here?",
		},

        HERMITHOUSE = {
            GENERIC = "It's just an empty shell of a house.",
            BUILTUP = "It just needed a little love.",
        },

        SHELL_CLUSTER = "I bet there's some nice shells in there.",
        --
		SINGINGSHELL_OCTAVE3 =
		{
			GENERIC = "It's a bit more toned down.",
		},
		SINGINGSHELL_OCTAVE4 =
		{
			GENERIC = "Is that what the ocean sounds like?",
		},
		SINGINGSHELL_OCTAVE5 =
		{
			GENERIC = "It's ready for the high C's.",
        },

        CHUM = "It's a fish meal!",

        SUNKENCHEST =
        {
            GENERIC = "The real treasure is the treasure we found along the way.",
            LOCKED = "It's clammed right up!",
        },

        HERMIT_BUNDLE = "She shore shells out a lot of these.",
        HERMIT_BUNDLE_SHELLS = "She DOES sell sea shells!",

        RESKIN_TOOL = "I like the dust! It feels scholarly!",
        MOON_FISSURE_PLUGGED = "It's not very scientific... but pretty effective.",


		----------------------- ROT STRINGS GO ABOVE HERE ------------------

		-- Walter
        WOBYBIG =
        {
            "What in the name of science have you been feeding her?",
            "What in the name of science have you been feeding her?",
        },
        WOBYSMALL =
        {
            "It's a scientific fact that petting a good dog will improve your day.",
            "It's a scientific fact that petting a good dog will improve your day.",
        },
		WALTERHAT = "I was never exactly \"outdoorsy\" in my youth.",
		SLINGSHOT =
		{
			GENERIC = "The bane of windows everywhere.",
			NOT_MINE = "only_used_by_walter",
		},
		SLINGSHOTAMMO_ROCK = "Shots to be slinged.",
		SLINGSHOTAMMO_MARBLE = "Shots to be slinged.",
		SLINGSHOTAMMO_THULECITE = "Shots to be slinged.",
        SLINGSHOTAMMO_GOLD = "Shots to be slinged.",
		SLINGSHOTAMMO_HONEY = "Shots to be slinged.",
        SLINGSHOTAMMO_SLOW = "Shots to be slinged.",
        SLINGSHOTAMMO_FREEZE = "Shots to be slinged.",
		SLINGSHOTAMMO_POOP = "Poop projectiles.",
		SLINGSHOTAMMO_STINGER = "Shots to be stinged?",
		SLINGSHOTAMMO_MOONGLASS = "Shots to be slinged... slung?",
		SLINGSHOTAMMO_GELBLOB = "Shots to be slinged.",
		SLINGSHOTAMMO_SCRAPFEATHER = "Shots to be slinged.",
        SLINGSHOTAMMO_DREADSTONE = "Shots to be slinged.",
        SLINGSHOTAMMO_GUNPOWDER = "Shots to be slinged.",
        SLINGSHOTAMMO_LUNARPLANTHUSK = "Shots to be slinged.",
        SLINGSHOTAMMO_PUREBRILLIANCE = "Shots to be slinged.",
        SLINGSHOTAMMO_HORRORFUEL = "Shots to be slinged.",
        PORTABLETENT = "I feel like I haven't had a proper night's sleep in ages!",
        PORTABLETENT_ITEM = "This requires some a-tent-tion.",

        -- Wigfrid
        BATTLESONG_DURABILITY = "Theater makes me fidgety.",
        BATTLESONG_HEALTHGAIN = "Theater makes me fidgety.",
        BATTLESONG_SANITYGAIN = "Theater makes me fidgety.",
        BATTLESONG_SANITYAURA = "Theater makes me fidgety.",
        BATTLESONG_FIRERESISTANCE = "I once burned my vest before seeing a play. I call that dramatic ironing.",
        BATTLESONG_INSTANT_TAUNT = "I'm afraid I'm not a licensed poetic.",
        BATTLESONG_INSTANT_PANIC = "I'm afraid I'm not a licensed poetic.",

        -- Webber
        MUTATOR_WARRIOR = "Oh wow, that looks um... delicious, Webber!",
        MUTATOR_DROPPER = "Ah, I... just ate! Why don't you give it to one of your spider friends?",
        MUTATOR_HIDER = "Oh wow, that looks um... delicious, Webber!",
        MUTATOR_SPITTER = "Ah, I... just ate! Why don't you give it to one of your spider friends?",
        MUTATOR_MOON = "Oh wow, that looks um... delicious, Webber!",
        MUTATOR_HEALER = "Ah, I... just ate! Why don't you give it to one of your spider friends?",
        SPIDER_WHISTLE = "I don't want to call any spiders over to me!",
        SPIDERDEN_BEDAZZLER = "It looks like someone's been getting crafty.",
        SPIDER_HEALER = "Oh wonderful. Now the spiders can heal themselves.",
        SPIDER_REPELLENT = "If only science could make it work for me.",
        SPIDER_HEALER_ITEM = "If I see any spiders around I'll be sure to give it to them. Maybe.",

		-- Wendy
		GHOSTLYELIXIR_SLOWREGEN = "Ah yes. Very science-y.",
		GHOSTLYELIXIR_FASTREGEN = "Ah yes. Very science-y.",
		GHOSTLYELIXIR_SHIELD = "Ah yes. Very science-y.",
		GHOSTLYELIXIR_ATTACK = "Ah yes. Very science-y.",
		GHOSTLYELIXIR_SPEED = "Ah yes. Very science-y.",
		GHOSTLYELIXIR_RETALIATION = "Ah yes. Very science-y.",
        GHOSTLYELIXIR_REVIVE = "Ah yes. Very science-y.",
		SISTURN =
		{
			GENERIC = "Some flowers would liven it up a bit.",
			SOME_FLOWERS = "A few more flowers should do the trick.",
			LOTS_OF_FLOWERS = "What a brilliant boo-quet!",
            LOTS_OF_FLOWERS_EVIL = "It gives me a bad feeling.",
            LOTS_OF_FLOWERS_BLOSSOM = "What an eerie sound.",   
		},

        --Wortox
        WORTOX_SOUL = "only_used_by_wortox", --only wortox can inspect souls
        --WORTOX_DECOY is not needed because it uses the default WORTOX inspection.
        WORTOX_NABBAG = "He's a chip off the ol' Krampus.",
        WORTOX_REVIVER = "I can guess what that's fur.",
        WORTOX_SOULJAR = "It's rather jarring if you think about it.",

        PORTABLECOOKPOT_ITEM =
        {
            GENERIC = "Now we're cookin'!",
            DONE = "Now we're done cookin'!",

			COOKING_LONG = "That meal is going to take a while.",
			COOKING_SHORT = "It'll be ready in no-time!",
			EMPTY = "I bet there's nothing in there.",
        },

        PORTABLEBLENDER_ITEM = "It mixes all the food.",
        PORTABLESPICER_ITEM =
        {
            GENERIC = "This will spice things up.",
            DONE = "Should make things a little tastier.",
        },
        SPICEPACK = "A breakthrough in culinary science!",
        SPICE_GARLIC = "A powerfully potent powder.",
        SPICE_SUGAR = "Sweet! It's sweet!",
        SPICE_CHILI = "A flagon of fiery fluid.",
        SPICE_SALT = "A little sodium's good for the heart.",
        MONSTERTARTARE = "There's got to be something else to eat around here.",
        FRESHFRUITCREPES = "Sugary fruit! Part of a balanced breakfast.",
        FROGFISHBOWL = "Is that just... frogs stuffed inside a fish?",
        POTATOTORNADO = "Potato, scientifically infused with the power of a tornado!",
        DRAGONCHILISALAD = "I hope I can handle the spice level.",
        GLOWBERRYMOUSSE = "Warly sure can cook.",
        VOLTGOATJELLY = "It's shockingly delicious.",
        NIGHTMAREPIE = "It's a little spooky.",
        BONESOUP = "No bones about it, Warly can cook.",
        MASHEDPOTATOES = "I've heard cooking is basically chemistry. I should try it.",
        POTATOSOUFFLE = "I forgot what good food tasted like.",
        MOQUECA = "He's as talented a chef as I am a scientist.",
        GAZPACHO = "How in science does it taste so good?",
        ASPARAGUSSOUP = "Smells like it tastes.",
        VEGSTINGER = "Can you use the celery as a straw?",
        BANANAPOP = "No, not brain freeze! I need that for science!",
        CEVICHE = "Can I get a bigger bowl? This one looks a little shrimpy.",
        SALSA = "So... hot...!",
        PEPPERPOPPER = "What a mouthful!",

        TURNIP = "It's a raw turnip.",
        TURNIP_COOKED = "Cooking is science in practice.",
        TURNIP_SEEDS = "A handful of odd seeds.",

        GARLIC = "The number one breath enhancer.",
        GARLIC_COOKED = "Perfectly browned.",
        GARLIC_SEEDS = "A handful of odd seeds.",

        ONION = "Looks crunchy.",
        ONION_COOKED = "A successful chemical reaction.",
        ONION_SEEDS = "A handful of odd seeds.",

        POTATO = "The apples of the earth.",
        POTATO_COOKED = "A successful temperature experiment.",
        POTATO_SEEDS = "A handful of odd seeds.",

        TOMATO = "It's red because it's full of science.",
        TOMATO_COOKED = "Cooking's easy if you understand chemistry.",
        TOMATO_SEEDS = "A handful of odd seeds.",

        ASPARAGUS = "A vegetable.",
        ASPARAGUS_COOKED = "Science says it's good for me.",
        ASPARAGUS_SEEDS = "It's some seeds.",

        PEPPER = "Nice and spicy.",
        PEPPER_COOKED = "It was already hot to begin with.",
        PEPPER_SEEDS = "A handful of seeds.",

        WEREITEM_BEAVER = "I guess science works differently up North.",
        WEREITEM_GOOSE = "That thing's giving ME goosebumps!",
        WEREITEM_MOOSE = "A perfectly normal cursed moose thing.",

        MERMHAT = "Finally, I can show my face in public.",        
        MERMTHRONE =
        {
            GENERIC = "Looks fit for a swamp king!",
            BURNT = "There was something fishy about that throne anyway.",
        },
        MOSQUITOMUSK = "Those suckers will never get me!",
        MOSQUITOBOMB = "I'm just itching to throw it.",
        MOSQUITOFERTILIZER = "Apparently plants like it.",
        MOSQUITOMERMSALVE = "It's the latest buzz among the merms.",

        MERMTHRONE_CONSTRUCTION =
        {
            GENERIC = "Just what is she planning?",
            BURNT = "I suppose we'll never know what it was for now.",
        },
        MERMHOUSE_CRAFTED =
        {
            GENERIC = "It's actually kind of cute.",
            BURNT = "Ugh, the smell!",
        },

        MERMWATCHTOWER_REGULAR = "They seem happy to have found a king.",
        MERMWATCHTOWER_NOKING = "A royal guard with no Royal to guard.",
        MERMKING = "Your Majesty!",
        MERMGUARD = "I feel very guarded around these guys...",
        MERM_PRINCE = "They operate on a first-come, first-sovereigned basis.",

        SQUID = "I have an inkling they'll come in handy.",

		GHOSTFLOWER = "My scientific brain refuses to perceive it.",
        SMALLGHOST = "Aww, does someone have a little boo-boo?",

        CRABKING =
        {
            GENERIC = "Yikes! A little too crabby for me.",
            INERT = "That castle needs a little decoration.",
        },
		CRABKING_CLAW = "That's claws for alarm!",

		MESSAGEBOTTLE = "I wonder if it's for me!",
		MESSAGEBOTTLEEMPTY = "It's full of nothing.",

        MEATRACK_HERMIT =
        {
            DONE = "Jerky time!",
            DRYING = "Meat takes a while to dry.",
            DRYINGINRAIN = "Meat takes even longer to dry in rain.",
            GENERIC = "Those look like they could use some meat.",
            BURNT = "The rack got dried.",
            DONE_NOTMEAT = "In laboratory terms, we would call that \"dry\".",
            DRYING_NOTMEAT = "Drying things is not an exact science.",
            DRYINGINRAIN_NOTMEAT = "Rain, rain, go away. Be wet again another day.",
        },
        BEEBOX_HERMIT =
        {
            READY = "It's full of honey.",
            FULLHONEY = "It's full of honey.",
            GENERIC = "I'm sure there's a little sweetness to be found inside.",
            NOHONEY = "It's empty.",
            SOMEHONEY = "Need to wait a bit.",
            BURNT = "How did it get burned?!!",
        },

        HERMITCRAB = "Living by yourshellf must get abalonely.",

        HERMIT_PEARL = "I'll take good care of it.",
        HERMIT_CRACKED_PEARL = "I... didn't take good care of it.",

        -- DSEAS
        WATERPLANT = "As long as we don't take their barnacles, they'll stay our buds.",
        WATERPLANT_BOMB = "We're under seedge!",
        WATERPLANT_BABY = "This one's just a sprout.",
        WATERPLANT_PLANTER = "They seem to grow best on oceanic rocks.",

        SHARK = "We may need a bigger boat...",

        MASTUPGRADE_LAMP_ITEM = "I'm full of bright ideas.",
        MASTUPGRADE_LIGHTNINGROD_ITEM = "I've harnessed the power of electricity over land and sea!",

        WATERPUMP = "It puts out fires very a-fish-iently.",

        BARNACLE = "They don't look like knuckles to me.",
        BARNACLE_COOKED = "I'm told it's quite a delicacy.",

        BARNACLEPITA = "Barnacles taste better when you can't see them.",
        BARNACLESUSHI = "I still seem to have misplaced my chopsticks.",
        BARNACLINGUINE = "Pass the pasta!",
        BARNACLESTUFFEDFISHHEAD = "I'm just hungry enough to consider it...",

        LEAFLOAF = "Mystery leaf meat.",
        LEAFYMEATBURGER = "Vegetarian, but not cruelty-free.",
        LEAFYMEATSOUFFLE = "Has science gone too far?",
        MEATYSALAD = "Strangely filling, for a salad.",

        -- GROTTO

		MOLEBAT = "A regular Noseferatu.",
        MOLEBATHILL = "I wonder what might be stuck in that rat's nest.",

        BATNOSE = "Who knows whose nose this is?",
        BATNOSE_COOKED = "It came out smelling like a nose.",
        BATNOSEHAT = "For hands-free dairy drinking.",

        MUSHGNOME = "It might be aggressive, but only sporeradically.",

        SPORE_MOON = "I'll keep as mushroom between me and those spores as I can.",

        MOON_CAP = "It doesn't look particularly appetizing.",
        MOON_CAP_COOKED = "The things I do in the name of science...",

        MUSHTREE_MOON = "This mushroom tree is clearly stranger than the rest.",

        LIGHTFLIER = "How strange, carrying one makes my pocket feel lighter!",

        GROTTO_POOL_BIG = "The moon water makes the glass grow. That's just science.",
        GROTTO_POOL_SMALL = "The moon water makes the glass grow. That's just science.",

        DUSTMOTH = "Tidy little guys, aren't they?",

        DUSTMOTHDEN = "They're snug as bugs in there.",

        ARCHIVE_LOCKBOX = "Now how do I get the knowledge out?",
        ARCHIVE_CENTIPEDE = "You won't centimpede my progress!",
        ARCHIVE_CENTIPEDE_HUSK = "A pile of old spare parts.",

        ARCHIVE_COOKPOT =
        {
            COOKING_LONG = "This is going to take a while.",
            COOKING_SHORT = "It's almost done!",
            DONE = "Mmmmm! It's ready to eat!",
            EMPTY = "Let's dust off this old crockery, shall we?",
            BURNT = "The pot got cooked.",
        },

        ARCHIVE_MOON_STATUE = "These magnificent moon statues have me waxing poetic.",
        ARCHIVE_RUNE_STATUE =
        {
            LINE_1 = "So much knowledge, if only I could read it!",
            LINE_2 = "These markings look different from the ones in the rest of the ruins.",
            LINE_3 = "So much knowledge, if only I could read it!",
            LINE_4 = "These markings look different from the ones in the rest of the ruins.",
            LINE_5 = "So much knowledge, if only I could read it!",
        },
		VAULT_RUNE = "I can't read that.",
		VAULT_STATUE =
		{
			LORE1 = "Looks like he met a dark end...",
			LORE2 = "This really bugs me.",
			LORE3 = "They make a pointed argument.",
            --
            LORE1_STALKER = "I can see how that might be upsetting to you.", -- when the stalker/king is with you, different inspect for the king statue!
		},

        ARCHIVE_RESONATOR = {
            GENERIC = "Why use a map when you could use a mind-bogglingly complex piece of machinery?",
            IDLE = "It seems to have found everything worth finding.",
        },

        ARCHIVE_RESONATOR_ITEM = "Aha! I used the secret knowledge to build a device! Why does this feel familiar...",

        ARCHIVE_LOCKBOX_DISPENCER = {
          POWEROFF = "If only there was a way to get it working again...",
          GENERIC =  "I have the strongest urge to stand around it and talk about nothing in particular.",
        },

        ARCHIVE_SECURITY_DESK = {
            POWEROFF = "Whatever it did, it's not doing it anymore.",
            GENERIC = "It looks inviting.",
        },

        ARCHIVE_SECURITY_PULSE = "Where are you going? Someplace interesting?",

        ARCHIVE_SWITCH = {
            VALID = "Those gems seem to power it... through entirely scientific means, I'm sure.",
            GEMS = "The socket is empty.",
        },

        ARCHIVE_PORTAL = {
            POWEROFF = "Dead as a dead doornail.",
            GENERIC = "Strange, the power is on but this isn't.",
        },

        WALL_STONE_2 = "That's a nice wall.",
        WALL_RUINS_2 = "An ancient piece of wall.",

        REFINED_DUST = "Ah-CHOO!",
        DUSTMERINGUE = "Who or what would eat this?",

        SHROOMCAKE = "It lives up to its name.",
        SHROOMBAIT = "It smells like dreams.",

        NIGHTMAREGROWTH = "Those crystals might be cause for some concern.",

        TURFCRAFTINGSTATION = "A true scientist is always breaking new ground!",

        MOON_ALTAR_LINK = "It must be building up to something.",

        -- FARMING
        COMPOSTINGBIN =
        {
            GENERIC = "I can barrel-y stand the smell.",
            WET = "That looks too soggy.",
            DRY = "Hm... too dry.",
            BALANCED = "Just right!",
            BURNT = "I didn't think it could smell any worse...",
        },
        COMPOST = "Food for plants, and not much else.",
        SOIL_AMENDER =
		{
			GENERIC = "Now we wait for science to do its work.",
			STALE = "It's creating what we scientists call a chemical reaction!",
			SPOILED = "That stomach-churning smell means it's working!",
		},

		SOIL_AMENDER_FERMENTED = "That's some strong science!",

        WATERINGCAN =
        {
            GENERIC = "I can water the plants with this.",
            EMPTY = "Maybe there's a pond around here somewhere...",
        },
        PREMIUMWATERINGCAN =
        {
            GENERIC = "It's been improved with science... and bird parts!",
            EMPTY = "It won't do me much good without water.",
        },

		FARM_PLOW = "A convenient plot device.",
		FARM_PLOW_ITEM = "I'd better find a good spot for my garden before I use it.",
		FARM_HOE = "I have to make the ground more comfortable for the seeds.",
		GOLDEN_FARM_HOE = "Do I really need something this fancy to move dirt around?",
		NUTRIENTSGOGGLESHAT = "This will help me see all the science hiding in the dirt.",
		PLANTREGISTRYHAT = "To understand the plant, you must wear the plant.",

        FARM_SOIL_DEBRIS = "It's making a mess of my garden.",

		FIRENETTLES = "If you can't stand the heat, stay out of the garden.",
		FORGETMELOTS = "Hm. I can't remember what I was going to say about those.",
		SWEETTEA = "A nice cup of tea to forget all my problems.",
		TILLWEED = "Out of my garden, you!",
		TILLWEEDSALVE = "My salve-ation.",
        WEED_IVY = "Hey, you're not a vegetable!",
        IVY_SNARE = "Now that's just rude.",

		TROPHYSCALE_OVERSIZEDVEGGIES =
		{
			GENERIC = "I can scientifically measure my harvest's heftiness.",
			HAS_ITEM = "Weight: {weight}\nHarvested on day: {day}\nNot bad.",
			HAS_ITEM_HEAVY = "Weight: {weight}\nHarvested on day: {day}\nWho knew they grew that big?",
            HAS_ITEM_LIGHT = "It's so average the scale isn't even bothering to tell me its weight.",
			BURNING = "Mmm, what's cooking?",
			BURNT = "I suppose that wasn't the best way to cook it.",
        },

        CARROT_OVERSIZED = "That's one big bunch of carrots!",
        CORN_OVERSIZED = "What a big ear you have!",
        PUMPKIN_OVERSIZED = "A rather pumped up pumpkin.",
        EGGPLANT_OVERSIZED = "I still don't see any resemblance to an egg.",
        DURIAN_OVERSIZED = "I'm sure it'll make an even bigger stink.",
        POMEGRANATE_OVERSIZED = "That might be the biggest pomegranate I've ever seen.",
        DRAGONFRUIT_OVERSIZED = "I half expect it to sprout wings.",
        WATERMELON_OVERSIZED = "A big, juicy watermelon.",
        TOMATO_OVERSIZED = "A tomato of incredible proportions.",
        POTATO_OVERSIZED = "That's a tater lot.",
        ASPARAGUS_OVERSIZED = "I guess we'll be eating asparagus for a while...",
        ONION_OVERSIZED = "They grow up so fast! It's... it's bringing a tear to my eye.",
        GARLIC_OVERSIZED = "A gargantuan garlic!",
        PEPPER_OVERSIZED = "A pepper of rather unusual size.",

        VEGGIE_OVERSIZED_ROTTEN = "What rotten luck.",

		FARM_PLANT =
		{
			GENERIC = "That's a plant!",
			SEED = "And now, we wait.",
			GROWING = "Grow my beautiful creation, grow!",
			FULL = "Time to reap science's rewards.",
			ROTTEN = "Drat! If only I'd picked it while I had the chance!",
			FULL_OVERSIZED = "With the power of science, I've produced monstrous produce!",
			ROTTEN_OVERSIZED = "What rotten luck.",
			FULL_WEED = "I knew I'd weed out the imposter eventually!",

			BURNING = "That can't be good for the plants...",
		},

        FRUITFLY = "Buzz off!",
        LORDFRUITFLY = "Hey, stop upsetting the plants!",
        FRIENDLYFRUITFLY = "The garden seems happier with it around.",
        FRUITFLYFRUIT = "Now I'm in charge!",

        SEEDPOUCH = "I was getting tired of carrying loose seeds in my pockets.",

		-- Crow Carnival
		CARNIVAL_HOST = "What an odd fellow.",
		CARNIVAL_CROWKID = "Good day to you, small bird person.",
		CARNIVAL_GAMETOKEN = "One shiny token.",
		CARNIVAL_PRIZETICKET =
		{
			GENERIC = "That's the ticket!",
			GENERIC_SMALLSTACK = "That's the tickets!",
			GENERIC_LARGESTACK = "That's a lot of tickets!",
		},

		CARNIVALGAME_FEEDCHICKS_NEST = "It's a little trapdoor.",
		CARNIVALGAME_FEEDCHICKS_STATION =
		{
			GENERIC = "It won't let me play until I give it something shiny.",
			PLAYING = "This looks like fun!",
		},
		CARNIVALGAME_FEEDCHICKS_KIT = "This really is a pop-up carnival.",
		CARNIVALGAME_FEEDCHICKS_FOOD = "I don't need to chew them up first, do I?",

		CARNIVALGAME_MEMORY_KIT = "This really is a pop-up carnival.",
		CARNIVALGAME_MEMORY_STATION =
		{
			GENERIC = "It won't let me play until I give it something shiny.",
			PLAYING = "Not to brag, but I've been called a bit of an egghead in the past.",
		},
		CARNIVALGAME_MEMORY_CARD =
		{
			GENERIC = "It's a little trapdoor.",
			PLAYING = "Is this the right one?",
		},

		CARNIVALGAME_HERDING_KIT = "This really is a pop-up carnival.",
		CARNIVALGAME_HERDING_STATION =
		{
			GENERIC = "It won't let me play until I give it something shiny.",
			PLAYING = "Those eggs are looking a little runny.",
		},
		CARNIVALGAME_HERDING_CHICK = "Come back here!",

		CARNIVALGAME_SHOOTING_KIT = "This really is a pop-up carnival.",
		CARNIVALGAME_SHOOTING_STATION =
		{
			GENERIC = "It won't let me play until I give it something shiny.",
			PLAYING = "I could calculate the trajectory, but it involves a lot of complicated numbers and squiggles.",
		},
		CARNIVALGAME_SHOOTING_TARGET =
		{
			GENERIC = "It's a little trapdoor.",
			PLAYING = "That target's really starting to bug me.",
		},

		CARNIVALGAME_SHOOTING_BUTTON =
		{
			GENERIC = "It won't let me play until I give it something shiny.",
			PLAYING = "Science compels me to press that big shiny button!",
		},

		CARNIVALGAME_WHEELSPIN_KIT = "This really is a pop-up carnival.",
		CARNIVALGAME_WHEELSPIN_STATION =
		{
			GENERIC = "It won't let me play until I give it something shiny.",
			PLAYING = "It turns out that spinning your wheels is actually very productive.",
		},

		CARNIVALGAME_PUCKDROP_KIT = "This really is a pop-up carnival.",
		CARNIVALGAME_PUCKDROP_STATION =
		{
			GENERIC = "It won't let me play until I give it something shiny.",
			PLAYING = "Physics don't always work the same way twice.",
		},

		CARNIVAL_PRIZEBOOTH_KIT = "The real prize is the booth we made along the way.",
		CARNIVAL_PRIZEBOOTH =
		{
			GENERIC = "I've got my eyes on the prize. That one, over there!",
		},

		CARNIVALCANNON_KIT = "I've got a lot of experience in making things explode.",
		CARNIVALCANNON =
		{
			GENERIC = "This experiment blows up on purpose!",
			COOLDOWN = "What a blast!",
		},

		CARNIVAL_PLAZA_KIT = "It's a scientifically proven fact that birds love trees.",
		CARNIVAL_PLAZA =
		{
			GENERIC = "It doesn't really scream \"Cawnival\" yet, does it?",
			LEVEL_2 = "A little birdy told me it could use some more decorations around here.",
			LEVEL_3 = "This tree is caws for celebration!",
		},

		CARNIVALDECOR_EGGRIDE_KIT = "I hope this prize is all it's cracked up to be.",
		CARNIVALDECOR_EGGRIDE = "I could watch it for hours.",

		CARNIVALDECOR_LAMP_KIT = "Only some light work left to do.",
		CARNIVALDECOR_LAMP = "It's powered by whimsy.",
		CARNIVALDECOR_PLANT_KIT = "Maybe it's a boxwood?",
		CARNIVALDECOR_PLANT = "Either it's small, or I'm gigantic.",
		CARNIVALDECOR_BANNER_KIT = "I have to build it myself? I should have known there'd be a catch.",
		CARNIVALDECOR_BANNER = "I think all these shiny decorations reflect well on me.",

		CARNIVALDECOR_FIGURE =
		{
			RARE = "See? Proof that trying the exact same thing over and over will eventually lead to success!",
			UNCOMMON = "You don't see this kind of design too often.",
			GENERIC = "I seem to be getting a lot of these...",
		},
		CARNIVALDECOR_FIGURE_KIT = "The thrill of discovery!",
		CARNIVALDECOR_FIGURE_KIT_SEASON2 = "The thrill of discovery!",
		CARNIVALDECOR_FIGURE_KIT_SEASON3 = "The thrill of discovery!",

        CARNIVAL_BALL = "It's genius in its simplicity.", --unimplemented
		CARNIVAL_SEEDPACKET = "I was feeling a bit peckish.",
		CARNIVALFOOD_CORNTEA = "Is this drink supposed to be crunchy?",

        CARNIVAL_VEST_A = "I think it makes me look adventurous.",
        CARNIVAL_VEST_B = "It's like wearing my own shade tree.",
        CARNIVAL_VEST_C = "I hope there's no bugs in it...",

        -- YOTB
        YOTB_SEWINGMACHINE = "Sewing can't be that hard... can it?",
        YOTB_SEWINGMACHINE_ITEM = "There looks to be a bit of assembly required.",
        YOTB_STAGE = "Strange, I never see him enter or leave...",
        YOTB_POST =  "This contest is going to go off without a hitch! Well, figuratively speaking.",
        YOTB_STAGE_ITEM = "It looks like a bit of building is in order.",
        YOTB_POST_ITEM =  "I'd better get that set up.",


        YOTB_PATTERN_FRAGMENT_1 = "If I put some of these together, I bet I could make a beefalo costume.",
        YOTB_PATTERN_FRAGMENT_2 = "If I put some of these together, I bet I could make a beefalo costume.",
        YOTB_PATTERN_FRAGMENT_3 = "If I put some of these together, I bet I could make a beefalo costume.",

        YOTB_BEEFALO_DOLL_WAR = {
            GENERIC = "Scientifically formulated for maximum huggableness.",
            YOTB = "I wonder what the Judge would say about this?",
        },
        YOTB_BEEFALO_DOLL_DOLL = {
            GENERIC = "Scientifically formulated for maximum huggableness.",
            YOTB = "I wonder what the Judge would say about this?",
        },
        YOTB_BEEFALO_DOLL_FESTIVE = {
            GENERIC = "Scientifically formulated for maximum huggableness.",
            YOTB = "I wonder what the Judge would say about this?",
        },
        YOTB_BEEFALO_DOLL_NATURE = {
            GENERIC = "Scientifically formulated for maximum huggableness.",
            YOTB = "I wonder what the Judge would say about this?",
        },
        YOTB_BEEFALO_DOLL_ROBOT = {
            GENERIC = "Scientifically formulated for maximum huggableness.",
            YOTB = "I wonder what the Judge would say about this?",
        },
        YOTB_BEEFALO_DOLL_ICE = {
            GENERIC = "Scientifically formulated for maximum huggableness.",
            YOTB = "I wonder what the Judge would say about this?",
        },
        YOTB_BEEFALO_DOLL_FORMAL = {
            GENERIC = "Scientifically formulated for maximum huggableness.",
            YOTB = "I wonder what the Judge would say about this?",
        },
        YOTB_BEEFALO_DOLL_VICTORIAN = {
            GENERIC = "Scientifically formulated for maximum huggableness.",
            YOTB = "I wonder what the Judge would say about this?",
        },
        YOTB_BEEFALO_DOLL_BEAST = {
            GENERIC = "Scientifically formulated for maximum huggableness.",
            YOTB = "I wonder what the Judge would say about this?",
        },

        WAR_BLUEPRINT = "How ferocious!",
        DOLL_BLUEPRINT = "My beefalo will look as cute as a button!",
        FESTIVE_BLUEPRINT = "This is just the occasion for some festivity!",
        ROBOT_BLUEPRINT = "This requires a suspicious amount of welding for a sewing project.",
        NATURE_BLUEPRINT = "You really can't go wrong with flowers.",
        FORMAL_BLUEPRINT = "This is a costume for some Grade A beefalo.",
        VICTORIAN_BLUEPRINT = "I think my grandmother wore something similar.",
        ICE_BLUEPRINT = "I usually like my beefalo fresh, not frozen.",
        BEAST_BLUEPRINT = "I'm feeling lucky about this one!",

        BEEF_BELL = "It makes beefalo friendly. I'm sure there's a very scientific explanation.",

		-- YOT Catcoon
		KITCOONDEN =
		{
			GENERIC = "You'd have to be pretty small to fit in there.",
            BURNT = "NOOOO!",
			PLAYING_HIDEANDSEEK = "Now where could they be...",
			PLAYING_HIDEANDSEEK_TIME_ALMOST_UP = "Not much time left! Where are they?!",
		},

		KITCOONDEN_KIT = "The whole kit and caboodle.",

		TICOON =
		{
			GENERIC = "He looks like he knows what he's doing!",
			ABANDONED = "I'm sure I can find them on my own.",
			SUCCESS = "Hey, he found one!",
			LOST_TRACK = "Someone else found them first.",
			NEARBY = "Looks like there's something nearby.",
			TRACKING = "I should follow his lead.",
			TRACKING_NOT_MINE = "He's leading the way for someone else.",
			NOTHING_TO_TRACK = "It doesn't look like there's anything left to find.",
			TARGET_TOO_FAR_AWAY = "They might be too far away for him to sniff out.",
		},

		YOT_CATCOONSHRINE =
        {
            GENERIC = "What to make...",
            EMPTY = "Maybe it would like a feather to play with...",
            BURNT = "Smells like scorched fur.",
        },

		KITCOON_FOREST = "Aren't you the cutest little cat thing!",
		KITCOON_SAVANNA = "Aren't you the cutest little cat thing!",
		KITCOON_MARSH = "I must collect more... for research!",
		KITCOON_DECIDUOUS = "Aren't you the cutest little cat thing!",
		KITCOON_GRASS = "Aren't you the cutest little cat thing!",
		KITCOON_ROCKY = "I must collect more... for research!",
		KITCOON_DESERT = "I must collect more... for research!",
		KITCOON_MOON = "I must collect more... for research!",
		KITCOON_YOT = "I must collect more... for research!",

        -- Moon Storm
        ALTERGUARDIAN_PHASE1 = {
            GENERIC = "You'll pay for breaking all that science!",
            DEAD = "Gotcha!",
        },
        ALTERGUARDIAN_PHASE2 = {
            GENERIC = "I think I just made it angry...",
            DEAD = "This time I'm sure I got it.",
        },
        ALTERGUARDIAN_PHASE2SPIKE = "You've made your point!",
        ALTERGUARDIAN_PHASE3 = "It's definitely angry now!",
        ALTERGUARDIAN_PHASE3TRAP = "After rigorous testing, I can confirm that they make me want to take a nap.",
        ALTERGUARDIAN_PHASE3DEADORB = "Is it dead? That strange energy still seems to be lingering around it.",
        ALTERGUARDIAN_PHASE3DEAD = "Maybe someone should go poke it... just to be sure.",

        ALTERGUARDIANHAT = "It shows me infinite possibilities...",
        ALTERGUARDIANHATSHARD = "Even a single piece is pretty illuminating!",

        MOONSTORM_GLASS = {
            GENERIC = "It's glassy.",
            INFUSED = "It's glowing with unearthly energy."
        },

        MOONSTORM_STATIC = "A new discovery, how electrifying!",
        MOONSTORM_STATIC_ITEM = "It makes my hair do crazy things.",
        MOONSTORM_STATIC_ROAMER = "It seems lost in transmission.",
        MOONSTORM_SPARK = "I think I'll call it the \"Higgsbury Particle.\"",

        BIRD_MUTANT = "I think that used to be a crow.",
        BIRD_MUTANT_SPITTER = "I don't like the way it's looking at me...",

        WAGSTAFF_NPC = "As a fellow man of science, I'm compelled to help him!",

        WAGSTAFF_NPC_MUTATIONS = "Science never rests!",
        WAGSTAFF_NPC_WAGPUNK = "I wonder where he's off to...",

        ALTERGUARDIAN_CONTAINED = "It's draining the energy right out of that monster!",

        WAGSTAFF_TOOL_1 = "That has to be the tool I'm looking for!",
        WAGSTAFF_TOOL_2 = "Of course I know what it is! It's just, er... too complicated to explain.",
        WAGSTAFF_TOOL_3 = "Clearly a very scientific tool!",
        WAGSTAFF_TOOL_4 = "My scientific instincts tell me that this is the tool I'm looking for!",
        WAGSTAFF_TOOL_5 = "I know exactly what it does! Science!",

        MOONSTORM_GOGGLESHAT = "Of course! Combining moon energy with potato energy, why didn't I think of that?",

        MOON_DEVICE = {
            GENERIC = "It's containing the energy! I knew what it was for all along, of course.",
            CONSTRUCTION1 = "The science has only just started.",
            CONSTRUCTION2 = "That's looking much more science-y already!",
        },

		-- Wanda
        POCKETWATCH_HEAL = {
			GENERIC = "I bet there's a lot of interesting science inside.",
			RECHARGING = "I guess it needs time to... recalibrate the, uh... time whatsit.",
		},

        POCKETWATCH_REVIVE = {
			GENERIC = "I bet there's a lot of interesting science inside.",
			RECHARGING = "I guess it needs time to... recalibrate the, uh... time whatsit.",
		},

        POCKETWATCH_WARP = {
			GENERIC = "I bet there's a lot of interesting science inside.",
			RECHARGING = "It's doing \"time stuff\", that's the technical term.",
		},

        POCKETWATCH_RECALL = {
			GENERIC = "I bet there's a lot of interesting science inside.",
			RECHARGING = "It's doing \"time stuff\", that's the technical term.",
			UNMARKED = "only_used_by_wanda",
			MARKED_SAMESHARD = "only_used_by_wanda",
			MARKED_DIFFERENTSHARD = "only_used_by_wanda",
		},

        POCKETWATCH_PORTAL = {
			GENERIC = "I bet there's a lot of interesting science inside.",
			RECHARGING = "It's doing \"time stuff\", that's the technical term.",
			UNMARKED = "only_used_by_wanda unmarked",
			MARKED_SAMESHARD = "only_used_by_wanda same shard",
			MARKED_DIFFERENTSHARD = "only_used_by_wanda other shard",
		},

        POCKETWATCH_WEAPON = {
			GENERIC = "That looks like a bad time just waiting to happen.",
			DEPLETED = "only_used_by_wanda",
		},

        POCKETWATCH_PARTS = "Wait a minute, this is starting to look more like magic than science!",
        POCKETWATCH_DISMANTLER = "I wonder if she got them second hand.",

        POCKETWATCH_PORTAL_ENTRANCE =
		{
			GENERIC = "Onward, to discovery!",
			DIFFERENTSHARD = "Onward, to discovery!",
		},
        POCKETWATCH_PORTAL_EXIT = "It's a long drop down.",

        -- Waterlog
        WATERTREE_PILLAR = "That tree is massive!",
        OCEANTREE = "I think these trees are a little lost.",
        OCEANTREENUT = "There's something alive inside.",
        WATERTREE_ROOT = "It's not a square root.",

        OCEANTREE_PILLAR = "It's not quite as great as the original, but still pretty good.",

        OCEANVINE = "The scientific term is \"tree noodles\".",
        FIG = "I'll call it \"Newton's Fig\".",
        FIG_COOKED = "It's been warmed by science.",

        SPIDER_WATER = "Why in the name of science do they get to float?",
        MUTATOR_WATER = "Oh wow, that looks um... delicious, Webber!",
        OCEANVINE_COCOON = "What if I just gave it a little poke?",
        OCEANVINE_COCOON_BURNT = "I smell burnt toast.",

        GRASSGATOR = "I don't think he likes me very much.",

        TREEGROWTHSOLUTION = "Mmmm, tree food!",

        FIGATONI = "Mama mia!",
        FIGKABAB = "Fig with a side of stick.",
        KOALEFIG_TRUNK = "Great, now I've got a stuffed nose.",
        FROGNEWTON = "The fig really brings it all together.",

        -- The Terrorarium
        TERRARIUM = {
            GENERIC = "Looking at it makes my head feel fuzzy... or... blocky?",
            CRIMSON = "I have a nasty feeling about this...",
            ENABLED = "Am I on the other side of the rainbow?!",
			WAITING_FOR_DARK = "What could it be? Maybe I'll sleep on it.",
			COOLDOWN = "It needs to cool down after that.",
			SPAWN_DISABLED = "I shouldn't be bothered by anymore prying eyes now.",
        },

        -- Wolfgang
        MIGHTY_GYM =
        {
            GENERIC = "I think I pulled a muscle just looking at it...",
            BURNT = "It won't pull any muscles now.",
        },

        DUMBBELL = "I usually let my mind do all the heavy lifting.",
        DUMBBELL_GOLDEN = "It's worth its weight in gold.",
		DUMBBELL_MARBLE = "I've trained my brain to be the strongest muscle in my body.",
        DUMBBELL_GEM = "I'll conquer this weight with the power of-- ACK! My spine!!",
        POTATOSACK = "It's either filled with potato-shaped rocks or rock-shaped potatoes.",

        DUMBBELL_HEAT = "It's good for a warm-up.",
        DUMBBELL_REDGEM = "It'll really make you feel the burn.",
        DUMBBELL_BLUEGEM = "You can't get much cooler than that.",

        TERRARIUMCHEST =
		{
			GENERIC = "What harm ever came from peeking inside a box?",
			BURNT = "It won't be bothering anyone anymore.",
			SHIMMER = "That seems a bit out of place...",
		},

		EYEMASKHAT = "You could say I have an eye for style.",

        EYEOFTERROR = "Go for the eye!",
        EYEOFTERROR_MINI = "I'm starting to feel self-conscious.",
        EYEOFTERROR_MINI_GROUNDED = "I think it's about to hatch...",

        FROZENBANANADAIQUIRI = "Yellow and mellow.",
        BUNNYSTEW = "This one's luck has run out.",
        MILKYWHITES = "...Ew.",

        CRITTER_EYEOFTERROR = "Always good to have another set of eyes! Er... eye.",

        SHIELDOFTERROR ="The best defense is a good mawfence.",
        TWINOFTERROR1 = "Maybe they're friendly? ...Maybe not.",
        TWINOFTERROR2 = "Maybe they're friendly? ...Maybe not.",

		-- Cult of the Lamb
		COTL_TRINKET = "What a crowning achievement.",
		TURF_COTL_GOLD = "Don't walk on that, it was expensive!",
		TURF_COTL_BRICK = "Bricks are the building blocks of the floor.",
		COTL_TABERNACLE_LEVEL1 =
		{
			LIT = "What a soothing light.",
			GENERIC = "It needs some fuel.",
		},
		COTL_TABERNACLE_LEVEL2 =
		{
			LIT = "What an inspirational figure!",
			GENERIC = "It needs some fuel.",
		},
		COTL_TABERNACLE_LEVEL3 =
		{
			LIT = "I could stare at it forever... and ever...",
			GENERIC = "It needs some fuel.",
		},

        -- Year of the Catcoon
        CATTOY_MOUSE = "Mice with wheels, what will science think up next?",
        KITCOON_NAMETAG = "I should think of some names! Let's see, Wilson Jr., Wilson Jr. 2...",

		KITCOONDECOR1 =
        {
            GENERIC = "It's not a real bird, but the kits don't know that.",
            BURNT = "Combustion!",
        },
		KITCOONDECOR2 =
        {
            GENERIC = "Those kits are so easily distracted. Now what was I doing again?",
            BURNT = "It went up in flames.",
        },

		KITCOONDECOR1_KIT = "It looks like there's some assembly required.",
		KITCOONDECOR2_KIT = "It doesn't look too hard to build.",

        -- WX78
        WX78MODULE_MAXHEALTH = "So much science packed into one tiny gizmo.",
        WX78MODULE_MAXSANITY1 = "So much science packed into one tiny gizmo.",
        WX78MODULE_MAXSANITY = "So much science packed into one tiny gizmo.",
        WX78MODULE_MOVESPEED = "So much science packed into one tiny gizmo.",
        WX78MODULE_MOVESPEED2 = "So much science packed into one tiny gizmo.",
        WX78MODULE_HEAT = "So much science packed into one tiny gizmo.",
        WX78MODULE_NIGHTVISION = "So much science packed into one tiny gizmo.",
        WX78MODULE_COLD = "So much science packed into one tiny gizmo.",
        WX78MODULE_TASER = "So much science packed into one tiny gizmo.",
        WX78MODULE_LIGHT = "So much science packed into one tiny gizmo.",
        WX78MODULE_MAXHUNGER1 = "So much science packed into one tiny gizmo.",
        WX78MODULE_MAXHUNGER = "So much science packed into one tiny gizmo.",
        WX78MODULE_MUSIC = "So much science packed into one tiny gizmo.",
        WX78MODULE_BEE = "So much science packed into one tiny gizmo.",
        WX78MODULE_MAXHEALTH2 = "So much science packed into one tiny gizmo.",

        WX78_SCANNER =
        {
            GENERIC ="WX-78 really puts a piece of themselves into their work.",
            HUNTING = "Get that data!",
            SCANNING = "Seems like it's found something.",
        },

        WX78_SCANNER_ITEM = "I wonder if it dreams about scanning sheep.",
        WX78_SCANNER_SUCCEEDED = "It's got the look of someone eager to show their work.",

        WX78_MODULEREMOVER = "Obviously a very delicate and complicated scientific instrument.",

        SCANDATA = "Smells like fresh research.",

		-- QOL 2022
		JUSTEGGS = "It could use some bacon.",
		VEGGIEOMLET = "Breakfast is the most scientific meal of the day.",
		TALLEGGS = "A breakthrough in breakfast technology!",
		BEEFALOFEED = "None for me, thank you.",
		BEEFALOTREAT = "A bit too grainy for my taste.",

        -- Pirates
        BOAT_ROTATOR = "Things are going in the right direction. Or maybe the left.",
        BOAT_ROTATOR_KIT = "I think I'll take it out for a spin.",
        BOAT_BUMPER_KELP = "It won't save the boat from everything, but it sure kelps.",
        BOAT_BUMPER_KELP_KIT = "A soon-to-be boat bumper.",
		BOAT_BUMPER_SHELL = "It gives the boat a little shellf defense.",
        BOAT_BUMPER_SHELL_KIT = "A soon-to-be boat bumper.",
        BOAT_BUMPER_CRABKING = "It's my boat's crowning glory.",
        BOAT_BUMPER_CRABKING_KIT = "A soon-to-be boat bumper.",

        BOAT_CANNON = {
            GENERIC = "I should load it with something.",
            AMMOLOADED = "The cannon is ready to fire!",
            NOAMMO = "I didn't forget the cannonballs, I'm just letting the anticipation build.",
        },
        BOAT_CANNON_KIT = "It's not a cannon yet, but it will be.",
        CANNONBALL_ROCK_ITEM = "This will fit into a cannon perfectly.",

        OCEAN_TRAWLER = {
            GENERIC = "It makes fishing more effishient.",
            LOWERED = "And now we wait.",
            CAUGHT = "It caught something!",
            ESCAPED = "Looks like something was caught, but it escaped...",
            FIXED = "All ready to catch fish again!",
        },
        OCEAN_TRAWLER_KIT = "I should put it somewhere with lots of fish.",

        BOAT_MAGNET =
        {
            GENERIC = "I'm always drawn to physics, like a... ah, can't think of the word.",
            ACTIVATED = "It's working!! Er, I knew it would work, of course.",
        },
        BOAT_MAGNET_KIT = "One of my more genius ideas, if I do say so myself.",

        BOAT_MAGNET_BEACON =
        {
            GENERIC = "This will attract any strong magnets nearby.",
            ACTIVATED = "Magnetism!",
        },
        DOCK_KIT = "Everything I need to build a dock for my boat.",
        DOCK_WOODPOSTS_ITEM = "Aha! I thought the dock was missing something.",

        MONKEYHUT =
        {
            GENERIC = "Treehouses are terribly flammable places to conduct experiments.",
            BURNT = "Like I said!",
        },
        POWDER_MONKEY = "Don't you dare monkey around with my boat!",
        PRIME_MATE = "A nice hat is always a clear indicator of who's in charge.",
		LIGHTCRAB = "It's bioluminous!",
        CUTLESS = "What it lacks in slicing it makes up for in splinters.",
        CURSED_MONKEY_TOKEN = "It seems harmless.",
        OAR_MONKEY = "It really puts the paddle to the battle.",
        BANANABUSH = "That bush is bananas!",
        DUG_BANANABUSH = "That bush is bananas!",
        PALMCONETREE = "Kind of piney, for a palm tree.",
        PALMCONE_SEED = "The very beginnings of a tree.",
        PALMCONE_SAPLING = "It has big dreams of being a tree one day.",
        PALMCONE_SCALE = "If trees had toenails, I imagine they'd look like this.",
        MONKEYTAIL = "I wonder if they're edible? Maybe an experiment is in order.",
        DUG_MONKEYTAIL = "I wonder if they're edible? Maybe an experiment is in order.",

        MONKEY_MEDIUMHAT = "I think it makes me look very dashing and captain-like.",
        MONKEY_SMALLHAT = "At least it will keep my hair dry.",
        POLLY_ROGERSHAT = "A little bird told me it will come in handy.",
        POLLY_ROGERS = "That's the little bird.",

        MONKEYISLAND_PORTAL = "Nothing can get in, but it keeps spitting things out.",
        MONKEYISLAND_PORTAL_DEBRIS = "This machinery looks oddly familiar...",
        MONKEYQUEEN = "She looks like the top banana around here.",
        MONKEYPILLAR = "A real pillar of the community.",
        PIRATE_FLAG_POLE = "Ahoy!",

        BLACKFLAG = "Gentleman Pirate-Scientist does have a bit of a ring to it.",
        PIRATE_STASH = "I'm diggin' the decor.",
        STASH_MAP = "It's nice to have some direction in life.",

        BANANAJUICE = "Makes me feel a bit rogueish.",

        FENCE_ROTATOR = "Enguard! Re-post!",

        CHARLIE_STAGE_POST = "It's a setup! It feels too... staged.",
        CHARLIE_LECTURN = "Is someone doing a play?",

        CHARLIE_HECKLER = "They're just here to stir up drama.",

        PLAYBILL_THE_DOLL = "\"Authored by C.W.\"",
        PLAYBILL_THE_VEIL = "\"Brought to you by the Heralds of Tenebrau.\"",
        PLAYBILL_THE_VAULT = "Written by \"E.\"?",
        STATUEHARP_HEDGESPAWNER = "The flowers grew back, but the head didn't.",
        HEDGEHOUND = "It's an ambush!",
        HEDGEHOUND_BUSH = "It's a bush.",

        MASK_DOLLHAT = "It's a doll mask.",
        MASK_DOLLBROKENHAT = "It's a cracked doll mask.",
        MASK_DOLLREPAIREDHAT = "It was a doll mask at one point.",
        MASK_BLACKSMITHHAT = "It's a blacksmith mask.",
        MASK_MIRRORHAT = "It's a mask, but it looks like a mirror.",
        MASK_QUEENHAT = "It's a Queen mask.",
        MASK_KINGHAT = "It's a King mask.",
        MASK_TREEHAT = "It's a tree mask.",
        MASK_FOOLHAT = "It's a fool's mask.",

        COSTUME_DOLL_BODY = "It's a doll costume.",
        COSTUME_QUEEN_BODY = "It's a Queen costume.",
        COSTUME_KING_BODY = "It's a King costume.",
        COSTUME_BLACKSMITH_BODY = "It's a blacksmith costume.",
        COSTUME_MIRROR_BODY = "It's a costume.",
        COSTUME_TREE_BODY = "It's a tree costume.",
        COSTUME_FOOL_BODY = "It's a fool's costume.",

        STAGEUSHER =
        {
            STANDING = "Just keep your hand to yourself, alright?",
            SITTING = "Something's odd here, but I can't put my finger on it.",
        },
        SEWING_MANNEQUIN =
        {
            GENERIC = "All dressed up and nowhere to go.",
            BURNT = "All burnt up and nowhere to go.",
        },

		-- Waxwell
		MAGICIAN_CHEST = "Why am I starting to feel a bit uneasy...?",
		TOPHAT_MAGICIAN = "That hat just oozes style.",

        -- Year of the Rabbit
        YOTR_FIGHTRING_KIT = "It must be built, for science!",
        YOTR_FIGHTRING_BELL =
        {
            GENERIC = "It's peaceful, for now.",
            PLAYING = "I think we've all learned a lot here today.",
        },

        YOTR_DECOR_1 = {
            GENERAL = "That rabbit can really light up a room.",
            OUT = "That rabbit isn't lighting up anything.",
        },
        YOTR_DECOR_2 = {
            GENERAL = "That rabbit can really light up a room.",
            OUT = "That rabbit isn't lighting up anything.",
        },

        HAREBALL = "At this point... I've eaten worse things.",
        YOTR_DECOR_1_ITEM = "I know just the place for it.",
        YOTR_DECOR_2_ITEM = "I know just the place for it.",

		--
		DREADSTONE = "It seems to reflect shadows instead of light.",
		HORRORFUEL = "It sends a terrible shiver down my spine.",
		DAYWALKER =
		{
			GENERIC = "Freeing him might not have been my best idea.",
			IMPRISONED = "I feel almost sorry for him.",
		},
		DAYWALKER_PILLAR =
		{
			GENERIC = "There's something glinting inside the marble.",
			EXPOSED = "A pillar of impossibly hard stone.",
		},
		DAYWALKER2 =
		{
			GENERIC = "Let's not upset him.",
			BURIED = "He's trapped under all that junk.",
			HOSTILE = "He seems upset.",
		},
		ARMORDREADSTONE = "Lightweight, sturdy, and snazzy!",
		DREADSTONEHAT = "To keep my brilliant brain safe and sound.",

        -- Rifts 1
        LUNARRIFT_PORTAL = "All that science hiding inside... and I can't get to it!",
        LUNARRIFT_CRYSTAL = "Crystallized illuminosity.",

        LUNARTHRALL_PLANT = "It doesn't seem to care about personal space.",
        LUNARTHRALL_PLANT_VINE_END = "It has a prickly disposition.",

		LUNAR_GRAZER = "It must have come through that strange rift!",

        PUREBRILLIANCE = "It's blinding me with science!",
        LUNARPLANT_HUSK = "It's incredibly tough. I could use this!",

		LUNAR_FORGE = "Just the place to make something very clever and scientific.",
		LUNAR_FORGE_KIT = "A simple combination of elements!",

		LUNARPLANT_KIT = "I'm moonlighting as a tailor.",
		ARMOR_LUNARPLANT = "This armor doesn't leaf any room for improvement.",
		LUNARPLANTHAT = "It makes me look even brighter than usual.",
		BOMB_LUNARPLANT = "Botany and chemistry, working together.",
		STAFF_LUNARPLANT = "Plant power!",
		SWORD_LUNARPLANT = "It's hard not to make sound effects when I wave it around.",
		PICKAXE_LUNARPLANT = "Smashing!",
		SHOVEL_LUNARPLANT = "The dirt displacing possibilities are endless!",

		BROKEN_FORGEDITEM = "It's broken, but I think I could repair it.",

        PUNCHINGBAG = "It comes with a finely calibrated ouch-o-meter.",

        -- Rifts 2
        SHADOWRIFT_PORTAL = "That drop looks like it goes on forever.",

		SHADOW_FORGE = "What dark designs will it bring to life?",
		SHADOW_FORGE_KIT = "It would be unscientific of me not to at least do some experiments.",

        FUSED_SHADELING = "I liked you better when you were smaller, and bothering someone else.",
        FUSED_SHADELING_BOMB = "Bombastic!",

		VOIDCLOTH = "Those shadows are all cut from the same cloth.",
		VOIDCLOTH_KIT = "My knowledge of sewing with shadows is patchy at best.",
		VOIDCLOTHHAT = "It makes me feel dark and mysterious.",
		ARMOR_VOIDCLOTH = "Oh drat, there's a tear across the front!",

        VOIDCLOTH_UMBRELLA = "I always hate when my hair gets melted by acid.",
        VOIDCLOTH_SCYTHE = "It makes harvesting so easy, it's scary!",

		SHADOWTHRALL_HANDS = "Hands off!",
		SHADOWTHRALL_HORNS = "It looks hungry for a fight.",
		SHADOWTHRALL_WINGS = "The wings seem to be just for show.",
		SHADOWTHRALL_MOUTH = "It's a mouthy one.",

        CHARLIE_NPC =
        {
            GENERIC = "Wait, is that...?", -- scene 1, first appearance of charlie to repair the gateway
            SCENE2 = "What is she up to?", -- scene 2, charlie appears again to socket the key and place the ritual down
            SCENE3 = "What is she up to?", -- scene 3, the gateway has both keys, and the sacrifice pieces are set up in the ritual, she appears to tell you to activate it
        },
        CHARLIE_HAND = "It wants something dreadful.",

        NITRE_FORMATION = "It's definitely some kind of rock.",
        DREADSTONE_STACK = "It's coming from deep down in those chasms...",
        
        SCRAPBOOK_PAGE = "Someone else out there likes to scrapbook.",

        LEIF_IDOL = "Carving a tree out of wood seems a bit redundant.",
        WOODCARVEDHAT = "It looks like it's been lovingly carved.",
        WALKING_STICK = "It's a very nice stick.",

        IPECACSYRUP = "I don't think I want to eat this.",
        BOMB_LUNARPLANT_WORMWOOD = "Our friend seems to be getting more in touch with his lunar roots.", -- Unused
        WORMWOOD_MUTANTPROXY_CARRAT =
        {
        	DEAD = "That's the end of that.",
        	GENERIC = "Are carrots supposed to have legs?",
        	HELD = "You're kind of ugly up close.",
        	SLEEPING = "It's almost cute.",
        },
        WORMWOOD_MUTANTPROXY_LIGHTFLIER = "How strange, carrying one makes my pocket feel lighter!",
		WORMWOOD_MUTANTPROXY_FRUITDRAGON =
		{
			GENERIC = "It's cute, but it's not ripe yet.",
			RIPE = "I think it's ripe now.",
			SLEEPING = "It's snoozing.",
		},

        SUPPORT_PILLAR_SCAFFOLD = "It's all under wraps for now.",
        SUPPORT_PILLAR = "I should really get around to fixing that.",
        SUPPORT_PILLAR_COMPLETE = "It fills me with confidence.",
        SUPPORT_PILLAR_BROKEN = "You were once tall and strong.",

		SUPPORT_PILLAR_DREADSTONE_SCAFFOLD = "It's all under wraps for now.",
		SUPPORT_PILLAR_DREADSTONE = "I should really get around to fixing that.",
		SUPPORT_PILLAR_DREADSTONE_COMPLETE = "That looks dreadfully strong.",
		SUPPORT_PILLAR_DREADSTONE_BROKEN = "How dreadful.",

        WOLFGANG_WHISTLE = "It gives me terrible flashbacks to the gym classes of my youth...",

        -- Rifts 3

        MUTATEDDEERCLOPS = "It's got a little something in its eye.",
        MUTATEDWARG = "What big, glowing eyes you have!",
        MUTATEDBEARGER = "Things are about to get hairy...",

        LUNARFROG = "Quit staring.",

        DEERCLOPSCORPSE =
        {
            GENERIC  = "It's over... right?",
            BURNING  = "Can't be too careful.",
            REVIVING = "I don't want to believe what my eyes are seeing!",
        },

        WARGCORPSE =
        {
            GENERIC  = "Why do I still feel uneasy?",
            BURNING  = "It's for the best.",
            REVIVING = "What in the name of science?!",
        },

        BEARGERCORPSE =
        {
            GENERIC  = "What an unbearable stench!",
            BURNING  = "That was close.",
            REVIVING = "There must be a scientific explanation for this!",
        },

        BEARGERFUR_SACK = "There's still fur on it. Chilling.",
        HOUNDSTOOTH_BLOWPIPE = "Teeth? Doesn't seem all that hygenic.",
        DEERCLOPSEYEBALL_SENTRYWARD =
        {
            GENERIC = "How's that for an icy gaze?",    -- Enabled.
            NOEYEBALL = "Someone lose an eye?",  -- Disabled.
        },
        DEERCLOPSEYEBALL_SENTRYWARD_KIT = "Stand back everyone, I am a trained scientist!",

        SECURITY_PULSE_CAGE = "Interesting. It's empty.",
        SECURITY_PULSE_CAGE_FULL = "Aren't you the cutest little ball of pure energy?",

		CARPENTRY_STATION =
        {
            GENERIC = "It makes furniture.",
            BURNT = "It doesn't make furniture anymore.",
        },

        WOOD_TABLE = -- Shared between the round and square tables.
        {
            GENERIC = "I use tables periodically.",
            HAS_ITEM = "I use tables periodically.",
            BURNT = "I don't think I'll be using it anymore.",
        },

        WOOD_CHAIR =
        {
            GENERIC = "I'd like to sit on that!",
            OCCUPIED = "Somebody else is sitting on that.",
            BURNT = "I wouldn't like to sit on that.",
        },

        DECOR_CENTERPIECE = "How sophisticated.",
        DECOR_LAMP = "A welcoming light.",
        DECOR_FLOWERVASE =
        {
            GENERIC = "A nice vase of flowers.",
            EMPTY = "A nice vase without any flowers.",
            WILTED = "Not looking very fresh.",
            FRESHLIGHT = "It's nice to have a little light.",
            OLDLIGHT = "I know I told Maxwell to replace the bulb.",
        },
        DECOR_PICTUREFRAME =
        {
            GENERIC = "It's beautiful.",
            UNDRAWN = "I should draw something in this.",
        },
        DECOR_PORTRAITFRAME = "Looking good!",

        PHONOGRAPH = "Oh no, I've seen THAT before.",
        RECORD = "Drat, I just got that song out of my head!",
        RECORD_CREEPYFOREST = "A whole song on one record? Technology has come so far.",
        RECORD_DANGER = "Not my favorite.", -- Unused.
        RECORD_DAWN = "Needs more trumpet.", -- Unused.
        RECORD_DRSTYLE = "A whole song on one record? Technology has come so far.",
        RECORD_DUSK = "Needs more trumpet.", -- Unused.
        RECORD_EFS = "One of their more experimental tracks.",
        RECORD_END = "A whole song on one record? Technology has come so far.", -- Unused.
        RECORD_MAIN = "Needs more trumpet.", -- Unused.
        RECORD_WORKTOBEDONE = "One of their more experimental tracks.", -- Unused.
        RECORD_HALLOWEDNIGHTS = "Spooktacular!",
        RECORD_BALATRO = "Irresistible! It's like it touches my mind!",
        RECORD_ADVENT = "It's like drinking hot cocoa by the fire, in song form.",

        ARCHIVE_ORCHESTRINA_MAIN = "It's like they made it puzzling on purpose.",

        WAGPUNKHAT = "It really gets my gears turning.",
        ARMORWAGPUNK = "Fearsome and gearsome.",
        WAGSTAFF_MACHINERY = "There might be some discoveries to be made in this pile of junk.",
        WAGPUNK_BITS = "I bet I could make something incredibly scientific with this.",
        WAGPUNKBITS_KIT = "Machines that fix other machines! What will science think of next?",

        WAGSTAFF_MUTATIONS_NOTE = "Fascinating! Illuminating! Brain-embiggening!",

        -- Meta 3

        BATTLESONG_INSTANT_REVIVE = "It's a very lively tune.",

        WATHGRITHR_IMPROVEDHAT = "Does Wigfrid have any leadership experience? Or is she just winging it?",
        SPEAR_WATHGRITHR_LIGHTNING = "It's amplified with electricity.",

        BATTLESONG_CONTAINER = "Wow, it stores so many songs.",

        SADDLE_WATHGRITHR = "Wigfrid made that? Looks like she winged it.",

        WATHGRITHR_SHIELD = "Protect me!!",

        BATTLESONG_SHADOWALIGNED = "Theater makes me fidgety.",
        BATTLESONG_LUNARALIGNED = "Theater makes me fidgety.",

		SHARKBOI = "Shiver me timbers!",
        BOOTLEG = "Somewhere out there, a pirate is missing their bootie.",
        OCEANWHIRLPORTAL = "I'll give it a whirl.",

        EMBERLIGHT = "A fire without fuel? No matter.",
        WILLOW_EMBER = "only_used_by_willow",

        -- Year of the Dragon
        YOTD_DRAGONSHRINE =
        {
            GENERIC = "I'm burning with curiosity to see what's on offer.",
            EMPTY = "It might like a piece of charcoal.",
            BURNT = "Things got a little heated.",
        },

        DRAGONBOAT_KIT = "I'd better stop dragon my feet and build it.",
        DRAGONBOAT_PACK = "Boat building made easy!",

        BOATRACE_CHECKPOINT = "There's the checkpoint!",
        BOATRACE_CHECKPOINT_THROWABLE_DEPLOYKIT = "One more thing to check off my list.",
        BOATRACE_START = "You have to start somewhere.",
        BOATRACE_START_THROWABLE_DEPLOYKIT = "Where to start?",

        BOATRACE_PRIMEMATE = "Someone's shadowing me!",
        BOATRACE_SPECTATOR_DRAGONLING = "Its support is getting me all fired up!",

        YOTD_STEERINGWHEEL = "That'll steer me in the right direction. And the left direction.",
        YOTD_STEERINGWHEEL_ITEM = "That's going to be the steering wheel.",
        YOTD_OAR = "It's a really handy paddle.",
        YOTD_ANCHOR = "I wouldn't want my boat to fly away.",
        YOTD_ANCHOR_ITEM = "Now I can build an anchor.",
        MAST_YOTD = "That's one scaly sail.",
        MAST_YOTD_ITEM = "Now I can build a mast.",
        BOAT_BUMPER_YOTD = "When you mess with a dragon boat, you get the horns!",
        BOAT_BUMPER_YOTD_KIT = "A soon-to-be boat bumper.",
        BOATRACE_SEASTACK = "Buoy oh buoy!",
        BOATRACE_SEASTACK_THROWABLE_DEPLOYKIT = "Buoy oh buoy!",
        BOATRACE_SEASTACK_MONKEY = "Buoy oh buoy!",
        BOATRACE_SEASTACK_MONKEY_THROWABLE_DEPLOYKIT = "Buoy oh buoy!",
        MASTUPGRADE_LAMP_YOTD = "Aww, just look how its eyes light up when it sees me!",
        MASTUPGRADE_LAMP_ITEM_YOTD = "I'm full of bright ideas.",
        WALKINGPLANK_YOTD = "Dressing it up doesn't make me feel better about using it.",
        CHESSPIECE_YOTD = "Just the sight of it gets my heart racing!",

        -- Rifts / Meta QoL

        HEALINGSALVE_ACID = "This will salve a number of problems.",

        BEESWAX_SPRAY = "Is that formaldehyde I smell?",
        WAXED_PLANT = "It's frozen in fear!", -- Used for all waxed plants, from farm plants to trees.

        STORAGE_ROBOT = {
            GENERIC = "Let's not get carried away.",
            BROKEN = "It's broken.",
        },

        SCRAP_MONOCLEHAT = "Does it make me look more distinguished?",
        SCRAPHAT = "The tip of that hat is almost as sharp as... my mind!",

        FENCE_JUNK = "Tell me it's ugly, I won't take a fence.",
        JUNK_PILE = "A good junk pile rummage? I'll never refuse.",
        JUNK_PILE_BIG = {
            BLUEPRINT = "There's something up there.",
            GENERIC = "I think it could fall over any moment.",
        },
        
        ARMOR_LUNARPLANT_HUSK = "That'll put a thorn in your side.",

        -- Meta 4 / Ocean QoL

        OTTER = "You should see the otter guy.",
        OTTERDEN = {
            GENERIC = "Otter den that, there's not much else there.",
            HAS_LOOT = "I otter have a closer look.",
        },
        OTTERDEN_DEAD = "We are taking on a l'otter water.",

        BOAT_ANCIENT_ITEM = "I guess I'm doing this the old-fashioned way.",
        BOAT_ANCIENT_CONTAINER = "\"Cargo\" is sailor-lingo for \"stuff\".",
        WALKINGPLANK_ANCIENT = "Couldn't we have just made a lifeboat?",

        ANCIENTTREE_SEED = "There are no surprises, only incomplete data.",

        ANCIENTTREE_GEM = {
            GENERIC = "It's vegetable AND mineral. Fascinating.",
            STUMP = "This tree has been mined.",
        },

        ANCIENTTREE_SAPLING_ITEM = "I need to plant this in the right place.",

        ANCIENTTREE_SAPLING = {
            GENERIC = "It's growing! I think?",
            WRONG_TILE = "I don't think it's getting the required nutrients here.",
            WRONG_SEASON = "It seems like it fits in, but it's not yet ready to grow.",
        },
 
        ANCIENTTREE_NIGHTVISION = {
            GENERIC = "Tree-t with caution.",
            STUMP = "It's a stump.",
        },

        ANCIENTFRUIT_GEM = "Hot and fresh off the tree.",
        ANCIENTFRUIT_NIGHTVISION = "I just wish it was less... twitchy.",
        ANCIENTFRUIT_NIGHTVISION_COOKED = "At least it stopped twitching.",

        BOATPATCH_KELP = "It'll have to do for now.",

        CRABKING_MOB = "Crabby much?",
        CRABKING_MOB_KNIGHT = "This shell be quite the challenge.",
        CRABKING_CANNONTOWER = "I knew there was mortar these crabs.",
        CRABKING_ICEWALL = "This is between me and the crab.",

        SALTLICK_IMPROVED = "Just looking at it makes me thirsty.",

        OFFERING_POT =
        {
            GENERIC = "It's so sad and kelp-less...",
            SOME_KELP = "I think I could fit some more kelp in there.",
            LOTS_OF_KELP = "Kelpious amounts of seaweed!",
        },

        OFFERING_POT_UPGRADED =
        {
            GENERIC = "It's so sad and kelp-less...",
            SOME_KELP = "I think I could fit some more kelp in there.",
            LOTS_OF_KELP = "Kelpious amounts of seaweed!",
        },

        MERM_ARMORY = "It says \"Mermfolk Ownlee.\"",
        MERM_ARMORY_UPGRADED = "It says \"Mermfolk Ownlee.\"",
        MERM_TOOLSHED = "I don't think I'll find anything scientific in there.",
        MERM_TOOLSHED_UPGRADED = "I don't think I'll find anything scientific in there.",
        MERMARMORHAT = "It won't fit me. It's a merm helmet.",
        MERMARMORUPGRADEDHAT = "It won't fit me. It's a merm helmet.",
        MERM_TOOL = "It does so much, badly.",
        MERM_TOOL_UPGRADED = "This tool looks a little fishy.",

        WURT_SWAMPITEM_SHADOW = "Dreadful... but don't tell her I said that.",
        WURT_SWAMPITEM_LUNAR = "Looking at it makes my head feel funny.",

        MERM_SHADOW = "Just a shadow of their former self.",
        MERMGUARD_SHADOW = "Just a shadow of their former self.",

        MERM_LUNAR = "The next phase of merm evolution.",
        MERMGUARD_LUNAR = "The next phase of merm evolution.",

        -- Rifts 4

        SHADOW_BEEF_BELL = "It's a dead ringer for my old beefalo bell.",
        SADDLE_SHADOW = "It reminds me of something. Ugh.",
        SHADOW_BATTLEAXE = "Yikes! I'd rather bury this hatchet.",
        VOIDCLOTH_BOOMERANG = "What's the return policy?",
		ROPE_BRIDGE_KIT = "This will keep us in suspense!",
		GELBLOB =
		{
			GENERIC = "'Ick' is right!",
			HAS_ITEM = "Oh, that's where I left it.",
			HAS_CHARACTER = "Someone's in a sticky situation.",
		},
        RABBITKING_AGGRESSIVE = "It has a hare-trigger temper!",
        RABBITKING_PASSIVE = "All hail the bun-evolent one!",
        RABBITKING_LUCKY = "I should capture it for science!",
        RABBITKINGMINION_BUNNYMAN = "They're hoppin' mad!",
        ARMOR_CARROTLURE = "I like a tight-knit bunch.",
        RABBITKINGHORN = "The rabbits dig music.",
        RABBITKINGHORN_CHEST = "I'll use it now and den.",
        RABBITKINGSPEAR = "This will give a good thumpin'.",
        RABBITHAT = "It'll put hare on your head.",
        WORM_BOSS = "It's a big worm!",

        STONE_TABLE = -- Shared between the round and square tables.
        {
            GENERIC = "I use tables periodically.",
            HAS_ITEM = "I use tables periodically.",
        },

        STONE_CHAIR =
        {
            GENERIC = "I'd like to sit on that... rockin' chair!",
            OCCUPIED = "Somebody else is sitting on that.",
        },

        CARPENTRY_BLADE_MOONGLASS = "Razor-sharp, like my mind!",

        CHEST_MIMIC_REVEALED = "Horrible! Definitely horrible!",

        GELBLOB_STORAGE = {
            GENERIC  = "Looks empty.",
            FULL = "It's keeping it... fresh?",
        },
        GELBLOB_STORAGE_KIT = "I'll preserve my judgement.",
        GELBLOB_BOTTLE = "I tend to keep things bottled up.",

        PLAYER_HOSTED =
        {
            GENERIC = "They're occupied.",
            ME = "I'm beside myself.",
        },

        MASK_SAGEHAT = "Looking sharp.",
        MASK_HALFWITHAT = "Seems a bit dull.",
        MASK_TOADYHAT = "Should I just play along?",

        SHADOWTHRALL_PARASITE = "It makes my brain itch.",

        PUMPKINCARVER = "Who's up for a gourd time?",
		SNOWMAN =
		{
			GENERIC = "It's snow laughing matter!",
			SNOWBALL = "Someone knew their roll!",
		},
        SNOWBALL_ITEM = "Not throwing this chance away...",

        -- Year of the Snake
        YOTS_SNAKESHRINE =
        {
            GENERIC = "It's bursting with promise!",
            EMPTY = "It has a monstrous appetite.",
            BURNT = "Willow!",
        },
        YOTS_WORM = "It comes from lesser depths.",
        YOTS_LANTERN_POST = 
        {
            GENERIC = "It's post to be there.",
            BURNT = "It's post post",
        },
        YOTS_LANTERN_POST_ITEM = "Where's it post to go?",
        CHESSPIECE_DEPTHWORM  = "It's a worm, figures.",

        -- Meta 5
        GHOSTLYELIXIR_LUNAR = "Ah yes. Very science-y.",
        GHOSTLYELIXIR_SHADOW = "Ah yes. Very science-y.",

		SLINGSHOTMODKIT = "Walter's really giving it his best shot.",
		SLINGSHOT_BAND_PIGSKIN = "Walter's really giving it his best shot.",
		SLINGSHOT_BAND_TENTACLE = "Walter's really giving it his best shot.",
		SLINGSHOT_BAND_MIMIC = "Walter's really giving it his best shot.",
		SLINGSHOT_FRAME_BONE = "Walter's really giving it his best shot.",
		SLINGSHOT_FRAME_GEMS = "Walter's really giving it his best shot.",
		SLINGSHOT_FRAME_WAGPUNK_0 = "Walter's really giving it his best shot.",
		SLINGSHOT_FRAME_WAGPUNK = "Walter's really giving it his best shot.",
		SLINGSHOT_HANDLE_STICKY = "Walter's really giving it his best shot.",
		SLINGSHOT_HANDLE_JELLY = "Walter's really giving it his best shot.",
		SLINGSHOT_HANDLE_SILK = "Walter's really giving it his best shot.",
		SLINGSHOT_HANDLE_VOIDCLOTH = "Walter's really giving it his best shot.",

		WOBY_TREAT = "I think I'm barking up the wrong tree with this snack.",
		BANDAGE_BUTTERFLYWINGS = "This bandage is really winging it.",
		PORTABLEFIREPIT_ITEM = "Finally, fire on the go! Patent pending.",
        SLINGSHOTAMMO_CONTAINER = "It's full of potential... energy!",

        ELIXIR_CONTAINER = "That's more of a mortician's bag than a basket.",
        GHOSTFLOWERHAT = "This makes me thirsty.",
        WENDY_RESURRECTIONGRAVE = "Strangely reassuring!",
        GRAVEURN =
        {
            GENERIC = "This urn has a lack of spirit.",
            HAS_SPIRIT = "This spirit has urned a new home!",
        },

        SHALLOW_GRAVE = "Better you than me.",
        THULECITEBUGNET = "Anyone catch the latest buzz?",

        -- Deck of Cards
        DECK_OF_CARDS = "Are we playing with a full deck?",
        PLAYING_CARD = "It's fifty-one short of a deck.",
        BALATRO_MACHINE = "I'm game for a game.",

		-- Rifts 5
		GESTALT_CAGE =
		{
			GENERIC = "Drat, empty.",
			FILLED = "It's occupied.",
		},
		WAGBOSS_ROBOT_SECRET = "How intriguing!",
        WAGBOSS_ROBOT = "Fascinating!",
        WAGBOSS_ROBOT_POSSESSED = "Has anyone tried resetting it?",
		WAGBOSS_ROBOT_LEG = "It withstood for a while!",
		ALTERGUARDIAN_PHASE1_LUNARRIFT = "You look the same but different.",
		ALTERGUARDIAN_PHASE1_LUNARRIFT_GESTALT = "This must be the one he wants.",
        ALTERGUARDIAN_PHASE4_LUNARRIFT = "Haven't you broken enough science?!",
		WAGDRONE_ROLLING =
        {
            GENERIC = "They just drone on and on.",
            INACTIVE = "We should take it for a whirl.",
            DAMAGED = "I could repair it or harvest for parts.",
            FRIENDLY = "Spin it to win it!",
        },
        WAGDRONE_FLYING =
        {
            GENERIC = "Like a bot out of hell.",
            INACTIVE = "We should take it for a whirl.",
            DAMAGED = "It's too damaged to fix but I can salvage the parts.",
        },
		WAGDRONE_PARTS = "Now I can put a positive spin on things.",
		WAGDRONE_BEACON = "This will help keep things contained.",

        WAGPUNK_WORKSTATION = "Let's get to work!",
        WAGPUNK_LEVER = "It's a good time to switch things up.",
        WAGPUNK_FLOOR_KIT = "What is this floor?",
        WAGPUNK_CAGEWALL = "Wall or nothing!",

		WAGSTAFF_ITEM_1 = "Strange, this glove is not a projection.",
		WAGSTAFF_ITEM_2 = "This clipboard is... real.",

        HERMITCRAB_RELOCATION_KIT = "The crab's new home will be pitcher perfect.",

        WANDERINGTRADER =
        {
            REVEALED = "If we trade, will we beef friends?",
            GENERIC = "What a strange looking beefalo.",
        },

        GESTALT_GUARD_EVOLVED = "These ones have an explosive personality.",
        FLOTATIONCUSHION = "Oh, buoyancy!",
        LUNAR_SEED = "This formed part of its crown.",

        -- rifts5.1
        WAGBOSS_ROBOT_CONSTRUCTIONSITE = "Keeping it under wraps for now.",
        WAGBOSS_ROBOT_CONSTRUCTIONSITE_KIT = "Big automatons really do come in small packages.",
        WAGBOSS_ROBOT_CREATION_PARTS = "It comes in pieces!",
        MOONSTORM_STATIC_CATCHER = "There's nothing inside.",
        COOLANT = "It's bubbling with possibility!",

        FENCE_ELECTRIC = {
            LINKED = "Aw, it found a connection.",      --NOTE: the fence post is fully linked to two other posts
            GENERIC = "It is not functional as a standalone unit.",           --NOTE: no links or electricity, just boring ol fence post
        },
        FENCE_ELECTRIC_ITEM = "It's not a tree, but it must be planted.",

        MUTATEDBIRD = "I suppose it's a rare bird.",

        BIRDCORPSE =
        {
            GENERIC  = "I call fowl.", --witnessing the corpse
            BURNING  = "That's what I call a firebird.", --when its burning
            REVIVING = "It's becoming a new species!", --when its mutating and being revived
        },

        BUZZARDCORPSE = {
            GENERIC  = "I call fowl.", --witnessing the corpse
            BURNING  = "That's what I call a firebird.", --when its burning
            REVIVING = "It's becoming a new species!", --when its mutating and being revived
        },

        MUTATEDBUZZARD_GESTALT = {
            GENERIC = "I admire its dead-ication.", -- Generic string
            EATING_CORPSE = "Don't mind me, just carrion eating.", -- Eating from a fresh corpse (might be from the players kill or another creatures kill)
        },

        -- Rifts 6

        SHADOWTHRALL_CENTIPEDE = {
            HEAD = "Heads or heads?", --The head segment
            BODY = "Dreadful!", --The body segment
            FLIPPED = "Bottoms up!", --When it's flipped over (either head or body segment)
        },

        TREE_ROCK =
		{
			BURNING = "It looks a little hot under the collar.", --It's vines are burning, it will collapse
			CHOPPED = "It lacks support.", --It's 'chopped', so the rock fell
			GENERIC = "Looks vine to me.", --Rock is still on tree
		},

        -- NOTE: Unsure about HOT and COLD, just do GENERIC, GAS, MIASMA for now!
        CAVE_VENT_ROCK =
        {
            GENERIC = "I'm not sure which way it vent.", -- Not ventilating anything
            HOT     = "Things are really heating up.", -- Ventiliating hot air, making the area warm
            GAS     = "That's exhausting.", -- Ventiliating Toadstools gas fumes and spores
            MIASMA  = "What about miasma?", -- Ventiliating the shadow rift miasma
        },
        CAVE_FERN_WITHERED = "It's a withered fern.",
        FLOWER_CAVE_WITHERED = "It's dim bulb.",

		ABYSSPILLAR_MINION =
		{
			GENERIC = "I'm glad it's just a statue.", --off, looks like decor/statue
			ACTIVATED = "How unoriginal!", --turned on and hopping over puzzle pillars
		},
		ABYSSPILLAR_TRIAL = "I've got some pull around here.",

        VAULT_TELEPORTER =
        {
            GENERIC = "This piece really moves me.",
            BROKEN = "It's broken.",
            UNPOWERED = "It needs power.",
        },
		VAULT_TELEPORTER_UNDERCONSTRUCTION = "\"This Waymark is under development for a future update.\"",
		VAULT_ORB = "I think this plays a roll.",
        VAULT_LOBBY_EXIT = "If I tied a rope, I could climb back out.",
		VAULT_CHANDELIER_BROKEN = "Light's out.",

		ANCIENT_HUSK = "Something bad happened here.",
		MASK_ANCIENT_HANDMAIDHAT = "I wouldn't bug her.",
		MASK_ANCIENT_ARCHITECTHAT = "I don't see the resemblance.",
		MASK_ANCIENT_MASONHAT = "It looks heavier than the others.",

        TREE_ROCK_SEED = "It's a seed.",
        TREE_ROCK_SAPLING = "It had a rocky start.",

        -- Rifts 6.1
        OCEANWHIRLBIGPORTALEXIT = "I sea debris.", -- The flotsam pickable not the waterfall.

		VAULT_TORCH =
		{
			GENERIC = "Is that a light switch?",
			BROKEN = "The switch looks broken.", --the torch still functions, just the lever is broken
		},

        CAVE_VENT_MITE =
		{
			DEAD = "Out of gas!",
			GENERIC = "What mite it be?",
			SLEEPING = "Careful, it mite wake up.",
            VENTING = "It's fuming mad!", -- in the shield state and venting out gasses
        },

		--Hallowed Nights 2025

		PUMPKINHAT =
		{
			GENERIC = "That's a hollow expression.",
			UNCARVED = "It's no gourd to wear without a face.",--can't wear it unless it's carved.
		},

        PENGUINCORPSE =
		{
            GENERIC  = "I call fowl.", --witnessing the corpse
            BURNING  = "That's what I call a firebird.", --when its burning
            REVIVING = "It's becoming a new species!", --when its mutating and being revived
		},
        SPIDERCORPSE =
		{
			GENERIC = "Ewwww!",
			BURNING = "Much better.",
			REVIVING = "This is all wrong.",
		},
        SPIDERQUEENCORPSE =
		{
			GENERIC = "Eww! I feel sick.",
			BURNING = "Much better.",
			REVIVING = "This is not good.",
		},
        MERMCORPSE =
		{
			GENERIC = "A merm has died.",
			BURNING = "That smell is the worst.",
			REVIVING = "Dead merm waking!",
		},
        GENERIC_CORPSE = -- A generic set of lines for ANY corpse, until they get their own unique lines at least.
        {
            GENERIC = "It's definitely dead.",
            BURNING = "No coming back from that.",
            REVIVING = "Many unhappy returns.",
        },

		--Winter's Feast 2025

		W_RADIO = "Hm. There's a lot of science here.",

		HERMITHOTSPRING  =
        {
            BOMBED = "The perfect formula for relaxing.",
            GENERIC = "If only I could soak my weary bones.",
            EMPTY = "Where's the water?",
        },
		HERMITHOTSPRING_CONSTR = "It's under construction.",
		MEATRACK_HERMIT_MULTI = --talk to vito; want to reuse MEATRACK, but less meat focused; more fish/tea
        {
            DONE = "Jerky time!",
            DRYING = "Drying takes time.",
            DRYINGINRAIN = "Drying takes even longer in rain.",
            GENERIC =  "These really are drying times.",
            BURNT = "The rack got dried.",
            DONE_NOTMEAT = "In laboratory terms, we would call that \"dry\".",
            DRYING_NOTMEAT = "Drying things is not an exact science.",
            DRYINGINRAIN_NOTMEAT = "Rain, rain, go away. Be wet again another day.",
            DONE_SALT = "Sodium salty.",
			ABANDONED = "It dried its best.",
        },
		HERMITHOUSE_ORNAMENT = "How chiming.",
		HERMITHOUSE_LAUNDRY = "Should I say something, or is it unmentionable?",

        PETALS_DRIED = "Nice dry.",
        PETALS_EVIL_DRIED = "Nice dry.",
        FOLIAGE_DRIED = "Nice dry.",
        SUCCULENT_PICKED_DRIED = "Nice dry.",
        FIRENETTLES_DRIED = "Nice dry.",
        TILLWEED_DRIED = "Nice dry.",
        MOON_TREE_BLOSSOM_DRIED = "Nice dry.",
        FORGETMELOTS_DRIED = "Nice dry.",

        HERMITCRABTEA_PETALS = "Mmmm, sweet sereni-tea.",
        HERMITCRABTEA_PETALS_EVIL = "Insani-tea!",
        HERMITCRABTEA_FOLIAGE = "Don't worry, I won't go crazy with it.",
        HERMITCRABTEA_SUCCULENT_PICKED = "I should save it for desert.",
        HERMITCRABTEA_FIRENETTLES = "It should come with a warming label.",
        HERMITCRABTEA_TILLWEED = "Let's raise a little health!",
        HERMITCRABTEA_MOON_TREE_BLOSSOM = "I don't mean to wane, but it's kind of waxy.",
        HERMITCRABTEA_FORGETMELOTS = "It really melts away my madness.",
        SHELLWEAVER = "I salt to make something useful.",
        ICESTAFF2 = "It comes with a freeze upgrade!",
        ICESTAFF3 = "Even more powerful, icy.",
        NONSLIPGRIT = "It's quite gripping!",
        NONSLIPGRITBOOSTED = "Now we're really gaining some traction!",
        DESICCANT = "Just dry and dry again!",
        DESICCANTBOOSTED = "It leaves me high and dry!",
        HERMITCRAB_SHELL = "Shell we go to Pearl's?",
        SALTY_DOGHAT = "It only comes with a friend-ship.",
        SALTY_DOG = "Who's a proud little seal pup?",

        HERMITCRAB_TEASHOP =
        {
            GENERIC = "The shop is emp-tea.", -- Inactive state, no Pearl inside.
            ACTIVE = "Tea time!", -- Active, Pearl is inside, can buy from her
            BREWING = "I paid a steep price.", -- A trade just happened and she's brewing the tea!|
            BURNT = "Her shop is toast.", -- burnt strings.
        },

        FISHMEAT_DRIED = "That fish is a real jerk.",
        FISHMEAT_SMALL_DRIED = "That fish is a real jerk.",

        HERMITCRAB_LIGHTPOST = -- Similar to YOTS_LANTERN_POST
        {
            GENERIC = "They really lighten the mood.",
            ABANDONED = "It's so sad, I can't stand it.",
        },
        HERMITCRAB_LIGHTPOST_ITEM = "Let's string together some ambiance.",

        -- Year of the Clockwork Knight

        YOTH_KNIGHTSHRINE =
        {
            GENERIC = "I was shrine my best.", -- Has an offering of either gears, wires or doodad.
            EMPTY = "It gives the colt shoulder unless I offer it something.", -- No offering. Character should hint at it wanting an offering.
            BURNT = "It's not a donkey, but it's definitely an ash.", -- Burnt.
        },

        MASK_PRINCESSHAT = "Hay, princess!",
        COSTUME_PRINCESS_BODY = "Ignore the neigh-sayers.",

        PLAYBILL_THE_PRINCESS_YOTH = "Hoof you seen this one yet?",

        KNIGHT_YOTH =
        {
            GENERIC = "Quit horsin' around!", -- Generic quote. It's aggressive.
            FOLLOWING = "Good knight!", -- Following the character examining
            FOLLOWING_OTHER = "Who's in charge? Have you herd?", -- Following another character or mannequin
        },

        YOTH_KNIGHTHAT = "Will I look like a foal?",
        ARMOR_YOTH_KNIGHT = "I'm saddled with questions.",
        HORSESHOE = "It would behoove me to keep this.",
        YOTH_LANCE = "Hm, can't say I lance-a-lot.",

        FLOATINGLANTERN =
        {
            DEFLATED = "Admit deflate!", -- Depleted and on the ground
            HELD = "The trick is to let it go.", -- In the players inventory
            GENERIC = "There we glow!", -- Floating in the sky!
        },

        YOTH_KNIGHTSTICK = "I'm hot to trot!",
        YOTH_CHAIR_ROCKING_ITEM = "It's a rocky ride!", -- The chair itself uses WOOD_CHAIR inspect states.

		-- Meta 6

		WX78_DRONE_SCOUT = "So far, so good.",
		WX78_DRONE_DELIVERY = "A freight it will get lost!",
		WX78_DRONE_ZAP = "It uses current technology.",
		WX78_DRONE_ZAP_REMOTE =
		{
			GENERIC = "It controls remotely? It's a.... Detached Telecommand Apparatus!",
			CANUSE = "only_used_by_wx78",
		},

        -- All other characters but Wx-78 share one quote.
        WX78MODULE_RADAR = "So much science packed into one tiny gizmo.",
        WX78MODULE_STACKSIZE = "So much science packed into one tiny gizmo.",
        WX78MODULE_DIGESTION = "So much science packed into one tiny gizmo.",
        WX78MODULE_SCREECH = "So much science packed into one tiny gizmo.",
        WX78MODULE_LIGHT2 = "So much science packed into one tiny gizmo.",
        WX78MODULE_SHIELDING = "So much science packed into one tiny gizmo.",
        WX78MODULE_SPIN = "So much science packed into one tiny gizmo.",
		WX78MODULE_CHESS = "So much science packed into one tiny gizmo.",

        WX78_INVENTORYCONTAINER =
        {
            HELD = "only_used_by_wx78", -- Held, and working as a container
			NOPOWER = "only_used_by_wx78", -- Held but can't open due to wx charge level too low
            GENERIC = "Finite like that.", -- It was dropped, treat it as if its broken down, and is rummagable
        },

        WX78_FOODBRICK =
        {
            WET = "It's a moist try!",
            GENERIC = "It's too hard to eat.",
        },

        WX78_BACKUPBODY =
        {
            GENERIC = "Practical immortality through engineering!", -- We are examining a claimed body belonging to a WX. We can use their display name if we want to.
            UNCLAIMED = "only_used_by_wx78", -- We are examining an unclaimed body.
            VIEWERS_BODY = "only_used_by_wx78", -- We (WX) are examining our own body.
        },

        WX78_POSSESSEDBODY = "You're not yourself lately!",

        WX78_GESTALTTRAPPER = "What possessed WX to do this?",

        SHADOW_HEART_VEIN = "A vein attempt to be useful.",

        WX78_SHADOWDRONE_DEBUFFER = "It's a keen observer.",
        WX78_SHADOWDRONE_HARVESTER = "A collector in WX's collection.",

        -- Rifts 7
        STALKER_NPC = "We've agreed to let bygones be bygones.",

        MITEGLAND =
        {
            GENERIC = "I guess those mites weren't just full of hot air.",
            COLD = "It's gone cold.",
        },
        MITEGLAND_COOKED = "I cooked it... but do I really want to eat it?",

        BROKEN_FUMAROLETOOLITEM = "If I get it hot enough, I could melt the pieces back together.", -- character should comment that they could melt the pieces back together by heating it.
        FUMAROLEAXE =
		{
			GENERIC = "It's cold and brittle.", -- This is the coldest state, the heat tool is about to break and shatter into the broken state if used a bit more, there are visible cracks.
			LUKEWARM = "I think it's losing steam.", -- The next state, its lukewarm, no cracks.
			WARM = "It's all warmed up!", -- It's starting to get red hot, it's a bit more efficient in the action it does, and keeps the player cozy.
			HOT = "It's a hot commodity.", -- SUPER HOT, it's very efficient in the action it does, e.g. the axe fells trees in half the hits needed, keeps the player cozy, maybe too cozy! (e.g. overheat in summer)
		},

        FUMAROLEPICKAXE =
		{
			GENERIC = "It's cold and brittle.", -- This is the coldest state, the heat tool is about to break and shatter into the broken state if used a bit more, there are visible cracks.
			LUKEWARM = "I think it's losing steam.", -- The next state, its lukewarm, no cracks.
			WARM = "It's all warmed up!", -- It's starting to get red hot, it's a bit more efficient in the action it does, and keeps the player cozy.
			HOT = "It's a hot commodity.", -- SUPER HOT, it's very efficient in the action it does, e.g. the axe fells trees in half the hits needed, keeps the player cozy, maybe too cozy! (e.g. overheat in summer)
		},

        FUMAROLEHAMMER =
		{
			GENERIC = "It's cold and brittle.", -- This is the coldest state, the heat tool is about to break and shatter into the broken state if used a bit more, there are visible cracks.
			LUKEWARM = "I think it's losing steam.", -- The next state, its lukewarm, no cracks.
			WARM = "It's all warmed up!", -- It's starting to get red hot, it's a bit more efficient in the action it does, and keeps the player cozy.
			HOT = "It's a hot commodity.", -- SUPER HOT, it's very efficient in the action it does, e.g. the axe fells trees in half the hits needed, keeps the player cozy, maybe too cozy! (e.g. overheat in summer)
		},

        FUMAROLESHOVEL =
		{
			GENERIC = "It's cold and brittle.", -- This is the coldest state, the heat tool is about to break and shatter into the broken state if used a bit more, there are visible cracks.
			LUKEWARM = "I think it's losing steam.", -- The next state, its lukewarm, no cracks.
			WARM = "It's all warmed up!", -- It's starting to get red hot, it's a bit more efficient in the action it does, and keeps the player cozy.
			HOT = "It's a hot commodity.", -- SUPER HOT, it's very efficient in the action it does, e.g. the axe fells trees in half the hits needed, keeps the player cozy, maybe too cozy! (e.g. overheat in summer)
		},

        FUMAROLE_FARM_HOE =
		{
			GENERIC = "It's cold and brittle.", -- This is the coldest state, the heat tool is about to break and shatter into the broken state if used a bit more, there are visible cracks.
			LUKEWARM = "I think it's losing steam.", -- The next state, its lukewarm, no cracks.
			WARM = "It's all warmed up!", -- It's starting to get red hot, it's a bit more efficient in the action it does, and keeps the player cozy.
			HOT = "It's a hot commodity.", -- SUPER HOT, it's very efficient in the action it does, e.g. the axe fells trees in half the hits needed, keeps the player cozy, maybe too cozy! (e.g. overheat in summer)
		},

        -- This trap is a cluster of rocks gets heated and deals fire damage to creatures (including players!) on top
        TRAP_FUMAROLE =
        {
            HELD = "They're burning a hole in my pocket!", -- When held in the inventory.
            GENERIC = "They're not very effective when they're cold.", -- Coldest state, the trap is ineffective.
            WARM = "It's cooled off, but it could still do some damage.", -- Warm, a bit red hot, it does some damage.
            HOT = "I wouldn't want to hotfoot across that.", -- Super hot, it's doing full fire damage.
        },

        HEALINGSALVE_FUMAROLE = "It beats the heat.",

		VAULT_PILLAR_GUARD = "We might've gotten off to a rocky start...",
		VAULT_PILLAR_GUARD_CRAFTED = "Nothing gets past this guy!",
		VAULT_PILLAR_GUARD_DORMANT = "It's a tower.",
		VAULT_PILLAR_GUARD_DORMANT_CRAFTED = "It just needs a spark of inspiration!",
		VAULT_PILLAR_GUARD_CONSTR = "What else does it need?",
		VAULT_PILLAR_GUARD_CONSTR_PLANS = "I need a good spot to place this.",
		VAULT_CRAWLER =
		{
			GENERIC = "It just had to drop in, right when I was on a roll!",
			SOCKETED = "Fits like a bulb!",
		},

        VAULT_DECON_DOOR = "Is it meant to keep something in, or keep something out?",
        VAULT_DECON_MISTER = "How mysterious...",
		VAULT_KEY_ACTIVATOR = "There's an idea that's sparked in my mind...",
		VAULT_CRAWLER_LEVER = "It's just a mysterious lever, what's the worst that could happen?",
        VAULT_KEY = "Did I finally find the key to going home?",
        VAULT_KEY_PEDESTAL =
        {
            GENERIC = "There's the key to it all.", -- Keystone is on it, ready to take
            PICKED = "It's empty.", -- No more keystone on it, we already took it, or someone else did.
        },
        VAULT_ORB_REFINED = "It really moves me.",
        VAULT_PILLAR_GUARD_PIECE = "This must be an important piece of that walking tower.",
        VAULT_REFINER_PEDESTAL = "This technology is ancient!",

        VAULT_COMPASS =
        {
            GENERIC = "Nothing compass to this.", -- Pointing us to the teleporters leading to the key room
            NOTVAULT = "It doesn't seem to work here.", -- We're not in the vault, so its in an ineffective state.
            KEYROOM = "It was leading me to this room.", -- We're already in the key room! Compass marker is in a success state.
        },

        CEILING_ROPE = "It's a climbing rope.",
        VAULT_KEY_EXIT = "I can't tie a rope here.",--There's no where to tie a rope. Exit, but no re-entry.

        -- Crow Carnival 2026

        CARNIVALGAME_GOLFGAME_KIT_EASY = "The physics should be forgiving here.",
        CARNIVALGAME_GOLFGAME_KIT_MEDIUM = "I'll give it a shot.",
        CARNIVALGAME_GOLFGAME_KIT_HARD = "This may require more calculation.",
        CARNIVALGAME_GOLFGAME_KIT_DIY = "Hm, there must be a formula to the perfect mini-golf course.",

        CARNIVALGAME_GOLF_TEE =
        {
            GENERIC = "It needs a token to get this par-tee started!",  -- Ready to take a game token, reference other carnival game strings
            PLAYING = "A game is in play.", -- The game is active and in play
            INACTIVE = "It's a hole issue.", -- The game token slot is covered, due to the course not being fully complete (e.g. hole marker isn't placed)
        },
        CARNIVALGAME_GOLF_HOLE = "I'll putt the ball right in there.",

        CARNIVALGAME_GOLF_TEE_KIT = "Where to begin?",
        CARNIVALGAME_GOLF_HOLE_KIT = "Where to end?",

        CARNIVALGAME_GOLFCLUB = "Putter up!",
        CARNIVALGAME_GOLFBALL = "I've seen you round here!",

        CARNIVALGAME_GOLFPROP_FENCE = "There's no getting around that.",

        CARNIVALGAME_GOLFPROP_SPINNER = "It's really turning things around.", -- All 4 spin plates(size/rotation) use the same inspect
        CARNIVALGAME_GOLFPROP_CUTOUT = "It's just in the way.", -- All 10 prop wood cutouts use the same inspect
        CARNIVALGAME_GOLFPROP_MOVINGWALL = "The obstacle has its ups and downs.", -- All colored moving walls use this space inspect

        CARNIVALGAME_GOLFPROP_WORMHOLE = "I wish I could study how the two ends connect, but it might be gross.", -- a fake wormhole, that lets the ball travel to another random wormhole

        CARNIVALGAME_GOLFPROP_SPRING = "And they say there's no such thing as a free launch!", -- spring that pops up to launch the ball

        CARNIVALGAME_GOLFPROP_FAN = "I'm not blown away by it.", -- fan that blows wind and pushes in a direction

        -- Rifts 8

        ROCKY_BOSS =
        {
            GENERIC = "It really cuts to the chase!",
            BOULDER = "It's bolder than a boulder.", -- in boulder form
            ACID = "Something's happening to its shell.",
        },
		ROCKY_BOSS_SHADOW = "Is that even a shell anymore?",
        BAT_BOSS =
        {
            GENERIC = "It has a rather draining personality!",
            ACID = "Glow and behold! The acid has driven it mad!",
        },
		BAT_BOSS_SHADOW = "Maybe it's a differnt breed.",

        BATBOSSCAVE =
        {
            GENERIC = "I think I see something inside.", -- boss bat is inside,
            VACANT = "Nobody's home?", -- boss bat is not inside anymore
        },

        WORM_BOSS_SHADOW = "It's too big to hide in shadow.",

        ARMOR_ROCKY = "I'll be the lob in these parts!",
        BAT_BOSSCORPSEHAT = "It makes me uncomfortable.",

        ATRIUM_RITUAL_ORGAN_ROCKY =
        {
            GENERIC = "This claw is special.",
            IN_RITUAL = "The offering has been made.", -- it's floating as part of the ritual circle (can reuse same string for all IN_RITUAL)
        },
        ATRIUM_RITUAL_ORGAN_BAT =
        {
            GENERIC = "This screams disgusting.",
            IN_RITUAL = "The offering has been made.", -- it's floating as part of the ritual circle (can reuse same string for all IN_RITUAL)
        },
        ATRIUM_RITUAL_ORGAN_WORM =
        {
            GENERIC = "That's offal important.",
            IN_RITUAL = "The offering has been made.", -- it's floating as part of the ritual circle (can reuse same string for all IN_RITUAL)
        },

		CHARLIE_BOSS = "This is bad.",
		SHROUDEN =
		{
			GENERIC = "There is no scientific explanation for that.",
			PUDDLE = "I suppose I should... go for the eye!",
		},

        CHARLIEARENA_SPIKE = "What a fascinating if not terrifying rock formation.",

        KING_CANE =
        {
            GENERIC = "It's fully staffed.", -- has a gem slotted in
            EMPTY = "It needs a gem.", -- can socket a gem inside (can be heavy on hint)
        },
        QUEEN_TORCH = "What a peculiar flame.",
        
        CHARLIEARENA_TELEPORTER = "I'd better take everything with me.",

        MASK_CHARLIE_BOSSHAT = "I think it's her... face.",

        -- Halloween 2026
		FRANKEN_PIG = "Has he done something different with his hair?",
		MUMMY_MERM = "Mummy!!",
		VAMPIRE_BUNNY = "That bunnyman is looking a little batty.",
        LEAFPILE = "I should sweep that up.",
        PUMPKIN_BOMB = "Well, that's one way to accelerate decomposition!", -- heavy and does knockback on its explosion, sends out pumpkin chunks on explode
        WITCHBROOM =
        {
            GENERIC = "A simple, yet effective cleaning apparatus!", -- normal version
            LIVING = "I always knew magic was a dirty business!", -- transformed into living log version, lets you "fly"
        },

		HALLOWEEN_ORNAMENT_7 = "Frankly, the stitching could use some work.", -- frankenswine
		HALLOWEEN_ORNAMENT_8 = "I always get so wrapped up in decorating!", -- mummy merm
		HALLOWEEN_ORNAMENT_9 = "I count this decoration among my favorites.", -- vampire bunnyman
		HALLOWEEN_ORNAMENT_10 = "The others have been hounding me to put this on the tree.", -- hound batilisk

        -- Winter's Feast 2026
        WINTERSFEASTCANDLE =
        {
            GENERIC = "This will be a night to remember.",
            UNLIT = "This candle needs some cheering up!",
            SUSPENDED = "Maybe it's too close to morning. I'll try earlier tomorrow night.", -- Keep in sync with WINTERSFEASTCANDLE_NOTIME.
            CAVE = "The candle won't light up down here.",
        },

        WINTERSFEASTBUG =
        {
            GENERIC = "You just had to chime in...",
            FRIENDLY = "Hi, humbug!",
        },

        WINTERSFEASTBUG_SHELL = "Shell of a noisy bug, that one.",
        WINTERSFEASTSTOCKING =
        {
            GENERIC = "Looks great on a tree!", -- empty stock, can have a hint to put it on tree
            FULL = "It's stuffed!", -- full of something (could be nice, or could be bad)
        },
        WINTERSFEASTPOKER = "A fine poker!",
        WINTERSFEASTBUG_ORNAMENT = "What a chiming ornament.",
        WINTERSFEASTBUG_BUGBELL = "I don't have much rhythm.",
        SINGINGSHELL_WINTERSFEASTBUG = "These bells will announce my passing... Wait, no...",
        SINGINGSHELL_WINTERSFEASTBUG_ITEM = "These bells will announce my passing... Wait, no...",

        HERMITCRABTEA_WINTERSFEAST = "Nothing like a cold drink in the winter.", -- winter exclusive tea that pearl sells, gives a buff to freeze enemies when attacking when drunk

        ARMOR_WINTERSFEASTBUG = "I like every ding about it.",
		ICESKATERHAT =
		{
			GENERIC = "I'll be lookin' real shark!",
			BROKEN = "I think it needs some ice.",
		},
		ICESKATER_WFHAT = "I don't mind being a little elf indulgent.",

        MAPSCROLL_WHIRLPOOL = "Hm, directions to a dangerous giant whirlpool.",
    },

    DESCRIBE_GENERIC = "It's a... thing.",
    DESCRIBE_TOODARK = "It's too dark to see!",
    DESCRIBE_SMOLDERING = "That thing is about to catch fire.",

    DESCRIBE_PLANTHAPPY = "What a happy plant!",
    DESCRIBE_PLANTVERYSTRESSED = "This plant seems to be under a lot of stress.",
    DESCRIBE_PLANTSTRESSED = "It's a little cranky.",
    DESCRIBE_PLANTSTRESSORKILLJOYS = "I might have to do a bit of weeding...",
    DESCRIBE_PLANTSTRESSORFAMILY = "It's my scientific conclusion that this plant seems lonely.",
    DESCRIBE_PLANTSTRESSOROVERCROWDING = "There are too many plants competing for this small space.",
    DESCRIBE_PLANTSTRESSORSEASON = "This season is not being kind to this plant.",
    DESCRIBE_PLANTSTRESSORMOISTURE = "This looks really dehydrated.",
    DESCRIBE_PLANTSTRESSORNUTRIENTS = "This poor plant needs nutrients!",
    DESCRIBE_PLANTSTRESSORHAPPINESS = "It's hungry for some good conversation.",

    EAT_FOOD =
    {
        TALLBIRDEGG_CRACKED = "Mmm. Beaky.",
		WINTERSFEASTFUEL = "Tastes like the holidays.",
    },

    WENDY_SKILLTREE_EASTEREGG = "only_used_by_wendy",
}
