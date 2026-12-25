local GLOBAL = GLOBAL
local require = GLOBAL.require
local STRINGS = GLOBAL.STRINGS

-- ==========================================
-- HELPER
-- ==========================================
local function InjectDescriptions(prefab_key, descriptions)
    for char, line in pairs(descriptions) do
        if STRINGS.CHARACTERS[char] ~= nil then
            if STRINGS.CHARACTERS[char].DESCRIBE == nil then
                STRINGS.CHARACTERS[char].DESCRIBE = {}
            end
            STRINGS.CHARACTERS[char].DESCRIBE[prefab_key] = line
        end
    end
end

-- ==========================================
-- CHARACTER SELECT & IDENTITY
-- ==========================================
STRINGS.CHARACTER_TITLES.wlom = "The Deep Defender"
STRINGS.CHARACTER_NAMES.wlom = "Wlom"
STRINGS.CHARACTER_DESCRIPTIONS.wlom = "*Quiet as the deep sea\n*Wields shadows to protect his friends\n*Tends a peaceful garden in the dark"
STRINGS.CHARACTER_QUOTES.wlom = "\"It's quieter in the dark... stay close, I'll keep you safe.\""
STRINGS.CHARACTER_SURVIVABILITY.wlom = "Slim"

STRINGS.CHARACTERS.WLOM = require("speech_wlom")
STRINGS.NAMES.WLOM = "Wlom"
STRINGS.SKIN_NAMES.wlom_none = "Wlom"
STRINGS.SKIN_DESCRIPTIONS.wlom_none = "The original form."

-- ==========================================
-- ACTIONFAIL STRINGS
-- ==========================================
STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.WLOM_TELEKINESIS = {
    NO_SANITY = "My head... hurts too much...",
    CANT_MOVE = "I can't move that...",
    TOO_FAR   = "It's too far away...",
}
STRINGS.CHARACTERS.WLOM.ACTIONFAIL.WLOM_TELEKINESIS = STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.WLOM_TELEKINESIS

STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.WLOM_SHIELD = {
    NO_SANITY   = "My head... hurts too much...",
    ON_COOLDOWN = "I need a moment...",
    TOO_FAR     = "It's too far away...",
}
STRINGS.CHARACTERS.WLOM.ACTIONFAIL.WLOM_SHIELD = STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.WLOM_SHIELD

STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.WLOM_MENTAL = {
    NO_SANITY   = "My head... hurts too much...",
    ON_COOLDOWN = "I need a moment...",
    TOO_FAR     = "It's too far away...",
    CANT_AFFECT = "Its mind won't budge...",
}
STRINGS.CHARACTERS.WLOM.ACTIONFAIL.WLOM_MENTAL = STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.WLOM_MENTAL

STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.WLOM_DRIFT = {
    NO_SANITY = "My head... hurts too much...",
}
STRINGS.CHARACTERS.WLOM.ACTIONFAIL.WLOM_DRIFT = STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.WLOM_DRIFT

STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.WLOM_SLOW = {
    NO_SANITY   = "My head... hurts too much...",
    ON_COOLDOWN = "I need a moment...",
    TOO_FAR     = "It's too far away...",
}
STRINGS.CHARACTERS.WLOM.ACTIONFAIL.WLOM_SLOW = STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.WLOM_SLOW

STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.WLOM_EXORCISM = {
    NO_SANITY   = "My head... hurts too much...",
    NO_DARKNESS = "I need more darkness for that...",
    NO_TARGETS  = "There are no phantoms nearby...",
    ON_COOLDOWN = "I need a moment...",
}
STRINGS.CHARACTERS.WLOM.ACTIONFAIL.WLOM_EXORCISM = STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.WLOM_EXORCISM

STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.WLOM_PACIFY = {
    NO_SANITY   = "My head... hurts too much...",
    ON_COOLDOWN = "I need a moment...",
    TOO_FAR     = "It's too far away...",
    CANT_SLEEP  = "I can't put that to sleep...",
}
STRINGS.CHARACTERS.WLOM.ACTIONFAIL.WLOM_PACIFY = STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.WLOM_PACIFY

-- ==========================================
-- ITEM & STRUCTURE NAMES / RECIPE DESCS
-- ==========================================
STRINGS.NAMES.WLOM_DARKNESS = "Darkness"

