local State = GLOBAL.State
local EventHandler = GLOBAL.EventHandler

local function IsCtrlDown()
    return GLOBAL.TheInput:IsKeyDown(GLOBAL.KEY_LCTRL) or GLOBAL.TheInput:IsKeyDown(GLOBAL.KEY_RCTRL)
end

local function IsAltDown()
    return GLOBAL.TheInput:IsKeyDown(GLOBAL.KEY_LALT) or GLOBAL.TheInput:IsKeyDown(GLOBAL.KEY_RALT)
end

local function IsHoldingTelestaff(player)
    if player == nil or player.replica == nil or player.replica.inventory == nil then
        return false
    end
    local hand = player.replica.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
    return hand ~= nil and hand.prefab == "telestaff"
end

-- Comprueba en cliente si la entidad bajo el cursor es un objetivo válido
local function IsValidTelekinesisTarget(doer, target)
    if target == nil or not target:IsValid() or target == doer then
        return false
    end

    -- 1. Objetos del suelo (ligeros y pesados)
    if target.replica.inventoryitem ~= nil then
        return true
    end

    -- 2. Estructuras permitidas
    local structures = GLOBAL.TUNING.WLOM_MOVABLE_STRUCTURES
    if structures ~= nil and structures[target.prefab] then
        return true
    end

    -- 3. Enemigos y jefes
    if target.replica.combat ~= nil
        and not target:HasTag("structure")
        and not target:HasTag("wall")
        and not target:HasTag("companion")
        and not target:HasTag("dead")
    then
        if target:HasTag("player") and not GLOBAL.TheNet:GetPVPEnabled() then
            return false
        end
        if doer.replica.combat ~= nil and doer.replica.combat:CanTarget(target) then
            return true
        end
    end

    return false
end

local function IsValidShieldTarget(doer, target)
    if target == nil or not target:IsValid() then
        return false
    end
    if target:HasTag("playerghost") or target:HasTag("dead") then
        return false
    end

    -- Uno mismo o cualquier otro jugador
    if target == doer or target:HasTag("player") then
        return true
    end

    -- Compañeros (Chester, Glommer, Abigail, etc.)
    if target:HasTag("companion") then
        return true
    end

    -- Seguidores de jugadores (cerdos, bunnymen, beefalo, etc.)
    if target.replica.follower ~= nil then
        local leader = target.replica.follower:GetLeader()
        if leader ~= nil and leader:HasTag("player") then
            return true
        end
    end

    return false
end

-- Detecta si el cursor está apuntando directamente sobre Glom (para auto-escudo)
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

-- ==========================================
-- 1. MOD RPCs (Iniciar, mover cursor y soltar)
-- ==========================================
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

    -- Si el objetivo ya tiene barrera, clic derecho la desinvoca (sin cooldown ni coste)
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

    local base_cost = GLOBAL.TUNING.WLOM_SHIELD_SANITY_COST or 20
    local staff = (GLOBAL.WLOM_TELESTAFF ~= nil and GLOBAL.WLOM_TELESTAFF.HasEmpoweredStaff ~= nil)
        and GLOBAL.WLOM_TELESTAFF.HasEmpoweredStaff(player)
        or nil
    local cost = staff ~= nil
        and math.ceil(base_cost * (GLOBAL.WLOM_TELESTAFF.SHIELD_COST_MULT or 0.50))
        or base_cost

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
        local range = GLOBAL.TUNING.WLOM_SHIELD_RANGE or 12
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
    if staff ~= nil and GLOBAL.WLOM_TELESTAFF.SHIELD_STAFF_DRAIN ~= nil and GLOBAL.WLOM_TELESTAFF.SHIELD_STAFF_DRAIN > 0 then
        GLOBAL.WLOM_TELESTAFF.DrainForTelekinesis(staff, GLOBAL.WLOM_TELESTAFF.SHIELD_STAFF_DRAIN)
    end

    if player.components.timer ~= nil then
        player.components.timer:StartTimer("wlom_shield_cd", GLOBAL.TUNING.WLOM_SHIELD_COOLDOWN or 10)
    end

    target:AddComponent("wlom_shield")
    target.components.wlom_shield:Activate(GLOBAL.TUNING.WLOM_SHIELD_DURATION or 30, player)

    if player.sg ~= nil and not player.sg:HasStateTag("busy") then
        player.sg:GoToState("doshortaction")
    end
end)

