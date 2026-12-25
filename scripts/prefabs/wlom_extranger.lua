-- ===========================================================================
--                     WLOM EXTRANGER (CAVE EASTER EGG)
-- ===========================================================================

--   * scripts/prefabs/wlom_extranger.lua
--       Prefab principa
--   * scripts/wlom_extranger_data.lua
--       Datos y balance
--   * scripts/modmain/wlom_extranger_strings.lua
--       Textos
--   * scripts/modmain/wlom_extranger_world.lua
--       Hooks de mundo
--   * modmain.lua
--       Registro en PrefabFiles ("wlom_extranger") y carga mediante modimport
--       de wlom_extranger_strings.lua y wlom_extranger_world.lua.
--
--   * anim/wlom_extranger.zip  (compilado desde wlom_extranger.scml)
--       Bank/Build "wlom_extranger". Símbolos clave:
--         - ext_pc        : cuerpo (oscurecido por código con SetSymbolMultColour)
--         - ext_eye       : ojo base (con LightOverride = 1)
--         - ext_eye_blink : ojo cerrado (opcional; activar USE_BLINK_SYMBOL)
-- ===========================================================================

local DATA = require("wlom_extranger_data")
local CFG = DATA.CONFIG

local assets = {
    Asset("ANIM", "anim/wlom_extranger.zip"),
}

local PROTECT_MUST_TAGS = { "_combat" }
local PROTECT_CANT_TAGS = { "player", "INLIMBO", "FX", "NOCLICK", "wlom_extranger" }

local function S()
    return STRINGS.WLOM_EXTRANGER
end

