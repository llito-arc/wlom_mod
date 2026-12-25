local DATA = GLOBAL.require("wlom_extranger_data")
local CFG = DATA.CONFIG
local STRANGER_FREQ = GetModConfigData("stranger_frequency")
if STRANGER_FREQ == nil then
    STRANGER_FREQ = 1.0
end

-- ===========================================================================
-- PERSISTENCIA DEL PRIMER ENCUENTRO Y COOLDOWN EN THEWORLD
-- ===========================================================================
AddPrefabPostInit("world", function(world)
    if not world.ismastersim then
        return
    end

    world._wlom_met_extranger = world._wlom_met_extranger or {}
    world._wlom_extranger_cd = world._wlom_extranger_cd or 0
    world._wlom_extranger_once = world._wlom_extranger_once or {}

    local old_OnSave = world.OnSave
    world.OnSave = function(ent, data)
        if old_OnSave ~= nil then
            old_OnSave(ent, data)
        end
        data.wlom_met_extranger = ent._wlom_met_extranger
        if ent._wlom_extranger_cd ~= nil and ent._wlom_extranger_cd > 0 then
            data.wlom_extranger_cd = ent._wlom_extranger_cd
        end
        if ent._wlom_extranger_once ~= nil then
            data.wlom_extranger_once = ent._wlom_extranger_once
        end
    end

    local old_OnLoad = world.OnLoad
    world.OnLoad = function(ent, data)
        if old_OnLoad ~= nil then
            old_OnLoad(ent, data)
        end
        if data ~= nil then
            if data.wlom_met_extranger ~= nil then
                ent._wlom_met_extranger = data.wlom_met_extranger
            end
            if data.wlom_extranger_cd ~= nil then
                ent._wlom_extranger_cd = data.wlom_extranger_cd
            end
            if data.wlom_extranger_once ~= nil then
                ent._wlom_extranger_once = data.wlom_extranger_once
            end
        end
    end
end)

if type(GLOBAL.STRINGS.ACTIONS.ACTIVATE) == "table" then
    GLOBAL.STRINGS.ACTIONS.ACTIVATE.WLOM_TALK = "Talk to"
    local old_activate_strfn = GLOBAL.ACTIONS.ACTIVATE.strfn
    GLOBAL.ACTIONS.ACTIVATE.strfn = function(act)
        if act.target ~= nil and act.target:HasTag("wlom_extranger") then
            return "WLOM_TALK"
        end
        return old_activate_strfn ~= nil and old_activate_strfn(act) or "GENERIC"
    end
end

-- ===========================================================================
-- SPAWNER DINÁMICO EN CUEVAS
-- ===========================================================================
local STRUCTURE_MUST_TAGS = { "structure" }
local STRUCTURE_CANT_TAGS = { "INLIMBO", "FX", "NOCLICK", "DECOR" }

local function PlayerHasLightItem(player)
    local inv = player.components.inventory
    if inv == nil then
        return false
    end
    return inv:FindItem(DATA.IsLightItem) ~= nil
end

local function PlayerHasDarknessLure(player)
    local inv = player.components.inventory
    if inv == nil then
        return false
    end
    if inv:Has("wlom_darkness", CFG.SPAWN_DARKNESS_LURE_COUNT or 10) then
        return true
    end
    local hand = inv:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
    return hand ~= nil and hand.prefab == "telestaff"
end

local function GetNightmarePhaseMult(world)
    local phase = world.state ~= nil and world.state.nightmarephase or nil
    if phase == "wild" then
        return CFG.SPAWN_NIGHTMARE_WILD_MULT or 1.50
    elseif phase == "warn" or phase == "dawn" then
        return CFG.SPAWN_NIGHTMARE_TRANS_MULT or 1.20
    end
    return 1.0
end