-- ==========================================
-- 2. CONTROL: CTRL+RMB (TK) | RMB (Barrera) | ALT+RMB (Teleport con Telestaff)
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
            -- 1. Si ya tiene algo agarrado, un clic derecho lo suelta
            if inst._net_telekinesis ~= nil and inst._net_telekinesis:value() then
                GLOBAL.SendModRPCToServer(GLOBAL.GetModRPC("wlom", "tk_stop"))
                return
            end

            -- 2. Ctrl + Clic Derecho sobre un objetivo válido activa la telekinesis
            if IsCtrlDown() then
                local target = GLOBAL.TheInput:GetWorldEntityUnderMouse()
                if IsValidTelekinesisTarget(inst, target) then
                    GLOBAL.SendModRPCToServer(GLOBAL.GetModRPC("wlom", "tk_start"), target)
                    return
                end
            end

            local holding_telestaff = IsHoldingTelestaff(inst)
            local rmb_act = self:GetRightMouseAction()
            local is_telestaff_cast = holding_telestaff and rmb_act ~= nil and rmb_act.action == GLOBAL.ACTIONS.CASTSPELL

            -- 3. Con Telelocator Staff: Alt + RMB permite lanzar el teletransporte
            if is_telestaff_cast and IsAltDown() then
                return old_OnRightClick(self, down)
            end

            -- 4. Barrera mágica / Desinvocar (tiene prioridad sobre CASTSPELL del telestaff si no pulsas Alt)
            if not IsCtrlDown() and (rmb_act == nil or is_telestaff_cast) then
                local shield_target = ResolveShieldTarget(inst)
                if shield_target ~= nil then
                    GLOBAL.SendModRPCToServer(GLOBAL.GetModRPC("wlom", "shield_cast"), shield_target)
                    return
                end
            end

            -- 5. Bloquea teletransportes accidentales con telestaff si no se mantiene Alt
            if is_telestaff_cast and not IsAltDown() then
                return
            end
        end

        return old_OnRightClick(self, down)
    end
end)

-- ==========================================
-- 3. INDICADOR VISUAL AL APUNTAR (HoverText)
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

        -- Aviso para soltar mientras canaliza
        if player._net_telekinesis ~= nil and player._net_telekinesis:value() then
            self.secondarytext:SetString("[RMB] Telekinesis Drop")
            self.secondarytext:SetColour(0.80, 0.50, 1, 1)
            self.secondarytext:Show()
            return
        end

        if GLOBAL.TheInput:GetHUDEntityUnderMouse() ~= nil then
            return
        end

        local pc = player.components.playercontroller
        local rmb_act = pc ~= nil and pc:GetRightMouseAction() or nil
        local is_telestaff_cast = IsHoldingTelestaff(player) and rmb_act ~= nil and rmb_act.action == GLOBAL.ACTIONS.CASTSPELL

        local lines = {}

        -- Si no es un cast de telestaff (que sustituimos por el aviso con Alt), respetamos el texto vanilla
        if not is_telestaff_cast and self.secondarytext:IsVisible() then
            local existing = self.secondarytext:GetString()
            if existing ~= nil and existing ~= "" then
                table.insert(lines, existing)
            end
        end

        -- Aviso de Telekinesis
        local target = GLOBAL.TheInput:GetWorldEntityUnderMouse()
        if IsValidTelekinesisTarget(player, target) then
            local tk_hint = IsHoldingTelestaff(player) and "[Ctrl + RMB] Telekinesis (Empowered)" or "[Ctrl + RMB] Telekinesis"
            table.insert(lines, tk_hint)
        end

        -- Aviso de Barrera mágica / Desinvocar
        if not IsCtrlDown() and (rmb_act == nil or is_telestaff_cast) then
            local shield_target = ResolveShieldTarget(player)
            if shield_target ~= nil then
                if shield_target:HasTag("wlom_shielded") then
                    table.insert(lines, "[RMB] Unsummon Shield")
                else
                    table.insert(lines, "[RMB] Summon Shield")
                end
            end
        end

        -- Aviso de Teletransporte con Alt + RMB cuando llevas Telestaff
        if is_telestaff_cast then
            table.insert(lines, "[Alt + RMB] Teleport")
        end

        if #lines > 0 then
            self.secondarytext:SetString(table.concat(lines, "\n"))
            self.secondarytext:SetColour(0.80, 0.50, 1, 1)
            self.secondarytext:Show()
        end
    end
end)

-- ==========================================
-- 4. STATEGRAPH: ANIMACIÓN DE CANALIZACIÓN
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