STRINGS.NAMES.WLOM_RIBBON = "Dark Ribbon"
STRINGS.RECIPE_DESC.WLOM_RIBBON = "A soft ribbon made from darkness."

STRINGS.NAMES.WLOM_CORBAT = "Dark Corbat"
STRINGS.RECIPE_DESC.WLOM_CORBAT = "A woven corbat made from darkness."

STRINGS.NAMES.WLOM_TREE = "Dark Tree"
STRINGS.NAMES.WLOM_TREE_SEED = "Dark Seed"
STRINGS.RECIPE_DESC.WLOM_TREE_SEED = "Make the start of a new garden."
STRINGS.NAMES.WLOM_TREE_SAPLING = "Dark Sapling"

STRINGS.NAMES.WLOM_FLOWER = "Shadow Flower"
STRINGS.NAMES.WLOM_FRUIT  = "Shadow Fruit"

STRINGS.NAMES.WLOM_SHIELD = "Glom Shield"
STRINGS.RECIPE_DESC.WLOM_SHIELD = "A shadow-forged shield that blocks incoming blows."

STRINGS.NAMES.WLOM_TREE_HUMONGOUS = "Great Dark Tree"

STRINGS.NAMES.WLOM_TREE_VINE = "Shadow fruit vine"

STRINGS.NAMES.WLOM_RITUAL_SHADOW = "Restless Shadow"

-- ==========================================
-- SURVIVORS EXAMINING WLOM
-- ==========================================
InjectDescriptions("WLOM", {
    GENERIC      = "A shadowy, manta-like fellow... Scientifically baffling, yet remarkably polite.",
    WILLOW       = "You're way too quiet and cold. Come sit by my fire before you freeze!",
    WOLFGANG     = "Is spooky flat sea-friend! Wolfgang was scared at first, but he is very gentle.",
    WENDY        = "He drifts through the gloom like a quiet wave... Abigail seems fond of him.",
    WX78         = "ABYSSAL SHADOW ORGANISM DETECTED. LOW ENERGY OUTPUT. MINIMALLY ANNOYING.",
    WICKERBOTTOM = "A terrestrial Mobula composed of benign shadow matter? Most extraordinary!",
    WOODIE       = "Quiet sort, eh? Moves smooth as a canoe on still water.",
    WAXWELL      = "Hmph. A shadow creature that doesn't answer to me... and looks like a fish, no less.",
    WATHGRITHR      = "A silent guardian fröm the darkest depths! Well met, shield-bearer!",
    WEBBER       = "Whoa, you look like a big, cozy manta ray! Wanna nap in the shade with us?",
    WINONA       = "Not much of a talker, huh? That's alright, kid. Glad to have you watching our backs.",
    WARLY        = "Mon ami, you look chilled to the bone! Let me fix you something warm and comforting.",
    WORTOX       = "Hyuyu! A gentle ray from shadows deep! Soft of voice and half asleep!",
    WORMWOOD     = "Dark floaty friend! Quiet... likes dirt and shade.",
    WURT         = "Ooh! Big dark sea-flapper! Not scary like tall shadow man, florp!",
    WALTER       = "Whoa! A real land-manta cryptid! Don't worry, Woby's friendly too!",
    WANDA        = "You move like you've got all the time in the world... I almost envy that.",
})

-- ==========================================
-- SURVIVORS EXAMINING WLOM'S ITEMS
-- ==========================================

-- WLOM_DARKNESS
InjectDescriptions("WLOM_DARKNESS", {
    GENERIC      = "It doesn't seem to whisper to me.",
    WILLOW       = "Ugh, cold and dark. It doesn't even want to catch fire.",
    WOLFGANG     = "Wolfgang does not like holding chilly shadow puff.",
    WENDY        = "A handful of quiet night, free from the usual torment.",
    WX78         = "STABILIZED DARK MATTER. UNUSABLE AS COMBUSTIBLE FUEL.",
    WICKERBOTTOM = "A remarkably calm cluster of shadow essence. Devoid of the usual hostility.",
    WOODIE       = "Feels cold through my mittens, eh?",
    WAXWELL      = "Curious. Pure shadow, yet completely lacking in malice or ambition.",
    WATHGRITHR      = "The still essence öf the abyss!",
    WEBBER       = "It's cold and squishy! Like a little piece of nighttime.",
    WINONA       = "Looks like soot, feels like a cool breeze. Beats me how it stays together.",
    WARLY        = "Definitely not something to toss into the crock pot.",
    WORTOX       = "A pinch of hush, a puff of gloom! Hyuyu!",
    WORMWOOD     = "Cold dark fluff. Feels sleepy.",
    WURT         = "Brrr! Cold shadow stuff. Tickles claws, florp.",
    WALTER       = "It's like holding a piece of the deep ocean at night!",
    WANDA        = "Quiet shadow. At least it isn't ticking or whispering.",
})