local function ComputeSpawnChance(world, player, x, y, z)
    if STRANGER_FREQ <= 0 then
        return 0
    end

    local chance = (CFG.SPAWN_CHANCE or 0.002) * STRANGER_FREQ

    -- 1. Ítems de luz en inventario (aunque apagados)
    if PlayerHasLightItem(player) then
        chance = chance * (CFG.SPAWN_HAS_LIGHT_MULT or 0.35)
    else
        chance = chance * (CFG.SPAWN_NO_LIGHT_MULT or 1.60)
    end

    -- 2. Soledad vs acompañado
    local nearby = GLOBAL.FindPlayersInRange(x, y, z, CFG.SPAWN_ALONE_RADIUS or 30, true)
    if #nearby <= 1 then
        chance = chance * (CFG.SPAWN_ALONE_MULT or 1.50)
    else
        chance = chance * (CFG.SPAWN_GROUP_MULT or 0.20)
    end

    -- 3. Tiempo consecutivo en las sombras (con límite)
    local streak = player._wlom_dark_streak or 0
    local max_streak = CFG.SPAWN_DARK_STREAK_MAX or 480
    local max_streak_mult = CFG.SPAWN_DARK_STREAK_MAX_MULT or 2.00
    if max_streak > 0 and streak > 0 then
        local ratio = math.min(1, streak / max_streak)
        chance = chance * (1 + ratio * (max_streak_mult - 1))
    end

    -- 4. Fase de pesadilla en cuevas
    chance = chance * GetNightmarePhaseMult(world)

    -- 5. Señuelo de oscuridad (Darkness suficiente o Telestaff equipado)
    if PlayerHasDarknessLure(player) then
        chance = chance * (CFG.SPAWN_DARKNESS_LURE_MULT or 1.25)
    end

    -- 6. Lejos de bases / estructuras
    local no_struct_radius = CFG.SPAWN_NO_STRUCTURE_RADIUS or 24
    if GLOBAL.TheSim:CountEntities(x, 0, z, no_struct_radius, STRUCTURE_MUST_TAGS, STRUCTURE_CANT_TAGS) == 0 then
        chance = chance * (CFG.SPAWN_NO_STRUCTURE_MULT or 1.25)
    end

    -- 7. Empujón para el primer encuentro
    local met = world._wlom_met_extranger
    if player.userid ~= nil and (met == nil or not met[player.userid]) then
        chance = chance * (CFG.SPAWN_FIRST_MEET_MULT or 1.25)
    end

    local max_chance = math.min(0.10, (CFG.SPAWN_MAX_CHANCE or 0.025) * math.max(1.0, STRANGER_FREQ))
    return math.min(max_chance, chance)
end

local function IsSpotCompletelyDark(x, z)
    if GLOBAL.TheSim:GetLightAtPoint(x, 0, z) >= 0.08 then
        return false
    end

    local ents = GLOBAL.TheSim:FindEntities(x, 0, z, CFG.SPAWN_DARK_RADIUS, nil, { "INLIMBO", "player" })
    for _, ent in ipairs(ents) do
        if (ent.Light ~= nil and ent.Light:IsEnabled())
            or ent:HasTag("lightsource")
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

    -- Helper de depuración opcional para consultar la probabilidad actual en consola:
    -- c_announce(string.format("%.3f%%", TheWorld:GetWlomExtrangerChance(ThePlayer) * 100))
    world.GetWlomExtrangerChance = function(w, player)
        if player == nil or not player:IsValid() then
            return 0
        end
        local x, y, z = player.Transform:GetWorldPosition()
        return ComputeSpawnChance(w, player, x, y, z)
    end

    if STRANGER_FREQ <= 0 then
        return
    end

    world:DoPeriodicTask(CFG.SPAWN_INTERVAL, function()
        local interval = CFG.SPAWN_INTERVAL or 20
        local max_streak = CFG.SPAWN_DARK_STREAK_MAX or 480
        local light_thresh = CFG.SPAWN_PLAYER_LIGHT_THRESH or 0.25

        -- Actualizar racha en sombras de cada Wlom incluso durante cooldown
        local candidates = {}
        for _, player in ipairs(GLOBAL.AllPlayers) do
            if player:IsValid()
                and player:HasTag("wlom")
                and not player:HasTag("playerghost")
            then
                local light = player.LightWatcher ~= nil and player.LightWatcher:GetLightValue() or 1
                if light < light_thresh then
                    player._wlom_dark_streak = math.min(max_streak, (player._wlom_dark_streak or 0) + interval)
                    table.insert(candidates, player)
                else
                    player._wlom_dark_streak = 0
                end
            elseif player:IsValid() and player._wlom_dark_streak ~= nil then
                player._wlom_dark_streak = 0
            end
        end

        -- Máximo 1 activo en las cuevas
        if world._wlom_extranger ~= nil and world._wlom_extranger:IsValid() then
            return
        end

        -- Cooldown tras el último encuentro
        if world._wlom_extranger_cd ~= nil and world._wlom_extranger_cd > 0 then
            world._wlom_extranger_cd = math.max(0, world._wlom_extranger_cd - interval)
            return
        end

        for _, player in ipairs(candidates) do
            local x, y, z = player.Transform:GetWorldPosition()
            local chance = ComputeSpawnChance(world, player, x, y, z)

            if math.random() < chance then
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
                                player._wlom_dark_streak = 0
                                ext:ListenForEvent("onremove", function()
                                    if world:IsValid() then
                                        world._wlom_extranger_cd = CFG.SPAWN_COOLDOWN or (480 * 1.5)
                                    end
                                end)
                                return
                            end
                        end
                    end
                end
            end
        end
    end)