local function PickRandom(tbl)
    if type(tbl) ~= "table" then
        return tbl
    end
    return tbl[math.random(#tbl)]
end

-- Baraja sin repetir hasta agotar la lista (y evita repetir el último al reiniciar)
local function PickFromDeck(inst, key, pool)
    if type(pool) ~= "table" then
        return pool
    end
    if #pool <= 1 then
        return pool[1]
    end

    inst._dialogue_decks = inst._dialogue_decks or {}
    local deck = inst._dialogue_decks[key]

    if deck == nil or #deck == 0 then
        deck = {}
        for i = 1, #pool do
            deck[i] = i
        end
        for i = #deck, 2, -1 do
            local j = math.random(i)
            deck[i], deck[j] = deck[j], deck[i]
        end

        -- Evita que la primera carta del nuevo mazo repita la última dicha
        local last = inst._dialogue_last ~= nil and inst._dialogue_last[key] or nil
        if last ~= nil and deck[#deck] == last then
            deck[1], deck[#deck] = deck[#deck], deck[1]
        end
        inst._dialogue_decks[key] = deck
    end

    local idx = table.remove(deck)
    inst._dialogue_last = inst._dialogue_last or {}
    inst._dialogue_last[key] = idx
    return pool[idx]
end

local function FormatLines(lines, ...)
    local args = { ... }
    local out = {}
    for i, line in ipairs(lines) do
        if #args > 0 and string.find(line, "%%s") ~= nil then
            out[i] = string.format(line, unpack(args))
        else
            out[i] = line
        end
    end
    return out
end

-- ===========================================================================
-- DETECCIÓN DE LUZ
-- ===========================================================================
local function IsActivelyEmittingLight(player)
    if player == nil or not player:IsValid() then
        return false
    end

    if not player._near_wlom_extranger
        and player.LightWatcher ~= nil
        and player.LightWatcher:GetLightValue() >= CFG.PLAYER_LIGHT_THRESH
    then
        return true
    end

    local inv = player.components.inventory
    if inv == nil then
        return false
    end

    for _, slot in pairs({ EQUIPSLOTS.HANDS, EQUIPSLOTS.HEAD, EQUIPSLOTS.BODY }) do
        local eq = inv:GetEquippedItem(slot)
        if eq ~= nil then
            if eq.prefab == "torch" or eq.prefab == "lighter" then
                return true
            end
            if eq.Light ~= nil and eq.Light:IsEnabled() then
                return true
            end
            if eq._light ~= nil and eq._light:IsValid() and eq._light.Light ~= nil and eq._light.Light:IsEnabled() then
                return true
            end
            if DATA.IsLightItem(eq) and eq.components.fueled ~= nil and eq.components.fueled.consuming then
                return true
            end
        end
    end

    return false
end

-- ===========================================================================
-- SISTEMA DE DIÁLOGO CON PAUSAS
-- ===========================================================================
local function StopDialogue(inst)
    if inst._seq_task ~= nil then
        inst._seq_task:Cancel()
        inst._seq_task = nil
    end
    if inst._talk_anim_task ~= nil then
        inst._talk_anim_task:Cancel()
        inst._talk_anim_task = nil
    end
    inst._speaking_seq = false
    if inst.components.talker ~= nil then
        inst.components.talker:ShutUp()
    end
end

local function CalcReadTime(text)
    return math.clamp(2.2 + (#text * 0.055), 3.5, 7.0)
end

local function SpeakSequence(inst, lines, pause_between, force, cooldown_after)
    if (inst._vanishing or inst._speaking_seq) and not force then
        return false
    end

    StopDialogue(inst)

    local list = type(lines) == "table" and lines or { lines }
    local pause = pause_between or 1.4
    local post_cd = cooldown_after ~= nil and cooldown_after or 4.5
    inst._speaking_seq = true

    local function SayNext(idx)
        if not inst:IsValid() then
            return
        end

        local text = list[idx]
        if text == nil then
            inst._speaking_seq = false
            inst._seq_task = nil
            inst._next_spontaneous_time = GetTime() + post_cd + math.random() * 2.0
            if CFG.USE_TALK_ANIM and not inst._vanishing then
                inst.AnimState:PlayAnimation("wlom_extranger_idle", true)
            end
            return
        end

        local dur = CalcReadTime(text)
        if inst.components.talker ~= nil then
            inst.components.talker:Say(text, dur)
        end

        if CFG.USE_TALK_ANIM then
            inst.AnimState:PlayAnimation("wlom_extranger_talk", true)
            inst._talk_anim_task = inst:DoTaskInTime(dur, function()
                inst._talk_anim_task = nil
                if inst:IsValid() and not inst._vanishing then
                    inst.AnimState:PlayAnimation("wlom_extranger_idle", true)
                end
            end)
        end

        inst._seq_task = inst:DoTaskInTime(dur + pause, function()
            SayNext(idx + 1)
        end)
    end

    SayNext(1)
    return true
end

local function SpeakRed(inst, text, force, cooldown_after)
    return SpeakSequence(inst, text, 0.8, force ~= false, cooldown_after)
end

-- ===========================================================================
-- PARPADEO POR CÓDIGO
-- ===========================================================================
local function SetEyeClosed(inst, closed)
    if CFG.USE_BLINK_SYMBOL then
        if closed then
            inst.AnimState:OverrideSymbol("ext_eye", "wlom_extranger", "ext_eye_blink")
        else
            inst.AnimState:ClearOverrideSymbol("ext_eye")
        end
    else
        if closed then
            inst.AnimState:HideSymbol("ext_eye")
        else
            inst.AnimState:ShowSymbol("ext_eye")
        end
    end
end

local function ScheduleNextBlink(inst)
    local delay = CFG.BLINK_MIN_DELAY + math.random() * (CFG.BLINK_MAX_DELAY - CFG.BLINK_MIN_DELAY)
    inst._blink_task = inst:DoTaskInTime(delay, function()
        if not inst:IsValid() or inst._vanishing then
            return
        end

        local double_blink = math.random() < CFG.DOUBLE_BLINK_CHANCE

        local function DoSingleBlink(on_done)
            if not inst:IsValid() or inst._vanishing then
                return
            end
            SetEyeClosed(inst, true)
            inst._blink_task = inst:DoTaskInTime(CFG.BLINK_DURATION, function()
                if not inst:IsValid() then
                    return
                end
                SetEyeClosed(inst, false)
                if on_done ~= nil then
                    on_done()
                end
            end)
        end

        if double_blink then
            DoSingleBlink(function()
                inst._blink_task = inst:DoTaskInTime(0.16, function()
                    DoSingleBlink(function()
                        ScheduleNextBlink(inst)
                    end)
                end)
            end)
        else
            DoSingleBlink(function()
                ScheduleNextBlink(inst)
            end)
        end
    end)
end

-- ===========================================================================
-- LOOT Y TRUEQUES
-- ===========================================================================
local function GiveItemStacked(inst, giver, prefab, count)
    local left = count or 1
    while left > 0 do
        local reward = SpawnPrefab(prefab)
        if reward == nil then
            return
        end

        if reward.components.stackable ~= nil and left > 1 then
            local maxsize = reward.components.stackable.maxsize or 1
            local give_now = math.min(left, maxsize)
            reward.components.stackable:SetStackSize(give_now)
            left = left - give_now
        else
            left = left - 1
        end

        if giver.components.inventory ~= nil then
            giver.components.inventory:GiveItem(reward, nil, inst:GetPosition())
        else
            reward.Transform:SetPosition(giver.Transform:GetWorldPosition())
        end
    end
end

local function RollDarknessLootPool(inst, giver, total_darkness)
    local remaining = total_darkness
    local totals = {}
    local got_jackpot = false

    while remaining > 0 do
        local total_weight = 0
        local affordable = {}

        for _, entry in ipairs(DATA.DARKNESS_LOOT_POOL) do
            if entry.cost <= remaining then
                total_weight = total_weight + entry.weight
                table.insert(affordable, entry)
            end
        end

        if #affordable == 0 then
            break
        end

        local roll = math.random() * total_weight
        local acc = 0
        local picked = affordable[#affordable]

        for _, entry in ipairs(affordable) do
            acc = acc + entry.weight
            if roll <= acc then
                picked = entry
                break
            end
        end

        remaining = remaining - picked.cost
        totals[picked.prefab] = (totals[picked.prefab] or 0) + (picked.count or 1)
        if picked.jackpot then
            got_jackpot = true
        end
    end

    for prefab, count in pairs(totals) do
        GiveItemStacked(inst, giver, prefab, count)
    end

    local strings = S()
    if got_jackpot then
        SpeakRed(inst, strings.DARKNESS_REWARD_JACKPOT)
        inst.SoundEmitter:PlaySound("dontstarve/common/together/atrium/repaired")
    else
        local key = total_darkness >= 10 and "darkness_big" or "darkness_small"
        local pool = total_darkness >= 10 and strings.DARKNESS_REWARD_BIG or strings.DARKNESS_REWARD_SMALL
        SpeakRed(inst, PickFromDeck(inst, key, pool))
        inst.SoundEmitter:PlaySound("dontstarve/common/nightmareAddFuel")
    end
end

-- ===========================================================================
-- CASTIGO DE CHARLIE Y DESAPARICIÓN
-- ===========================================================================
local function PunishWithCharlie(inst, target)
    if target == nil or not target:IsValid() then
        return
    end

    if target.SoundEmitter ~= nil then
        target.SoundEmitter:PlaySound("dontstarve/charlie/warn")
    end

    for i = 1, CFG.CHARLIE_HITS do
        local delay = 0.6 + (i - 1) * 0.7
        target:DoTaskInTime(delay, function()
            if not target:IsValid()
                or target.components.health == nil
                or target.components.health:IsDead()
            then
                return
            end

            if target.SoundEmitter ~= nil then
                target.SoundEmitter:PlaySound("dontstarve/charlie/attack")
            end

            local attacker = inst:IsValid() and inst or nil

            if target.components.combat ~= nil then
                target.components.combat:GetAttacked(attacker, CFG.CHARLIE_DAMAGE)
            end

            if CFG.CHARLIE_TRUE_DAMAGE > 0
                and target.components.health ~= nil
                and not target.components.health:IsDead()
            then
                target.components.health:DoDelta(-CFG.CHARLIE_TRUE_DAMAGE, nil, "charlie", false, attacker, true)
            end

            if target.components.sanity ~= nil then
                target.components.sanity:DoDelta(-TUNING.SANITY_MED)
            end

            local fx = SpawnPrefab("statue_transition_2")
            if fx ~= nil then
                local tx, ty, tz = target.Transform:GetWorldPosition()
                fx.Transform:SetPosition(tx, ty, tz)
            end
        end)
    end
end

local function SpawnBigVanishFX(x, y, z, angry)
    local prefab = angry and "statue_transition" or "statue_transition_2"
    local s = CFG.VANISH_FX_SCALE

    for _, y_off in ipairs({ 0, 3.2 }) do
        local fx = SpawnPrefab(prefab)
        if fx ~= nil then
            fx.Transform:SetPosition(x, y + y_off, z)
            fx.Transform:SetScale(s, s, s)
        end
    end
end

local function Vanish(inst, angry, punish_target)
    if inst._vanishing then
        return
    end
    inst._vanishing = true

    if inst._watch_task ~= nil then
        inst._watch_task:Cancel()
        inst._watch_task = nil
    end
    if inst._blink_task ~= nil then
        inst._blink_task:Cancel()
        inst._blink_task = nil
    end
    SetEyeClosed(inst, false)

    if inst.components.activatable ~= nil then
        inst.components.activatable.inactive = false
    end

    local x, y, z = inst.Transform:GetWorldPosition()

    if angry then
        local strings = S()
        local line = punish_target ~= nil and strings.PUNISH_NON_WLOM or PickRandom(strings.ANGRY_VANISH)
        SpeakRed(inst, line, true)
        inst.SoundEmitter:PlaySound("dontstarve/sanity/creature1/taunt")

        if punish_target ~= nil then
            PunishWithCharlie(inst, punish_target)
        end

        local remove_delay = punish_target ~= nil and 2.5 or 1.0
        inst:DoTaskInTime(remove_delay, function()
            if inst:IsValid() then
                SpawnBigVanishFX(x, y, z, true)
                inst:Remove()
            end
        end)
    else
        StopDialogue(inst)
        SpawnBigVanishFX(x, y, z, false)
        inst:Remove()
    end
end

-- ===========================================================================
-- EVENTOS DE DIÁLOGO, PROTECCIÓN Y VIGILANCIA
-- ===========================================================================
local function FindWiltolion(players_list)
    for _, p in ipairs(players_list) do
        if p:IsValid() and (p.prefab == "wiltolion" or p:HasTag("wiltolion")) then
            return p
        end
    end
    return nil
end

local function TryTriggerLightItemDialogue(inst, nearby_players)
    if inst._speaking_seq or inst._vanishing then
        return false
    end

    local now = GetTime()
    if inst._next_spontaneous_time ~= nil and now < inst._next_spontaneous_time then
        return false
    end

    local strings = S()
    for _, p in ipairs(nearby_players) do
        if p:IsValid() and p:HasTag("wlom") and p.components.inventory ~= nil then
            local uid = p.userid or p.GUID
            local st = inst._light_state[uid]
            if st == nil then
                st = { warned = false, dropped = false, repicked = false }
                inst._light_state[uid] = st
            end

            local has_light = p.components.inventory:FindItem(DATA.IsLightItem) ~= nil

            if has_light then
                if not st.warned then
                    st.warned = true
                    return SpeakRed(inst, PickFromDeck(inst, "warn_light", strings.WARN_LIGHT_ITEM), false, 3.5)
                elseif st.dropped and not st.repicked then
                    st.repicked = true
                    return SpeakRed(inst, PickFromDeck(inst, "repick_light", strings.LIGHT_PICKED_UP_AGAIN), false, 4.0)
                end
            else
                if st.warned and not st.dropped then
                    st.dropped = true
                    return SpeakRed(inst, PickFromDeck(inst, "drop_light", strings.LIGHT_DROPPED), false, 3.5)
                end
            end
        end
    end

    return false
end

local function TryTriggerEventDialogue(inst, nearby_players)
    if inst._speaking_seq or inst._vanishing then
        return false
    end

    local now = GetTime()
    if inst._next_spontaneous_time ~= nil and now < inst._next_spontaneous_time then
        return false
    end

    local wlom = nil
    local has_friend = false
    for _, p in ipairs(nearby_players) do
        if p:HasTag("wlom") then
            wlom = p
        else
            has_friend = true
        end
    end

    if wlom == nil then
        return false
    end

    -- Pequeña pausa al primer contacto visual para que no suelte texto en el frame 0
    if inst._first_seen_time == nil then
        inst._first_seen_time = now
        return false
    elseif (now - inst._first_seen_time) < 1.0 then
        return false
    end

    local events = S().EVENTS

    -- 1. Primer encuentro persistente en TheWorld
    TheWorld._wlom_met_extranger = TheWorld._wlom_met_extranger or {}
    local uid = wlom.userid or "host"

    if not TheWorld._wlom_met_extranger[uid] then
        TheWorld._wlom_met_extranger[uid] = true
        inst._events_seen.first_meet = true
        return SpeakSequence(inst, events.first_meet, 1.5, false, 4.0)
    elseif not inst._events_seen.first_meet then
        inst._events_seen.first_meet = true
        return SpeakSequence(inst, events.reunion, 1.2, false, 3.5)
    end

    -- 2. Reacciones a ítems de luz en inventario (sin cortar el saludo ni repetirse)
    if TryTriggerLightItemDialogue(inst, nearby_players) then
        return true
    end

    -- 3. Wiltolion presente aquí
    local wilt_near = FindWiltolion(nearby_players)
    if wilt_near ~= nil and not inst._events_seen.wiltolion_nearby then
        inst._events_seen.wiltolion_nearby = true
        inst._events_seen.wiltolion_in_server = true
        local name = wilt_near:GetDisplayName() or "that sun-beast"
        return SpeakSequence(inst, FormatLines(events.wiltolion_nearby, name), 1.6, false, 5.5)
    end

    -- 4. Wlom acompañado en oscuridad total
    if has_friend and not inst._events_seen.with_friend then
        inst._events_seen.with_friend = true
        return SpeakSequence(inst, events.with_friend, 1.5, false, 5.5)
    end

    -- 5. Wiltolion en el servidor (en otro punto del mapa)
    if not inst._events_seen.wiltolion_in_server then
        local wilt_any = FindWiltolion(AllPlayers)
        if wilt_any ~= nil then
            inst._events_seen.wiltolion_in_server = true
            local name = wilt_any:GetDisplayName() or "that sun-beast"
            return SpeakSequence(inst, FormatLines(events.wiltolion_in_server, name), 1.6, false, 5.5)
        end
    end

    -- 6. Cordura baja de Wlom (< 25%)
    if not inst._events_seen.low_sanity
        and wlom.components.sanity ~= nil
        and wlom.components.sanity:GetPercent() < 0.25
    then
        inst._events_seen.low_sanity = true
        return SpeakSequence(inst, events.low_sanity, 1.4, false, 5.5)
    end

    return false
end

local function ProtectWlomFromMobs(inst)
    local x, y, z = inst.Transform:GetWorldPosition()
    local mobs = TheSim:FindEntities(x, y, z, CFG.PROTECT_RADIUS, PROTECT_MUST_TAGS, PROTECT_CANT_TAGS)

    for _, mob in ipairs(mobs) do
        if mob:IsValid()
            and mob.components.combat ~= nil
            and (mob.components.health == nil or not mob.components.health:IsDead())
        then
            local target = mob.components.combat.target
            if target ~= nil and target:IsValid() and target:HasTag("wlom") then
                mob.components.combat:DropTarget()
                if mob.components.combat.BlankOutAttacks ~= nil then
                    mob.components.combat:BlankOutAttacks(2.5)
                end

                if mob.components.hauntable ~= nil
                    and mob.components.hauntable.panicable ~= false
                    and not mob.components.hauntable.panic
                then
                    mob.components.hauntable:Panic(CFG.PANIC_DURATION)
                end
            end
        end
    end
end

local function OnWatchTick(inst)
    if inst._vanishing or not inst:IsValid() then
        return
    end

    local x, y, z = inst.Transform:GetWorldPosition()
    local nearby = FindPlayersInRange(x, y, z, CFG.PLAYER_CHECK_RADIUS, true)

    -- 1. Luz directa sobre Stranger (ignorando nuestra propia luz de aura en host local)
    local has_external_light = false
    if inst._client_light ~= nil then
        if not TheWorld:HasTag("cave") and TheWorld.state.isday then
            has_external_light = true
        else
            local ents = TheSim:FindEntities(x, y, z, 12, nil, { "INLIMBO", "wlom_client_light" })
            for _, ent in ipairs(ents) do
                if ent.Light ~= nil and ent.Light:IsEnabled() then
                    has_external_light = true
                    break
                end
            end
        end
    else
        local my_light = inst.LightWatcher ~= nil and inst.LightWatcher:GetLightValue() or 0
        has_external_light = my_light >= CFG.LIGHT_VANISH_THRESH
    end

    if has_external_light then
        local culprit = nil
        for _, p in ipairs(nearby) do
            if not p:HasTag("wlom") then
                culprit = p
                break
            end
        end
        Vanish(inst, true, culprit)
        return
    end

    -- 2. Nadie cerca -> se esfuma en silencio
    local players = FindPlayersInRange(x, y, z, CFG.DESPAWN_FAR_RADIUS, true)
    if #players == 0 then
        Vanish(inst, false)
        return
    end

    -- 3. Revisar luz activa (si alguien ilumina, desaparece al instante)
    for _, p in ipairs(nearby) do
        if IsActivelyEmittingLight(p) then
            local culprit = (not p:HasTag("wlom")) and p or nil
            Vanish(inst, true, culprit)
            return
        end
    end

    ProtectWlomFromMobs(inst)
    TryTriggerEventDialogue(inst, nearby)
end

-- ===========================================================================
-- INTERACCIÓN (HABLAR Y TRADEAR)
-- ===========================================================================
local function OnActivate(inst, doer)
    if inst._vanishing or inst._speaking_seq then
        inst:DoTaskInTime(0.5, function()
            if inst:IsValid() and not inst._vanishing and inst.components.activatable ~= nil then
                inst.components.activatable.inactive = true
            end
        end)
        return true
    end

    local strings = S()
    if doer ~= nil and doer:HasTag("wlom") then
        SpeakSequence(inst, PickFromDeck(inst, "talk_wlom", strings.TALK_WLOM), 1.5, false, 4.5)
    else
        SpeakSequence(inst, PickFromDeck(inst, "talk_other", strings.TALK_OTHER), 1.0, false, 3.5)
    end

    inst:DoTaskInTime(2.0, function()
        if inst:IsValid() and not inst._vanishing and inst.components.activatable ~= nil then
            inst.components.activatable.inactive = true
        end
    end)

    return true
end

local function HasDoneOnceTrade(giver, prefab)
    if giver == nil or prefab == nil or TheWorld == nil then
        return false
    end
    local store = TheWorld._wlom_extranger_once
    if store == nil then
        return false
    end
    local uid = giver.userid or "host"
    return store[uid] ~= nil and store[uid][prefab] == true
end

local function MarkOnceTradeDone(giver, prefab)
    if giver == nil or prefab == nil or TheWorld == nil then
        return
    end
    TheWorld._wlom_extranger_once = TheWorld._wlom_extranger_once or {}
    local uid = giver.userid or "host"
    TheWorld._wlom_extranger_once[uid] = TheWorld._wlom_extranger_once[uid] or {}
    TheWorld._wlom_extranger_once[uid][prefab] = true
end

local function CanAcceptTrade(inst, item, giver)
    if inst._vanishing or giver == nil or not giver:HasTag("wlom") then
        return false
    end

    if item.prefab == "wlom_darkness" then
        local key = giver.userid or giver.GUID
        if not inst._warned_darkness[key] then
            return false
        end
        inst._pending_darkness_stack = item
        return true
    end

    local trade = DATA.TRADES[item.prefab]
    if trade == nil then
        return false
    end

    if trade.once_per_player and HasDoneOnceTrade(giver, item.prefab) then
        return false
    end

    return true
end

local function OnTradeAccepted(inst, giver, item)
    if giver == nil or not giver:IsValid() then
        return
    end

    if item ~= nil and item.prefab == "wlom_darkness" then
        local total = (item.components.stackable ~= nil and item.components.stackable:StackSize()) or 1
        local orig_stack = inst._pending_darkness_stack
        inst._pending_darkness_stack = nil

        if orig_stack ~= nil and orig_stack:IsValid() and orig_stack ~= item and orig_stack.prefab == "wlom_darkness" then
            local extra = (orig_stack.components.stackable ~= nil and orig_stack.components.stackable:StackSize()) or 1
            total = total + extra
            if giver.components.inventory ~= nil then
                giver.components.inventory:RemoveItem(orig_stack, true)
            end
            orig_stack:Remove()
        end

        RollDarknessLootPool(inst, giver, total)
        return
    end

    local trade = item ~= nil and DATA.TRADES[item.prefab] or nil
    if trade == nil then
        return
    end

    if trade.rewards ~= nil then
        for _, entry in ipairs(trade.rewards) do
            GiveItemStacked(inst, giver, entry.prefab, entry.count or 1)
        end
    elseif trade.reward ~= nil then
        GiveItemStacked(inst, giver, trade.reward, trade.count or 1)
    end

    if trade.once_per_player then
        MarkOnceTradeDone(giver, item.prefab)
    end

    SpeakRed(inst, S().TRADES[item.prefab] or "...")
    inst.SoundEmitter:PlaySound("dontstarve/common/nightmareAddFuel")
end

local function OnTradeRefused(inst, giver, item)
    inst._pending_darkness_stack = nil
    if giver ~= nil and giver:HasTag("wlom") then
        if item ~= nil and item.prefab == "wlom_darkness" then
            local key = giver.userid or giver.GUID
            if not inst._warned_darkness[key] then
                inst._warned_darkness[key] = true
                SpeakRed(inst, S().DARKNESS_WARN)
                return
            end
        end

        local trade = item ~= nil and DATA.TRADES[item.prefab] or nil
        if trade ~= nil and trade.once_per_player and HasDoneOnceTrade(giver, item.prefab) then
            SpeakRed(inst, PickFromDeck(inst, "trade_already", S().TRADE_ALREADY_DONE))
            return
        end

        SpeakRed(inst, PickFromDeck(inst, "trade_refuse", S().TRADE_REFUSE))
    end
end

-- ===========================================================================
-- EFECTOS DE CLIENTE: AURA DE OSCURIDAD + MÚSICA
-- ===========================================================================
local function SetupClientDarkAura(inst)
    inst._aura_active = false
    inst._client_light = nil

    local function EnableAura(player)
        inst._aura_active = true
        player._near_wlom_extranger = true
        player:PushEvent("wlom_extranger_aura", { active = true })

        if inst._client_light == nil or not inst._client_light:IsValid() then
            local light_ent = CreateEntity()
            light_ent.entity:AddTransform()
            light_ent.entity:AddLight()
            light_ent:AddTag("FX")
            light_ent:AddTag("NOCLICK")
            light_ent:AddTag("wlom_client_light")
            light_ent.persists = false

            light_ent.Light:SetRadius(CFG.CLIENT_LIGHT_RADIUS)
            light_ent.Light:SetFalloff(CFG.CLIENT_LIGHT_FALLOFF)
            light_ent.Light:SetIntensity(CFG.CLIENT_LIGHT_INTENSITY)
            light_ent.Light:SetColour(unpack(CFG.CLIENT_LIGHT_COLOUR))
            light_ent.Light:Enable(true)

            light_ent.entity:SetParent(player.entity)
            light_ent.Transform:SetPosition(0, 0, 0)
            inst._client_light = light_ent
        end
    end

    local function DisableAura(player)
        inst._aura_active = false
        if inst._client_light ~= nil then
            if inst._client_light:IsValid() then
                inst._client_light:Remove()
            end
            inst._client_light = nil
        end

        if player ~= nil and player:IsValid() then
            player._near_wlom_extranger = false
            player:PushEvent("wlom_extranger_aura", { active = false })
        end
    end

    inst._aura_task = inst:DoPeriodicTask(0.25, function()
        local p = ThePlayer
        if p == nil or not p:IsValid() or not p:HasTag("wlom") then
            return
        end

        local dsq = inst:GetDistanceSqToInst(p)
        local rsq = CFG.DARK_AURA_RADIUS * CFG.DARK_AURA_RADIUS

        if dsq <= rsq and not inst._aura_active then
            EnableAura(p)
        elseif dsq > rsq and inst._aura_active then
            DisableAura(p)
        end
    end)

    inst:ListenForEvent("onremove", function()
        if inst._aura_task ~= nil then
            inst._aura_task:Cancel()
            inst._aura_task = nil
        end
        if inst._aura_active then
            DisableAura(ThePlayer)
        end
    end)
end

local function SetupClientMusic(inst)
    if CFG.MUSIC_EVENT == nil then
        return
    end

    inst._music_playing = false
    inst._music_task = inst:DoPeriodicTask(0.5, function()
        if ThePlayer == nil or not ThePlayer:IsValid() or TheFocalPoint == nil then
            return
        end

        local dsq = inst:GetDistanceSqToInst(ThePlayer)
        local rsq = CFG.MUSIC_RADIUS * CFG.MUSIC_RADIUS

        if dsq <= rsq and not inst._music_playing then
            inst._music_playing = true
            TheFocalPoint.SoundEmitter:PlaySound(CFG.MUSIC_EVENT, "wlom_extranger_bgm")
        elseif dsq > rsq and inst._music_playing then
            inst._music_playing = false
            TheFocalPoint.SoundEmitter:KillSound("wlom_extranger_bgm")
        end
    end)

    inst:ListenForEvent("onremove", function()
        if inst._music_task ~= nil then
            inst._music_task:Cancel()
            inst._music_task = nil
        end
        if inst._music_playing and TheFocalPoint ~= nil then
            TheFocalPoint.SoundEmitter:KillSound("wlom_extranger_bgm")
            inst._music_playing = false
        end
    end)
end

-- ===========================================================================
-- PREFAB
-- ===========================================================================
local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddLightWatcher()
    inst.entity:AddNetwork()

    MakeObstaclePhysics(inst, 2)

    inst.Transform:SetScale(CFG.SCALE, CFG.SCALE, CFG.SCALE)

    inst.AnimState:SetBank("wlom_extranger")
    inst.AnimState:SetBuild("wlom_extranger")
    inst.AnimState:PlayAnimation("wlom_extranger_idle", true)

    local d = CFG.BODY_DARKNESS
    inst.AnimState:SetSymbolMultColour("ext_pc", d, d, d, CFG.BODY_ALPHA)
    inst.AnimState:SetSymbolLightOverride("ext_eye", 1)

    inst:AddTag("wlom_extranger")
    inst:AddTag("trader")

    inst:AddComponent("talker")
    inst.components.talker.fontsize = 36
    inst.components.talker.font = TALKINGFONT
    inst.components.talker.colour = Vector3(0.95, 0.15, 0.15)
    inst.components.talker.offset = Vector3(0, CFG.TALK_OFFSET_Y, 0)

    if not TheNet:IsDedicated() then
        inst:AddComponent("highlight")
        inst.components.highlight.Highlight = function() end
        inst.components.highlight.UnHighlight = function() end

        SetupClientDarkAura(inst)
        SetupClientMusic(inst)
    end

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    -- Garantiza que solo exista un wlom_extranger activo a la vez en el mundo
    if TheWorld._wlom_extranger ~= nil
        and TheWorld._wlom_extranger:IsValid()
        and TheWorld._wlom_extranger ~= inst
    then
        inst:DoTaskInTime(0, inst.Remove)
        return inst
    end

    TheWorld._wlom_extranger = inst
    inst:ListenForEvent("onremove", function()
        if TheWorld ~= nil and TheWorld._wlom_extranger == inst then
            TheWorld._wlom_extranger = nil
        end
    end)

    inst._warned_darkness = {}
    inst._events_seen = {}
    inst._light_state = {}

    inst:AddComponent("inspectable")

    inst:AddComponent("activatable")
    inst.components.activatable.OnActivate = OnActivate
    inst.components.activatable.quickaction = true
    inst.components.activatable.standingaction = true

    inst:AddComponent("trader")
    inst.components.trader:SetAcceptTest(CanAcceptTrade)
    inst.components.trader.onaccept = OnTradeAccepted
    inst.components.trader.onrefuse = OnTradeRefused

    inst._watch_task = inst:DoPeriodicTask(0.5, OnWatchTick)
    ScheduleNextBlink(inst)

    return inst
end

return Prefab("wlom_extranger", fn, assets)