-- WLOM_RIBBON
InjectDescriptions("WLOM_RIBBON", {
    GENERIC      = "A ribbon woven out of literal darkness. Surprisingly soft.",
    WILLOW       = "Cute, I guess, if you're into gloomy accessories.",
    WOLFGANG     = "Is fancy dark bow! Too delicate for mighty Wolfgang.",
    WENDY        = "A soft ribbon of mourning... it feels oddly comforting.",
    WX78         = "DECORATIVE SHADOW TEXTILE. ZERO TACTICAL VALUE.",
    WICKERBOTTOM = "Intricately woven from shadow fibers. Quite soothing to the touch.",
    WOODIE       = "Bit fancy for a lumberjack, eh?",
    WAXWELL      = "Someone has an eye for dark tailoring. I approve.",
    WATHGRITHR      = "A banner öf velvet night!",
    WEBBER       = "Ooh, it's super soft! Like a dark silk blanket!",
    WINONA       = "Clean stitching, even if I've got no clue what the fabric is.",
    WARLY        = "Très chic! Soft and elegant in a quiet sort of way.",
    WORTOX       = "A silky strand of midnight! Hyuyu!",
    WORMWOOD     = "Soft dark leaf-string.",
    WURT         = "Pretty dark string! Soft on scales, florp.",
    WALTER       = "That's a neat ribbon! Feels kind of chilly, though.",
    WANDA        = "Soft and calming. A nice break from all the rushing around.",
})

-- WLOM_CORBAT
InjectDescriptions("WLOM_CORBAT", {
    GENERIC      = "A remarkably dapper shadow tie.",
    WILLOW       = "Look at Mr. Fancy Shadows over here.",
    WOLFGANG     = "Is tiny dark tie! Makes friend look very polite and important.",
    WENDY        = "Formal attire for a quiet, peaceful rest.",
    WX78         = "NECK ADORNMENT DETECTED. FUNCTIONALITY: NEGLIGIBLE.",
    WICKERBOTTOM = "A neatly knotted cravat fashioned from dark matter. Quite dignified.",
    WOODIE       = "Looks like someone's dressed for Sunday dinner, eh?",
    WAXWELL      = "Now that is proper attire. Impeccable taste.",
    WATHGRITHR      = "Garb fit för a nöble guardian öf the night!",
    WEBBER       = "Ooh, it looks super fancy! Like a little gentleman!",
    WINONA       = "Bit formal for roughing it out here, ain't it?",
    WARLY        = "Magnifique! One should always dress well when it is time to work.",
    WORTOX       = "Dressed to impress the shadows themselves! Hyuyu!",
    WORMWOOD     = "Fancy neck cloth.",
    WURT         = "Funny dark neck-thing. Looks important, florp.",
    WALTER       = "Looking sharp! Almost as neat as my Pine Pioneer neckerchief.",
    WANDA        = "Tidy and composed. No time wasted on sloppy knots.",
})