end)

-- ===========================================================================
-- VIÑETA NEGRA EN HUD AL ACERCARSE A STRANGER (SOLO CLIENTE)
-- ===========================================================================
if not GLOBAL.TheNet:IsDedicated() then
    local Widget = GLOBAL.require("widgets/widget")
    local UIAnim = GLOBAL.require("widgets/uianim")

    local VIGNETTE_LAYERS = 2    -- 1 = suave, 2 = opresiva, 3 = muy cerrada
    local VIGNETTE_MAX_ALPHA = 0.95
    local FADE_SPEED = 0.04      -- Velocidad del fade por tick (~0.7s en total)

    AddClassPostConstruct("screens/playerhud", function(self)
        local old_SetMainCharacter = self.SetMainCharacter
        self.SetMainCharacter = function(hud, maincharacter)
            old_SetMainCharacter(hud, maincharacter)

            if maincharacter == nil or hud.overlayroot == nil then
                return
            end

            if hud._wlom_dark_vig == nil then
                local root = hud.overlayroot:AddChild(Widget("wlom_dark_vignette"))
                root:SetClickable(false)
                root:Hide()

                local layers = {}
                for i = 1, VIGNETTE_LAYERS do
                    local vig = root:AddChild(UIAnim())
                    vig:GetAnimState():SetBank("vig")
                    vig:GetAnimState():SetBuild("vig")
                    vig:GetAnimState():PlayAnimation("basic", true)
                    vig:SetHAnchor(GLOBAL.ANCHOR_MIDDLE)
                    vig:SetVAnchor(GLOBAL.ANCHOR_MIDDLE)
                    vig:SetScaleMode(GLOBAL.SCALEMODE_FILLSCREEN)
                    vig:SetClickable(false)
                    vig:GetAnimState():SetMultColour(0, 0, 0, 0)
                    layers[i] = vig
                end

                hud._wlom_dark_vig = root
                hud._wlom_dark_vig_layers = layers
                hud._wlom_dark_vig_alpha = 0
                hud._wlom_dark_vig_target = 0
            end

            local function SetAlpha(a)
                hud._wlom_dark_vig_alpha = a
                for _, vig in ipairs(hud._wlom_dark_vig_layers) do
                    vig:GetAnimState():SetMultColour(0, 0, 0, a)
                end
                if a <= 0.005 then
                    hud._wlom_dark_vig:Hide()
                else
                    hud._wlom_dark_vig:Show()
                end
            end

            local function StartFade(target)
                hud._wlom_dark_vig_target = target
                if hud._wlom_dark_vig_task ~= nil then
                    return
                end

                hud._wlom_dark_vig_task = hud.inst:DoPeriodicTask(0.03, function()
                    local cur = hud._wlom_dark_vig_alpha
                    local tgt = hud._wlom_dark_vig_target
                    local diff = tgt - cur

                    if math.abs(diff) <= FADE_SPEED then
                        SetAlpha(tgt)
                        hud._wlom_dark_vig_task:Cancel()
                        hud._wlom_dark_vig_task = nil
                    else
                        SetAlpha(cur + (diff > 0 and FADE_SPEED or -FADE_SPEED))
                    end
                end)
            end

            hud.inst:ListenForEvent("wlom_extranger_aura", function(_, data)
                local active = data ~= nil and data.active == true
                StartFade(active and VIGNETTE_MAX_ALPHA or 0)
            end, maincharacter)
        end
    end)
end