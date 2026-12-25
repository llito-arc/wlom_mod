local State = GLOBAL.State
local EventHandler = GLOBAL.EventHandler
local WlomRadialMenu = GLOBAL.require("widgets/wlom_radial_menu")

local POWERS = {
    NONE        = 0,
    TELEKINESIS = 1,
    SHIELD      = 2,
    SLOW        = 3,
    MENTAL      = 4,
    PACIFY      = 5,
}

local EXORCISM_TAGS = {
    "shadow",
    "shadowcreature",
    "ghost",
    "nightmarecreature",
}

local function IsCtrlDown()
    return GLOBAL.TheInput:IsKeyDown(GLOBAL.KEY_LCTRL) or GLOBAL.TheInput:IsKeyDown(GLOBAL.KEY_RCTRL)
end

local function IsHoldingTelestaff(player)
    if player == nil or player.replica == nil or player.replica.inventory == nil then
        return false
    end
    local hand = player.replica.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
    return hand ~= nil and hand.prefab == "telestaff"
end

local function HasAnyTag(target, tags)
    for _, tag in ipairs(tags) do
        if target:HasTag(tag) then
            return true
        end
    end
    return false
end

local function IsAllyEntity(target)
    if target == nil or not target:IsValid() then
        return false
    end
    if target:HasTag("companion") or target:HasTag("shadowminion") then
        return true
    end
    if target.replica ~= nil and target.replica.follower ~= nil then
        local leader = target.replica.follower:GetLeader()
        if leader ~= nil and leader:HasTag("player") then
            return true
        end
    end
    return false
end

local function IsClientExorcismTarget(doer, target)
    if target == nil or not target:IsValid() or target == doer then
        return false
    end
    if target:HasTag("player") or target:HasTag("wall") or target:HasTag("epic")
        or target:HasTag("dead") or IsAllyEntity(target)
    then
        return false
    end
    if target.replica == nil or target.replica.combat == nil then
        return false
    end
    return HasAnyTag(target, EXORCISM_TAGS)
end

local function IsValidTelekinesisTarget(doer, target)
    if target == nil or not target:IsValid() or target == doer then
        return false
    end

    if target.replica ~= nil and target.replica.inventoryitem ~= nil then
        return true
    end

    local structures = GLOBAL.TUNING.WLOM_MOVABLE_STRUCTURES
    if structures ~= nil and structures[target.prefab] then
        return true
    end

    if not target:HasTag("player")
        and not target:HasTag("structure")
        and not target:HasTag("wall")
        and not target:HasTag("epic")
        and not target:HasTag("dead")
        and IsAllyEntity(target)
    then
        return true
    end

    if target.replica ~= nil and target.replica.combat ~= nil
        and not target:HasTag("structure")
        and not target:HasTag("wall")
        and not target:HasTag("epic")
        and not target:HasTag("dead")
    then
        if target:HasTag("player") and not GLOBAL.TheNet:GetPVPEnabled() then
            return false
        end
        if doer.replica ~= nil and doer.replica.combat ~= nil and doer.replica.combat:CanTarget(target) then
            return true
        end
    end

    return false
end

local function IsValidSlowTarget(doer, target)
    if target == nil or not target:IsValid() or target == doer then
        return false
    end
    if target:HasTag("structure") or target:HasTag("wall") or target:HasTag("dead") or IsAllyEntity(target) then
        return false
    end
    if target:HasTag("player") and not GLOBAL.TheNet:GetPVPEnabled() then
        return false
    end
    if target.replica == nil or target.replica.combat == nil then
        return false
    end
    return doer.replica ~= nil and doer.replica.combat ~= nil and doer.replica.combat:CanTarget(target)
end

local function IsValidMentalTarget(doer, target)
    if target == nil or not target:IsValid() or target == doer then
        return false
    end
    if target:HasTag("player") or target:HasTag("playerghost") or target:HasTag("structure")
        or target:HasTag("wall") or target:HasTag("epic") or target:HasTag("dead") or IsAllyEntity(target)
    then
        return false
    end
    if target.replica == nil or target.replica.combat == nil then
        return false
    end
    return doer.replica ~= nil and doer.replica.combat ~= nil and doer.replica.combat:CanTarget(target)