-- WLOM_TREE (los demás personajes solo ven un árbol oscuro; solo Wlom lee sus estados)
InjectDescriptions("WLOM_TREE", {
    GENERIC      = "A strange, shadowy tree. Its shade feels unusually peaceful.",
    WILLOW       = "A dark, creepy tree? Oh, that is *begging* to be torched.",
    WOLFGANG     = "Is big spooky dark tree. Gives Wolfgang goosebumps, but shade is nice.",
    WENDY        = "It blooms in the gloom, thriving where harsh sunlight cannot reach.",
    WX78         = "UNIDENTIFIED SHADOW FLORA. PHOTOSYNTHESIS METHOD: ERROR.",
    WICKERBOTTOM = "A fascinating botanical anomaly. It appears to draw sustenance from ambient shadow.",
    WOODIE       = "I dunno, Lucy... that tree feels too quiet to chop.",
    WAXWELL      = "Shadow taking root in the soil? That is a new trick.",
    WATHGRITHR      = "A tree sprung fröm the quiet halls öf Helheim!",
    WEBBER       = "It looks spooky, but its glowing flowers are really pretty!",
    WINONA       = "Never seen timber that dark before. Better leave it be.",
    WARLY        = "What an unusual tree! I wonder what kind of fruit it grows.",
    WORTOX       = "A shady tree for shady naps! Hyuyu!",
    WORMWOOD     = "Dark friend! Very quiet... likes the night.",
    WURT         = "Big purple shadow tree! Nice shade for scales, florp.",
    WALTER       = "That's definitely not in my tree identification guide!",
    WANDA        = "It grows at its own unhurried pace, untouched by the usual rush.",
})

-- WLOM_TREE_SEED
InjectDescriptions("WLOM_TREE_SEED", {
    GENERIC      = "A small, dark seed humming faintly with shadow.",
    WILLOW       = "A gloomy little seed. Probably pops nicely in a fire.",
    WOLFGANG     = "Is tiny spooky nut. Wolfgang will not eat it.",
    WENDY        = "A quiet promise of shadows yet to bloom.",
    WX78         = "SHADOW FLORA REPRODUCTIVE UNIT.",
    WICKERBOTTOM = "A dormant seed infused with shadow energy. It requires careful planting.",
    WOODIE       = "Looks like a pinecone that spent too long in the dark, eh?",
    WAXWELL      = "Planting shadows now? How quaint.",
    WATHGRITHR      = "The tiny heart öf a dark tree!",
    WEBBER       = "It's a little dark seed! Can we help plant it?",
    WINONA       = "Doesn't look like much yet, does it?",
    WARLY        = "Too shadowy for seasoning. Better to plant it.",
    WORTOX       = "Tuck it in the dirt and watch the gloom grow!",
    WORMWOOD     = "Dark baby! Needs cozy dirt!",
    WURT         = "Little dark seed. Put in ground, florp?",
    WALTER       = "A mystery seed! I wonder how big it gets.",
    WANDA        = "Give it enough time and it'll grow into something strange.",
})

-- WLOM_TREE_SAPLING
InjectDescriptions("WLOM_TREE_SAPLING", {
    GENERIC      = "A tiny dark sprout taking root.",
    WILLOW       = "Aww, a baby creepy tree. Still looks flammable.",
    WOLFGANG     = "Is baby spooky tree. Very small!",
    WENDY        = "A fragile shadow reaching up from the earth.",
    WX78         = "JUVENILE SHADOW FLORA. EASILY CRUSHABLE.",
    WICKERBOTTOM = "The early germination stage of that peculiar shadow tree.",
    WOODIE       = "Way too small to chop, eh?",
    WAXWELL      = "A budding little piece of darkness.",
    WATHGRITHR      = "Gröw ströng, little darkling!",
    WEBBER       = "Look how tiny it is! Grow big and tall!",
    WINONA       = "Just getting started. Give it a little elbow room.",
    WARLY        = "Patience, mon ami. Good things take time to sprout.",
    WORTOX       = "A tiny twig of twilight!",
    WORMWOOD     = "Little dark friend! Growing!",
    WURT         = "Baby shadow tree, florp.",
    WALTER       = "It's already sprouting! Nature is wild.",
    WANDA        = "It's got plenty of growing time ahead of it.",
})

-- WLOM_FLOWER
InjectDescriptions("WLOM_FLOWER", {
    GENERIC      = "A strangely pretty flower made of shadow.",
    WILLOW       = "Pretty in a moody way. Still wants to burn.",
    WOLFGANG     = "Is spooky purple flower. Smells... chilly.",
    WENDY        = "A bloom that belongs to the night. It suits me.",
    WX78         = "DARK ORGANIC BLOSSOM. MARGINALLY LESS OFFENSIVE THAN REGULAR FLOWERS.",
    WICKERBOTTOM = "A shadow-infused blossom. Its petals refract light in a most unusual manner.",
    WOODIE       = "Never seen a flower that color out in the woods.",
    WAXWELL      = "Delicate, dark, and surprisingly tasteful.",
    WATHGRITHR      = "A blössöm plucked fröm the twilight!",
    WEBBER       = "Ooh, it glows a little! It's super pretty!",
    WINONA       = "Not much for flowers, but that one's kinda neat.",
    WARLY        = "Delicate and fragrant, though perhaps not meant for the table.",
    WORTOX       = "A petal of dusk! Hyuyu, how lovely!",
    WORMWOOD     = "Pretty dark friend!",
    WURT         = "Pretty purple flower! Smells cool, florp.",
    WALTER       = "I should press this in my field guide!",
    WANDA        = "A fleeting little bloom of darkness.",
})

