local DATA = GLOBAL.require("wlom_extranger_data")
local CFG = DATA.CONFIG

-- ===========================================================================
-- PERSISTENCIA DEL PRIMER ENCUENTRO EN THEWORLD (por userid)
-- ===========================================================================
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
-- SPAWNER ULTRARRARO EN CUEVAS (solo Wlom, solo, a oscuras y sin ítems de luz)
-- ===========================================================================
local function PlayerHasLightItem(player)
    local inv = player.components.inventory
    if inv == nil then
        return false
    end
    return inv:FindItem(DATA.IsLightItem) ~= nil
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

    world:DoPeriodicTask(CFG.SPAWN_INTERVAL, function()
        if world._wlom_extranger ~= nil and world._wlom_extranger:IsValid() then
            return
        end

        for _, player in ipairs(GLOBAL.AllPlayers) do
            if player:IsValid()
                and player:HasTag("wlom")
                and not player:HasTag("playerghost")
            then
                local light = player.LightWatcher ~= nil and player.LightWatcher:GetLightValue() or 1
                if light < 0.25 then
                    local x, y, z = player.Transform:GetWorldPosition()
                    local nearby = GLOBAL.FindPlayersInRange(x, y, z, 30, true)

                    if #nearby == 1 and math.random() < CFG.SPAWN_CHANCE then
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