end

local function IsValidPacifyTarget(doer, target)
    if target == nil or not target:IsValid() or target == doer then
        return false
    end
    if target:HasTag("player") or target:HasTag("playerghost") or target:HasTag("structure")
        or target:HasTag("wall") or target:HasTag("dead") or IsAllyEntity(target)
        or HasAnyTag(target, EXORCISM_TAGS)
    then
        return false
    end
    return target.replica ~= nil and target.replica.combat ~= nil
end

local function IsValidShieldTarget(doer, target)
    if target == nil or not target:IsValid() then
        return false
    end
    if target:HasTag("playerghost") or target:HasTag("dead") then
        return false
    end
    if target == doer or target:HasTag("player") then
        return true
    end
    return IsAllyEntity(target)
end

local function IsCursorOnSelf(player)
    local pos = GLOBAL.TheInput:GetWorldPosition()
    if pos == nil then
        return false
    end
    local px, _, pz = player.Transform:GetWorldPosition()
    local dx, dz = pos.x - px, pos.z - pz
    return (dx * dx + dz * dz) <= (1.15 * 1.15)
end

local function ResolveShieldTarget(player)
    local target = GLOBAL.TheInput:GetWorldEntityUnderMouse()
    if target ~= nil and (target.prefab == "wlom_shield_fx" or target.prefab == "forcefieldfx") then
        target = target.entity:GetParent()
    end

    if IsValidShieldTarget(player, target) then
        return target
    end

    if target == nil and IsCursorOnSelf(player) then
        return player
    end

    return nil
end

local function GetActivePower(player)
    if player ~= nil and player._net_active_power ~= nil then
        return player._net_active_power:value()
    end
    return POWERS.NONE
end

local function CanUsePowerHotkeys(player)
    if player == nil or not player:HasTag("wlom") or player:HasTag("playerghost") then
        return false
    end
    if player.HUD == nil or player.HUD:HasInputFocus() then
        return false
    end
    local screen = GLOBAL.TheFrontEnd ~= nil and GLOBAL.TheFrontEnd:GetActiveScreen() or nil
    return screen ~= nil and screen.name == "HUD"
end

-- ==========================================
-- 1. ANILLO PERSISTENTE EN HUD + TECLA R PARA ROTAR PODER
-- ==========================================
AddClassPostConstruct("widgets/controls", function(self)
    if self.owner ~= nil and self.owner:HasTag("wlom") then
        self.wlom_radial_menu = self:AddChild(WlomRadialMenu(self.owner))
    end
end)

local POWER_CYCLE = {
    POWERS.TELEKINESIS,
    POWERS.SHIELD,
    POWERS.SLOW,
    POWERS.MENTAL,
    POWERS.PACIFY,
}

local POWER_CYCLE_KEY_NAME = GetModConfigData("power_cycle_key")
if POWER_CYCLE_KEY_NAME == nil then
    POWER_CYCLE_KEY_NAME = "KEY_R"
end
local POWER_CYCLE_KEY = type(POWER_CYCLE_KEY_NAME) == "string" and GLOBAL[POWER_CYCLE_KEY_NAME] or nil