-- WLOM_FRUIT
InjectDescriptions("WLOM_FRUIT", {
    GENERIC      = "It looks eerie, but it smells surprisingly sweet.",
    WILLOW       = "Weird purple fruit. Tastes way better than it looks, I'll give it that.",
    WOLFGANG     = "Is juicy dark fruit! Makes Wolfgang's belly very happy!",
    WENDY        = "Sweetness born from shadow... bittersweet, as all things should be.",
    WX78         = "HIGH-QUALITY ORGANIC NUTRIENT POD. SHADOW CONTAMINATION: ACCEPTABLE.",
    WICKERBOTTOM = "A remarkably nutritious fruit, despite its shadowy origins.",
    WOODIE       = "Tastes pretty darn good, eh? Nice and cool going down.",
    WAXWELL      = "Surprisingly refined flavor for something grown in the dark.",
    WATHGRITHR      = "A fruit öf the underworld! Still nö substitute för meat.",
    WEBBER       = "Yum! It's super sweet and purple!",
    WINONA       = "Now that's a solid snack. Sweet too!",
    WARLY        = "Ohoho! What a rich, complex sweetness! Imagine the dishes I could make with this!",
    WORTOX       = "A treat as sweet as a stolen soul! Almost!",
    WORMWOOD     = "Dark belly stuff! Good!",
    WURT         = "Ooh! Yummy purple fruit! Sweet and juicy, florp!",
    WALTER       = "It's like a giant glowing berry! Tastes great too!",
    WANDA        = "Sweet and filling. Just what I need to keep moving.",
})

-- WLOM_SHIELD
InjectDescriptions("WLOM_SHIELD", {
    GENERIC      = "Heavy, dark, and weirdly cold. I don't think I can lift it properly.",
    WILLOW       = "A big gloomy shield. Too heavy for me anyway.",
    WOLFGANG     = "Is mighty shadow shield! Wait... why is it so cold?",
    WENDY        = "A bulwark of darkness to keep the cruel world at bay.",
    WX78         = "HIGH-DENSITY SHADOW BARRIER. COMPATIBILITY: DENIED.",
    WICKERBOTTOM = "A formidable defensive implement forged from solid shadow. Far too heavy for me.",
    WOODIE       = "That's a serious piece of gear, eh? Not my style though.",
    WAXWELL      = "Solidified shadow shaped into a shield. Impressive craftsmanship.",
    WATHGRITHR      = "A glöriöus shield öf the abyss! A shame it rejects my grasp!",
    WEBBER       = "Whoa, it's way too heavy for us! Looks super cool though!",
    WINONA       = "Now that's heavy-duty protection. Wish I knew how it holds its shape.",
    WARLY        = "Far too heavy for a chef, though it looks sturdy enough to stop a charging beefalo.",
    WORTOX       = "A wall of gloom to block the doom! Hyuyu!",
    WORMWOOD     = "Big hard shadow. Keeps hurt away.",
    WURT         = "Big dark shield! Too heavy for claws, florp.",
    WALTER       = "Whoa, a real shadow shield! Just like a dark knight's!",
    WANDA        = "Sturdy enough to buy a few extra seconds when it counts.",
})

-- ==========================================
-- POTIONS: NAMES & RECIPE DESCRIPTIONS
-- ==========================================
STRINGS.NAMES.WLOM_POTION_HEAL        = "Mending Tonic"
STRINGS.NAMES.WLOM_POTION_REGEN       = "Lasting Tonic"
STRINGS.NAMES.WLOM_POTION_NIGHTVISION = "Night-Sight Vial"
STRINGS.NAMES.WLOM_POTION_SPEED       = "Drift Draught"

STRINGS.RECIPE_DESC.WLOM_POTION_HEAL        = "A quick sip to patch up wounds."
STRINGS.RECIPE_DESC.WLOM_POTION_REGEN       = "Slowly restores a large amount of health over time."
STRINGS.RECIPE_DESC.WLOM_POTION_NIGHTVISION = "Share the gift of seeing through the dark."
STRINGS.RECIPE_DESC.WLOM_POTION_SPEED       = "Move much faster while out of combat."

-- ==========================================
-- POTIONS: CHARACTER DESCRIPTIONS
-- ==========================================
InjectDescriptions("WLOM_POTION_HEAL", {
    GENERIC      = "A simple brew to mend a few scrapes.",
    WLOM         = "Just a quick fix when things go wrong.",
    WILLOW       = "Tastes like burnt berries, but hey, it works.",
    WOLFGANG     = "Tiny bottle makes Wolfgang feel strong again!",
    WENDY        = "A brief reprieve from the inevitable.",
    WX78         = "LIQUID REPAIR PATCH. ACCEPTABLE.",
    WICKERBOTTOM = "A concentrated restorative tincture.",
    WOODIE       = "Good for patching up after a rough chop, eh?",
    WES          = "",
    WAXWELL      = "Crude alchemy, yet surprisingly effective.",
    WATHGRITHR   = "A draught to mend a warrior's wounds!",
    WEBBER       = "It's a little bitter, but it makes our boo-boos go away.",
    WINONA       = "Quick patch-up in a bottle.",
    WARLY        = "Not exactly haute cuisine, but medicinal.",
    WORTOX       = "A tasty little drop to mend the mortal shell!",
    WORMWOOD     = "Good juice. Fixes hurts.",
    WURT         = "Glurgh, tastes funny, florp.",
    WALTER       = "Standard first-aid... well, mostly standard.",
    WANDA        = "Saves me a rewind or two.",
})

InjectDescriptions("WLOM_POTION_REGEN", {
    GENERIC      = "It pulses softly. Looks like it works slowly.",
    WLOM         = "Best sipped somewhere quiet, away from trouble.",
    WILLOW       = "Ugh, why does it have to take so long?",
    WOLFGANG     = "Slow magic, big healing!",
    WENDY        = "Life trickling back, drop by drop.",
    WX78         = "GRADUAL CHASSIS REGENERATION FLUID.",
    WICKERBOTTOM = "A sustained-release concoction. Best used at rest.",
    WOODIE       = "A nice slow brew to take the edge off.",
    WES          = "",
    WAXWELL      = "Patience rewarded with vitality.",
    WATHGRITHR   = "For recovery after the battle is won.",
    WEBBER       = "It tingles all the way down!",
    WINONA       = "Good for resting up between shifts.",
    WARLY        = "A slow-simmered tonic. Well balanced.",
    WORTOX       = "Sip it slow and watch the scratches go!",
    WORMWOOD     = "Warm belly juice. Feels nice.",
    WURT         = "Bubbly green stuff! Makes scales shiny, florp.",
    WALTER       = "Great for long hikes back to camp.",
    WANDA        = "Time does the healing; this just speeds it up.",
})

InjectDescriptions("WLOM_POTION_NIGHTVISION", {
    GENERIC      = "Bottled darkness? Somehow it helps you see.",
    WLOM         = "Now they can see the night the way I do.",
    WILLOW       = "Who needs this when you have fire? ...Okay, maybe sometimes.",
    WOLFGANG     = "Helps Wolfgang see scary things in dark!",
    WENDY        = "To stare into the abyss, and see it clearly.",
    WX78         = "OPTICAL SENSOR ENHANCEMENT. TEMPORARY.",
    WICKERBOTTOM = "A fascinating photochemical stimulant for scotopic vision.",
    WOODIE       = "Beats carrying a torch everywhere, eh?",
    WES          = "",
    WAXWELL      = "Borrowing the sight of the shadows. Clever.",
    WATHGRITHR   = "The eyes of a night hunter!",
    WEBBER       = "Whoa, it's like having spider eyes in the dark!",
    WINONA       = "Hands-free night shift. I'm sold.",
    WARLY        = "A midnight infusion for the eyes.",
    WORTOX       = "Hyuyu! No more stubbing hooves in the dark!",
    WORMWOOD     = "Dark juice. Helps eyes see.",
    WURT         = "Can see everything in the dark now, florp!",
    WALTER       = "This is way cooler than a flashlight!",
    WANDA        = "Handy for navigating the dark without wasting time.",
})