if POWER_CYCLE_KEY ~= nil then
    GLOBAL.TheInput:AddKeyDownHandler(POWER_CYCLE_KEY, function()
        local player = GLOBAL.ThePlayer
        if not CanUsePowerHotkeys(player) then
            return
        end

        local current = GetActivePower(player)
        local next_power = POWER_CYCLE[1]
        for i, id in ipairs(POWER_CYCLE) do
            if id == current then
                next_power = POWER_CYCLE[(i % #POWER_CYCLE) + 1]
                break
            end
        end

        if GLOBAL.TheFrontEnd ~= nil then
            GLOBAL.TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/click_move")
        end
        GLOBAL.SendModRPCToServer(GLOBAL.GetModRPC("wlom", "set_power"), next_power)
    end)
end

-- ==========================================
-- 2. MOD RPCs
-- ==========================================
AddModRPCHandler("wlom", "set_power", function(player, power_id)
    if not player:HasTag("wlom") or player:HasTag("playerghost") then
        return
    end
    if player.components.wlom_powers ~= nil and type(power_id) == "number" then
        player.components.wlom_powers:SetActivePower(power_id)
    end
end)

AddModRPCHandler("wlom", "toggle_drift", function(player, enable_flag)
    if not player:HasTag("wlom") or player:HasTag("playerghost") then
        return
    end
    if player.components.wlom_powers == nil then
        return
    end

    local enable = (enable_flag == 1 or enable_flag == true)
    local ok, reason = player.components.wlom_powers:ToggleDrift(enable)
    if not ok and reason ~= nil and player.components.talker ~= nil then
        local fail_table = GLOBAL.STRINGS.CHARACTERS.WLOM.ACTIONFAIL.WLOM_DRIFT
        if fail_table ~= nil and fail_table[reason] ~= nil then
            player.components.talker:Say(fail_table[reason])
        end
    end
end)

AddModRPCHandler("wlom", "tk_start", function(player, target)
    if not player:HasTag("wlom") or player:HasTag("playerghost") then
        return
    end
    if target == nil or not target:IsValid() or player.components.wlom_telekinesis == nil then
        return
    end

    local ok, reason = player.components.wlom_telekinesis:Start(target)
    if ok then
        if player.sg ~= nil and not player.sg:HasStateTag("busy") then
            player.sg:GoToState("wlom_telekinesis")
        end
    elseif reason ~= nil and player.components.talker ~= nil then
        local msg = GLOBAL.STRINGS.CHARACTERS.WLOM.ACTIONFAIL.WLOM_TELEKINESIS[reason]
        if msg ~= nil then
            player.components.talker:Say(msg)
        end
    end
end)

AddModRPCHandler("wlom", "tk_cursor", function(player, x, z)
    if type(x) ~= "number" or type(z) ~= "number" then
        return
    end
    if player.components.wlom_telekinesis ~= nil and player.components.wlom_telekinesis:IsActive() then
        player.components.wlom_telekinesis:SetCursorPos(x, z)
    end
end)

AddModRPCHandler("wlom", "tk_stop", function(player)
    if player.components.wlom_telekinesis ~= nil and player.components.wlom_telekinesis:IsActive() then
        player.components.wlom_telekinesis:Stop()
    end
end)

AddModRPCHandler("wlom", "shield_cast", function(player, target)
    if not player:HasTag("wlom") or player:HasTag("playerghost") then
        return
    end
    if target == nil or not target:IsValid() or not IsValidShieldTarget(player, target) then
        return
    end

    -- Si ya tiene barrera, la desinvoca (funciona también para el atajo de RMB)
    if target.components.wlom_shield ~= nil then
        local elapsed = GLOBAL.GetTime() - (target.components.wlom_shield.activated_time or 0)
        if elapsed < 0.5 then
            return
        end

        target.components.wlom_shield:RemoveShield(false)
        if player.SoundEmitter ~= nil then
            player.SoundEmitter:PlaySound("dontstarve/common/together/moonbase/beam_stop", nil, 0.35)
        end
        if player.sg ~= nil and not player.sg:HasStateTag("busy") then
            player.sg:GoToState("doshortaction")
        end
        return
    end

    local fail_strings = GLOBAL.STRINGS.CHARACTERS.WLOM.ACTIONFAIL.WLOM_SHIELD

    if player.components.timer ~= nil and player.components.timer:TimerExists("wlom_shield_cd") then
        if player.components.talker ~= nil then
            player.components.talker:Say(fail_strings.ON_COOLDOWN)
        end
        return
    end

    local staff = (GLOBAL.WLOM_TELESTAFF ~= nil and GLOBAL.WLOM_TELESTAFF.HasEmpoweredStaff ~= nil)
        and GLOBAL.WLOM_TELESTAFF.HasEmpoweredStaff(player)
        or nil
    local buffs = (staff ~= nil and GLOBAL.WLOM_TELESTAFF ~= nil and GLOBAL.WLOM_TELESTAFF.SHIELD_BUFFS) or nil

    local base_cost = GLOBAL.TUNING.WLOM_SHIELD_SANITY_COST or 20
    local cost_mult = (buffs ~= nil and buffs.cost_mult)
        or (staff ~= nil and GLOBAL.WLOM_TELESTAFF.SHIELD_COST_MULT)
        or 1.0
    local cost = math.ceil(base_cost * cost_mult)

    local min_pct = GLOBAL.TUNING.WLOM_SHIELD_MIN_SANITY_PCT or 0.20
    local sanity = player.components.sanity

    if sanity == nil
        or sanity:GetPercent() <= min_pct
        or (sanity.current - cost) < (sanity.max * min_pct)
    then
        if player.components.talker ~= nil then
            player.components.talker:Say(fail_strings.NO_SANITY)
        end
        return
    end

    if target ~= player then
        local range = (GLOBAL.TUNING.WLOM_SHIELD_RANGE or 12) * ((buffs ~= nil and buffs.range_mult) or 1.0)
        local px, _, pz = player.Transform:GetWorldPosition()
        local tx, _, tz = target.Transform:GetWorldPosition()
        if ((tx - px) * (tx - px) + (tz - pz) * (tz - pz)) > (range * range) then
            if player.components.talker ~= nil then
                player.components.talker:Say(fail_strings.TOO_FAR)
            end
            return
        end
    end

    sanity:DoDelta(-cost)

    local staff_drain = (buffs ~= nil and buffs.staff_drain)
        or (GLOBAL.WLOM_TELESTAFF ~= nil and GLOBAL.WLOM_TELESTAFF.SHIELD_STAFF_DRAIN)
        or 0
    if staff ~= nil and staff_drain > 0 then
        GLOBAL.WLOM_TELESTAFF.DrainForTelekinesis(staff, staff_drain)
    end

    if player.components.timer ~= nil then
        player.components.timer:StartTimer("wlom_shield_cd", GLOBAL.TUNING.WLOM_SHIELD_COOLDOWN or 10)
    end

    target:AddComponent("wlom_shield")
    target.components.wlom_shield:Activate(GLOBAL.TUNING.WLOM_SHIELD_DURATION or 30, player, staff ~= nil)

    if player.sg ~= nil and not player.sg:HasStateTag("busy") then
        player.sg:GoToState("doshortaction")
    end
end)

AddModRPCHandler("wlom", "slow_cast", function(player, target)
    if not player:HasTag("wlom") or player:HasTag("playerghost") then
        return
    end
    if target == nil or not target:IsValid() or not IsValidSlowTarget(player, target) then
        return
    end

    -- Si ya está ralentizado, lo quita sin coste ni cooldown
    if target.components.wlom_slow ~= nil then
        local elapsed = GLOBAL.GetTime() - (target.components.wlom_slow.activated_time or 0)
        if elapsed < 0.5 then
            return
        end
        target.components.wlom_slow:RemoveSlow()
        if player.sg ~= nil and not player.sg:HasStateTag("busy") then
            player.sg:GoToState("doshortaction")
        end
        return
    end

    local fail_strings = GLOBAL.STRINGS.CHARACTERS.WLOM.ACTIONFAIL.WLOM_SLOW
        or GLOBAL.STRINGS.CHARACTERS.WLOM.ACTIONFAIL.WLOM_SHIELD

    if player.components.timer ~= nil and player.components.timer:TimerExists("wlom_slow_cd") then
        if player.components.talker ~= nil and fail_strings.ON_COOLDOWN ~= nil then
            player.components.talker:Say(fail_strings.ON_COOLDOWN)
        end
        return
    end

    local staff = (GLOBAL.WLOM_TELESTAFF ~= nil and GLOBAL.WLOM_TELESTAFF.HasEmpoweredStaff ~= nil)
        and GLOBAL.WLOM_TELESTAFF.HasEmpoweredStaff(player)
        or nil
    local buffs = (staff ~= nil and GLOBAL.WLOM_TELESTAFF ~= nil and GLOBAL.WLOM_TELESTAFF.SLOW_BUFFS) or nil

    local base_cost = GLOBAL.TUNING.WLOM_SLOW_SANITY_COST or 15
    local cost = math.ceil(base_cost * ((buffs ~= nil and buffs.cost_mult) or 1.0))
    local min_pct = GLOBAL.TUNING.WLOM_SLOW_MIN_SANITY_PCT or 0.20
    local sanity = player.components.sanity

    if sanity == nil
        or sanity:GetPercent() <= min_pct
        or (sanity.current - cost) < (sanity.max * min_pct)
    then
        if player.components.talker ~= nil and fail_strings.NO_SANITY ~= nil then
            player.components.talker:Say(fail_strings.NO_SANITY)
        end
        return
    end

    local range = (GLOBAL.TUNING.WLOM_SLOW_RANGE or 14) * ((buffs ~= nil and buffs.range_mult) or 1.0)
    local px, _, pz = player.Transform:GetWorldPosition()
    local tx, _, tz = target.Transform:GetWorldPosition()
    if ((tx - px) * (tx - px) + (tz - pz) * (tz - pz)) > (range * range) then
        if player.components.talker ~= nil and fail_strings.TOO_FAR ~= nil then
            player.components.talker:Say(fail_strings.TOO_FAR)
        end
        return
    end

    sanity:DoDelta(-cost)

    if staff ~= nil and buffs ~= nil and buffs.staff_drain ~= nil and buffs.staff_drain > 0 then
        GLOBAL.WLOM_TELESTAFF.DrainForTelekinesis(staff, buffs.staff_drain)
    end

    if player.components.timer ~= nil then
        player.components.timer:StartTimer("wlom_slow_cd", GLOBAL.TUNING.WLOM_SLOW_COOLDOWN or 8)
    end

    target:AddComponent("wlom_slow")
    target.components.wlom_slow:Activate(GLOBAL.TUNING.WLOM_SLOW_DURATION or 20, player, staff ~= nil)

    if player.sg ~= nil and not player.sg:HasStateTag("busy") then
        player.sg:GoToState("doshortaction")
    end
end)

AddModRPCHandler("wlom", "mental_cast", function(player, target)
    if not player:HasTag("wlom") or player:HasTag("playerghost") then
        return
    end
    if target == nil or not target:IsValid() or player.components.wlom_powers == nil then
        return
    end

    local ok, reason = player.components.wlom_powers:CastMentalAttack(target)
    if ok then
        if player.sg ~= nil and not player.sg:HasStateTag("busy") then
            player.sg:GoToState("doshortaction")
        end
    elseif reason ~= nil and player.components.talker ~= nil then
        local fail_table = GLOBAL.STRINGS.CHARACTERS.WLOM.ACTIONFAIL.WLOM_MENTAL
        if fail_table ~= nil and fail_table[reason] ~= nil then
            player.components.talker:Say(fail_table[reason])
        end
    end
end)

AddModRPCHandler("wlom", "exorcism_cast", function(player)
    if not player:HasTag("wlom") or player:HasTag("playerghost") then
        return
    end
    if player.components.wlom_powers == nil then
        return
    end

    local ok, reason = player.components.wlom_powers:CastExorcism()
    if ok then
        if player.sg ~= nil and not player.sg:HasStateTag("busy") then
            player.sg:GoToState("doshortaction")
        end
    elseif reason ~= nil and player.components.talker ~= nil then
        local fail_table = GLOBAL.STRINGS.CHARACTERS.WLOM.ACTIONFAIL.WLOM_EXORCISM
        if fail_table ~= nil and fail_table[reason] ~= nil then
            player.components.talker:Say(fail_table[reason])
        end
    end
end)

AddModRPCHandler("wlom", "pacify_cast", function(player, target)
    if not player:HasTag("wlom") or player:HasTag("playerghost") then
        return
    end
    if target == nil or not target:IsValid() or player.components.wlom_powers == nil then
        return
    end

    local ok, reason = player.components.wlom_powers:CastPacify(target)
    if ok then
        if player.sg ~= nil and not player.sg:HasStateTag("busy") then
            player.sg:GoToState("doshortaction")
        end
    elseif reason ~= nil and player.components.talker ~= nil then
        local fail_table = GLOBAL.STRINGS.CHARACTERS.WLOM.ACTIONFAIL.WLOM_PACIFY
        if fail_table ~= nil and fail_table[reason] ~= nil then
            player.components.talker:Say(fail_table[reason])
        end
    end
end)

-- ==========================================
-- 3. CONTROLES: CTRL+RMB (Poderes) | RMB (Soltar TK / Quitar Escudo / Vanilla)
-- ==========================================
AddComponentPostInit("playercontroller", function(self)
    local old_OnRightClick = self.OnRightClick

    self.OnRightClick = function(self, down)
        local inst = self.inst
        if down
            and inst == GLOBAL.ThePlayer
            and inst:HasTag("wlom")
            and not inst:HasTag("playerghost")
            and self:IsEnabled()
            and GLOBAL.TheInput:GetHUDEntityUnderMouse() == nil
        then
            -- 1. Si está canalizando Telekinesis/Exorcización, clic derecho suelta
            if inst._net_telekinesis ~= nil and inst._net_telekinesis:value() then
                GLOBAL.SendModRPCToServer(GLOBAL.GetModRPC("wlom", "tk_stop"))
                return
            end

            -- 2. Ctrl + Clic Derecho lanza el poder activo elegido en la rueda
            if IsCtrlDown() then
                local active_power = GetActivePower(inst)
                if active_power == POWERS.TELEKINESIS then
                    local target = GLOBAL.TheInput:GetWorldEntityUnderMouse()
                    if IsValidTelekinesisTarget(inst, target) then
                        GLOBAL.SendModRPCToServer(GLOBAL.GetModRPC("wlom", "tk_start"), target)
                        return
                    end

                elseif active_power == POWERS.SHIELD then
                    local shield_target = ResolveShieldTarget(inst)
                    if shield_target ~= nil then
                        GLOBAL.SendModRPCToServer(GLOBAL.GetModRPC("wlom", "shield_cast"), shield_target)
                        return
                    end

                elseif active_power == POWERS.SLOW then
                    local target = GLOBAL.TheInput:GetWorldEntityUnderMouse()
                    if IsValidSlowTarget(inst, target) then
                        GLOBAL.SendModRPCToServer(GLOBAL.GetModRPC("wlom", "slow_cast"), target)
                        return
                    end

                elseif active_power == POWERS.MENTAL then
                    local target = GLOBAL.TheInput:GetWorldEntityUnderMouse()
                    if IsValidMentalTarget(inst, target) then
                        GLOBAL.SendModRPCToServer(GLOBAL.GetModRPC("wlom", "mental_cast"), target)
                        return
                    end

                elseif active_power == POWERS.PACIFY then
                    local target = GLOBAL.TheInput:GetWorldEntityUnderMouse()
                    if IsValidPacifyTarget(inst, target) then
                        GLOBAL.SendModRPCToServer(GLOBAL.GetModRPC("wlom", "pacify_cast"), target)
                        return
                    end
                end
            else
                -- 3. Atajo universal: Clic Derecho sobre una entidad con barrera la desinvoca siempre
                local rmb_act = self:GetRightMouseAction()
                local is_telestaff_cast = IsHoldingTelestaff(inst) and rmb_act ~= nil and rmb_act.action == GLOBAL.ACTIONS.CASTSPELL
                if rmb_act == nil or is_telestaff_cast then
                    local shield_target = ResolveShieldTarget(inst)
                    if shield_target ~= nil and shield_target:HasTag("wlom_shielded") then
                        GLOBAL.SendModRPCToServer(GLOBAL.GetModRPC("wlom", "shield_cast"), shield_target)
                        return
                    end
                end
            end
        end

        return old_OnRightClick(self, down)
    end
end)

-- ==========================================
-- 4. INDICADOR VISUAL AL APUNTAR (HoverText)
-- ==========================================
AddClassPostConstruct("widgets/hoverer", function(self)
    local old_OnUpdate = self.OnUpdate

    self.OnUpdate = function(self, ...)
        if self.secondarytext ~= nil then
            self.secondarytext:SetColour(1, 1, 1, 1)
        end

        old_OnUpdate(self, ...)

        local player = GLOBAL.ThePlayer
        if player == nil or not player:HasTag("wlom") or player:HasTag("playerghost") then
            return
        end

        if self.secondarytext == nil then
            return
        end

        if player._net_telekinesis ~= nil and player._net_telekinesis:value() then
            self.secondarytext:SetString("[RMB] Release")
            self.secondarytext:SetColour(0.80, 0.50, 1, 1)
            self.secondarytext:Show()
            return
        end

        if GLOBAL.TheInput:GetHUDEntityUnderMouse() ~= nil then
            return
        end

        local lines = {}
        if self.secondarytext:IsVisible() then
            local existing = self.secondarytext:GetString()
            if existing ~= nil and existing ~= "" then
                table.insert(lines, existing)
            end
        end

        local holding_staff = IsHoldingTelestaff(player)
        local emp = holding_staff and " (Empowered)" or ""
        local active_power = GetActivePower(player)

        -- Atajo universal para quitar escudo con RMB
        local shield_target = ResolveShieldTarget(player)
        if shield_target ~= nil and shield_target:HasTag("wlom_shielded") then
            table.insert(lines, "[RMB] Unsummon Shield")
        end

        -- Aviso del poder activo con Ctrl + RMB
        if active_power == POWERS.TELEKINESIS then
            local target = GLOBAL.TheInput:GetWorldEntityUnderMouse()
            if IsValidTelekinesisTarget(player, target) then
                table.insert(lines, "[Ctrl + RMB] Telekinesis" .. emp)
            end

        elseif active_power == POWERS.SHIELD then
            if shield_target ~= nil and not shield_target:HasTag("wlom_shielded") then
                table.insert(lines, "[Ctrl + RMB] Summon Shield" .. emp)
            end

        elseif active_power == POWERS.SLOW then
            local target = GLOBAL.TheInput:GetWorldEntityUnderMouse()
            if IsValidSlowTarget(player, target) then
                if target:HasTag("wlom_slowed") then
                    table.insert(lines, "[Ctrl + RMB] Remove Slow")
                else
                    table.insert(lines, "[Ctrl + RMB] Slow" .. emp)
                end
            end

        elseif active_power == POWERS.MENTAL then
            local target = GLOBAL.TheInput:GetWorldEntityUnderMouse()
            if IsValidMentalTarget(player, target) then
                table.insert(lines, "[Ctrl + RMB] Mental Attack" .. emp)
            end

        elseif active_power == POWERS.PACIFY then
            local target = GLOBAL.TheInput:GetWorldEntityUnderMouse()
            if IsValidPacifyTarget(player, target) then
                table.insert(lines, "[Ctrl + RMB] Pacify" .. emp)
            end
        end

        if #lines > 0 then
            self.secondarytext:SetString(table.concat(lines, "\n"))
            self.secondarytext:SetColour(0.80, 0.50, 1, 1)
            self.secondarytext:Show()
        end
    end
end)

-- ==========================================
-- 5. STATEGRAPH: ANIMACIÓN DE CANALIZACIÓN
-- ==========================================
local tk_server = State({
    name = "wlom_telekinesis",
    tags = { "doing", "nodangle", "wlom_telekinesis" },

    onenter = function(inst)
        inst.components.locomotor:Stop()
        inst.AnimState:PlayAnimation("channel_pre")
        inst.AnimState:PushAnimation("channel_loop", true)
    end,

    events = {
        EventHandler("locomote", function(inst)
            if inst.components.locomotor:WantsToMoveForward() then
                inst.sg:GoToState("run_start")
            end
        end),
    },
})

local tk_pst_server = State({
    name = "wlom_telekinesis_pst",
    tags = { "idle" },

    onenter = function(inst)
        inst.components.locomotor:Stop()
        inst.AnimState:PlayAnimation("channel_pst")
    end,

    events = {
        EventHandler("animover", function(inst)
            inst.sg:GoToState("idle")
        end),
    },
})

AddStategraphState("wilson", tk_server)
AddStategraphState("wilson", tk_pst_server)