InjectDescriptions("WLOM_POTION_SPEED", {
    GENERIC      = "It practically vibrates in my hand.",
    WLOM         = "Light as a shadow—until someone hits you.",
    WILLOW       = "Fast! Just don't trip.",
    WOLFGANG     = "Makes Wolfgang run like mighty wind!",
    WENDY        = "Fleeing never truly solves anything, though it helps.",
    WX78         = "LOCOMOTION OVERCLOCK. DISENGAGES ON IMPACT.",
    WICKERBOTTOM = "A brisk stimulant. Its effects dissipate under stress.",
    WOODIE       = "Puts a real pep in your step, eh?",
    WES          = "",
    WAXWELL      = "Swiftness for the road, not the duel.",
    WATHGRITHR   = "Swift as Sleipnir—until blades clash!",
    WEBBER       = "Zoom! We can run super fast!",
    WINONA       = "Cuts the commute in half.",
    WARLY        = "A brisk pick-me-up for deliveries.",
    WORTOX       = "Zip and zoom, just don't get bonked!",
    WORMWOOD     = "Zoomy juice! Fast feet!",
    WURT         = "Fast! Fast! Fast, florp!",
    WALTER       = "Woby's gonna have trouble keeping up with this!",
    WANDA        = "Finally, a way to move at a reasonable pace.",
})

-- ==========================================
-- WLOM'S OWN DESCRIPTIONS
-- ==========================================
STRINGS.CHARACTERS.WLOM.DESCRIBE.WLOM_DARKNESS = "It feels cold and calming..."
STRINGS.CHARACTERS.WLOM.DESCRIBE.WLOM_RIBBON   = "Very soft and comforting..."
STRINGS.CHARACTERS.WLOM.DESCRIBE.WLOM_CORBAT   = "It's time to do some work..."
STRINGS.CHARACTERS.WLOM.DESCRIBE.WLOM_TREE_SEED = "This should grow into a strong tree..."
STRINGS.CHARACTERS.WLOM.DESCRIBE.WLOM_FLOWER   = "Pretty..."
STRINGS.CHARACTERS.WLOM.DESCRIBE.WLOM_FRUIT    = "Sweet..."
STRINGS.CHARACTERS.WLOM.DESCRIBE.WLOM_SHIELD   = "steady... I can keep everyone safe behind this."

STRINGS.CHARACTERS.WLOM.DESCRIBE.WLOM_POTION_HEAL        = "a quick sip... enough to mend the worst of it."
STRINGS.CHARACTERS.WLOM.DESCRIBE.WLOM_POTION_REGEN       = "slow and gentle... best taken somewhere quiet."
STRINGS.CHARACTERS.WLOM.DESCRIBE.WLOM_POTION_NIGHTVISION = "a piece of my sight... so they won't fear the dark."
STRINGS.CHARACTERS.WLOM.DESCRIBE.WLOM_POTION_SPEED       = "light as a shadow..."
STRINGS.CHARACTERS.WLOM.DESCRIBE.WLOM_TREE_VINE          = "It lowers its fruit right within reach..."
STRINGS.CHARACTERS.WLOM.DESCRIBE.WLOM_RITUAL_SHADOW = "They're drawn to the tree's growth... I have to drive them back."
-- Solo Wlom entiende los estados de ánimo del árbol
STRINGS.CHARACTERS.WLOM.DESCRIBE.WLOM_TREE = {
    GENERIC = "It sways gently in an unseen breeze...",
    SAD     = "Its flowers look dull and listless... I should come more often.",
    NEUTRAL = "It's starting to feel more comfortable here...",
    HAPPY   = "Its flowers are glowing softly! It feels at peace.",
    CROWDED = "There are too many other plants crowding its roots...",
    SUMMER  = "The harsh sun made its flowers hide away... I don't like it either.",
    BURNT   = "Nothing left but quiet ash...",
}
STRINGS.CHARACTERS.WLOM.DESCRIBE.WLOM_TREE_SAPLING = STRINGS.CHARACTERS.WLOM.DESCRIBE.WLOM_TREE

STRINGS.NAMES.WLOM_EXTRANGER = "Stranger"

STRINGS.CHARACTERS.WLOM.DESCRIBE.WLOM_EXTRANGER = "...you're much taller up close..."

InjectDescriptions("WLOM_EXTRANGER", {
    GENERIC      = "What on earth is THAT?!",
    WILLOW       = "Uh... I don't think it likes my lighter.",
    WOLFGANG     = "Very big shadow man! Wolfgang is slightly scared!",
    WENDY        = "A towering remnant of something older than us.",
    WX78         = "ANOMALOUS ENTITY DETECTED. PHOTOPHOBIA CONFIRMED.",
    WICKERBOTTOM = "Good heavens... an undocumented subterranean entity.",
    WOODIE       = "That's a mighty tall fella, eh?",
    WES          = "",
    WAXWELL      = "I did not put that down here.",
    WATHGRITHR   = "A giant of the underworld!",
    WEBBER       = "Whoa... he's huge! Does he want to trade?",
    WINONA       = "Not sure I want to get on its bad side.",
    WARLY        = "Mon Dieu... what a towering presence.",
    WORTOX       = "Hyuyu! Now THAT is a rare sight!",
    WORMWOOD     = "Big dark friend?",
    WURT         = "Big scary shadow! Glurp!",
    WALTER       = "I'm definitely putting this in my field guide...",
    WANDA        = "I've been across dozens of timelines and never seen that before.",
})

-- WLOM_TREE_HUMONGOUS
InjectDescriptions("WLOM_TREE_HUMONGOUS", {
    GENERIC      = "It's enormous! Its shadow stretches across the whole clearing.",
    WILLOW       = "Whoa... imagine how big a fire THAT would make!",
    WOLFGANG     = "Is mightiest spooky tree Wolfgang has ever seen!",
    WENDY        = "A towering cathedral of shadow and quiet blooms.",
    WX78         = "MASSIVE SHADOW FLORA DETECTED. LIGHT BLOCKAGE: OPTIMAL.",
    WICKERBOTTOM = "An astonishing specimen. Its canopy rivals the great ocean trees.",
    WOODIE       = "Even Lucy's a bit intimidated by a trunk that thick, eh?",
    WAXWELL      = "Now that is an impressive monument to darkness.",
    WATHGRITHR   = "A colossal Yggdrasil öf the abyss!",
    WEBBER       = "Whoa, it's huge! We could build a whole treehouse up there!",
    WINONA       = "That thing's got serious structural integrity. Look at the size of it!",
    WARLY        = "Magnifique! You could host a whole banquet beneath its shade.",
    WORTOX       = "A giant parasol of pure twilight! Hyuyu!",
    WORMWOOD     = "Biggest dark friend! Very peaceful...",
    WURT         = "WHOA! Giant purple shadow tree! Best shade ever, florp!",
    WALTER       = "I'm gonna need a bigger notebook to sketch this one!",
    WANDA        = "Something that big must have been growing for ages... or bent time to get there.",
})

STRINGS.CHARACTERS.WLOM.DESCRIBE.WLOM_TREE_HUMONGOUS = {
    GENERIC = "It grew so tall... everyone will be safe beneath its shade.",
    SAD     = "Even this big, it still gets lonely... I should visit more often.",
    NEUTRAL = "Its canopy feels calm and steady...",
    HAPPY   = "Its flowers shine like a quiet night sky... it's completely at peace.",
    CROWDED = "Other plants are crowding around its great roots...",
    SUMMER  = "The harsh sun made its flowers hide away... at least its shade keeps us cool.",
    BURNT   = "All that quiet shelter... reduced to ash...",
    RITUAL_ACTIVE   = "The shadows are swarming it... I need to keep them away!",
    RITUAL_READY    = "Its roots are restless... something will happen when night falls.",
    RITUAL_PROGRESS = "It's growing stronger each night... just a little longer.",
    TOO_CLOSE_GIANT = "Another great tree's roots already reach this far... it can't grow any bigger here.",
}

STRINGS.CHARACTERS.GENERIC.DESCRIBE.WLOM_RITUAL_SHADOW = "It's swarming straight for the tree!"