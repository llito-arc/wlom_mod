local Config = require("prefabs/wlom_tree/config")
local Garden = require("prefabs/wlom_tree/garden")

local M = {}

local SHADOW_ASSETS = {
    Asset("ANIM", "anim/shadow_insanity1_basic.zip"),
    Asset("ANIM", "anim/shadow_insanity2_basic.zip"),
    Asset("ANIM", "anim/shadow_insanity3_basic.zip"),
}

-- ==========================================
-- REGISTRO GLOBAL DE ÁRBOLES GIGANTES
-- ==========================================
function M.RegisterHumongous(inst)
    if TheWorld._wlom_humongous_trees == nil then
        TheWorld._wlom_humongous_trees = {}
    end
    TheWorld._wlom_humongous_trees[inst] = true
end

function M.UnregisterHumongous(inst)
    if TheWorld._wlom_humongous_trees ~= nil then
        TheWorld._wlom_humongous_trees[inst] = nil
    end
end

function M.IsTooCloseToHumongous(inst)
    return Garden.IsTooCloseToHumongous(inst)
end

-- ==========================================
-- REUBICACIÓN DE ENTIDADES AL CRECER
-- ==========================================
local RELOCATE_CANT_TAGS = { "INLIMBO", "FX", "CLASSIFIED", "DECOR", "NOCLICK", "wlom_tree_humongous" }

local function FindSafeRelocatePos(cx, cz, base_angle, is_structure)
    local radii = { 5.8, 7.2, 9.0, 11.5 }
    local origin = Vector3(cx, 0, cz)

    for _, dist in ipairs(radii) do
        local offset = FindWalkableOffset(origin, base_angle, dist, 12, true, false)
        if offset ~= nil then
            local nx, nz = cx + offset.x, cz + offset.z
            if not is_structure or TheSim:CountEntities(nx, 0, nz, 1.5, nil, RELOCATE_CANT_TAGS) == 0 then
                return nx, nz
            end
        end
    end

    local fallback = FindWalkableOffset(origin, base_angle, 6.2, 16, true, true)
    if fallback ~= nil then
        return cx + fallback.x, cz + fallback.z
    end
    return nil, nil
end

function M.RelocateNearbyEntities(origin_inst)
    local cx, _, cz = origin_inst.Transform:GetWorldPosition()
    local clear_radius = Config.EVOLVE_CLEAR_RADIUS or 5.2
    local ents = TheSim:FindEntities(cx, 0, cz, clear_radius, nil, RELOCATE_CANT_TAGS)

    for _, ent in ipairs(ents) do
        if ent ~= origin_inst and ent:IsValid() and ent.Transform ~= nil and ent.entity:GetParent() == nil then
            local ex, ey, ez = ent.Transform:GetWorldPosition()
            local dx, dz = ex - cx, ez - cz
            local angle = (dx * dx + dz * dz) > 0.01 and math.atan2(-dz, dx) or (math.random() * TWOPI)
            local is_structure = ent:HasTag("structure") or ent:HasTag("plant") or ent:HasTag("wall")

            local nx, nz = FindSafeRelocatePos(cx, cz, angle, is_structure)
            if nx ~= nil and nz ~= nil then
                if ent.Physics ~= nil then
                    ent.Physics:Teleport(nx, ey, nz)
                else
                    ent.Transform:SetPosition(nx, ey, nz)
                end

                if ent:HasTag("player") or is_structure then
                    Garden.SpawnDarkPuff(Vector3(nx, 0, nz))
                end
            end
        end
    end
end

-- ==========================================
-- FEEDBACK VISUAL, ATMÓSFERA Y AVISOS DE WLOM
-- ==========================================
local function SayNearbyWlom(inst, line)
    local x, _, z = inst.Transform:GetWorldPosition()
    local players = FindPlayersInRange(x, 0, z, 34, true)
    for _, player in ipairs(players) do
        if player.prefab == "wlom" and player.components.talker ~= nil then
            player.components.talker:Say(line)
        end
    end
end

local function IsRitualDarkTime()
    if TheWorld:HasTag("cave") then
        return true
    end
    return TheWorld.state.isnight and not TheWorld.state.isfullmoon
end

local function PlayProgressPulse(inst, line, sound)
    local x, y, z = inst.Transform:GetWorldPosition()
    Garden.SpawnDarkPuff(Vector3(x, y + 1.5, z))
    inst.SoundEmitter:PlaySound(sound or "dontstarve/forest/treeGrow")
    ShakeAllCameras(CAMERASHAKE.FULL, 0.45, 0.025, 0.28, inst, 24)

    inst.AnimState:SetAddColour(0.40, 0.10, 0.62, 0)
    inst:DoTaskInTime(0.4, function()
        if inst:IsValid() and not inst:HasTag("burnt") then
            if inst._ritual_active then
                inst.AnimState:SetAddColour(0.14, 0.03, 0.24, 0)
            else
                inst.AnimState:SetAddColour(0, 0, 0, 0)
            end
        end
    end)

    if line ~= nil then
        SayNearbyWlom(inst, line)
    end
end

local function SpawnRitualAmbientFX(inst)
    local x, _, z = inst.Transform:GetWorldPosition()
    local angle = math.random() * TWOPI
    local dist = 1.6 + math.random() * 3.8
    local fx = SpawnPrefab("statue_transition_2")
    if fx ~= nil then
        fx.Transform:SetPosition(x + math.cos(angle) * dist, 0, z + math.sin(angle) * dist)
        local s = 0.55 + math.random() * 0.35
        fx.Transform:SetScale(s, s, s)
    end
end

-- ==========================================
-- GESTIÓN DE OLEADAS DEL RITUAL
-- ==========================================
local function ClearRitualShadows(inst)
    if inst._ritual_shadows == nil then
        return
    end
    for shadow in pairs(inst._ritual_shadows) do
        if shadow:IsValid() then
            shadow:DespawnRitualShadow()
        end
    end
    inst._ritual_shadows = {}
end

local function CountActiveShadows(inst)
    if inst._ritual_shadows == nil then
        return 0, 0, 0
    end
    local total, hunters, heralds = 0, 0, 0
    for shadow in pairs(inst._ritual_shadows) do
        if shadow:IsValid() and not shadow._despawning and not (shadow.components.health ~= nil and shadow.components.health:IsDead()) then
            total = total + 1
            if shadow._variant == "hunter" then
                hunters = hunters + 1
            elseif shadow._variant == "herald" then
                heralds = heralds + 1
            end
        else
            inst._ritual_shadows[shadow] = nil
        end
    end
    return total, hunters, heralds
end

-- Escalado por oleadas con pausas de respiro entre cada tanda
local function GetWaveConfig(progress_pct)
    if progress_pct >= 0.70 then
        return {
            cooldown    = 11,
            stalkers    = 5,
            hunters     = 2,
            max_active  = 14,
            max_hunters = 3,
        }
    elseif progress_pct >= 0.35 then
        return {
            cooldown    = 12,
            stalkers    = 4,
            hunters     = 1,
            max_active  = 12,
            max_hunters = 2,
        }
    end
    return {
        cooldown    = 13,
        stalkers    = 3,
        hunters     = 1,
        max_active  = 10,
        max_hunters = 2,
    }
end

local function SpawnSingleShadow(inst, variant, angle, dist, delay)
    local x, _, z = inst.Transform:GetWorldPosition()
    local sx = x + math.cos(angle) * dist
    local sz = z + math.sin(angle) * dist

    inst:DoTaskInTime(delay, function()
        if not inst:IsValid() or not inst._ritual_active or inst:HasTag("burnt") then
            return
        end
        local shadow = SpawnPrefab("wlom_ritual_shadow")
        if shadow ~= nil then
            shadow.Transform:SetPosition(sx, 0, sz)
            if variant ~= nil and variant ~= "stalker" then
                shadow:SetShadowVariant(variant)
            end
            shadow:SetRitualTarget(inst)
            inst._ritual_shadows = inst._ritual_shadows or {}
            inst._ritual_shadows[shadow] = true
        end
    end)
end

local function SpawnRitualWave(inst, wave)
    local active_total, active_hunters = CountActiveShadows(inst)
    local slots = wave.max_active - active_total
    if slots <= 0 then
        return
    end

    local min_d = Config.RITUAL_SPAWN_DIST_MIN or 24
    local max_d = Config.RITUAL_SPAWN_DIST_MAX or 32

    -- Dos ángulos opuestos para forzar movimiento alrededor del claro
    local angle_a = math.random() * TWOPI
    local angle_b = angle_a + PI + (math.random() - 0.5) * 0.8

    inst.SoundEmitter:PlaySound("dontstarve/sanity/creature2/taunt")
    ShakeAllCameras(CAMERASHAKE.FULL, 0.3, 0.018, 0.2, inst, 26)

    -- 1. Cazadoras (a por el jugador)
    local hunters_to_spawn = math.min(wave.hunters, math.max(0, wave.max_hunters - active_hunters), slots)
    for i = 1, hunters_to_spawn do
        local base_angle = (i % 2 == 1) and angle_a or angle_b
        local angle = base_angle + (math.random() - 0.5) * 0.5
        local dist = min_d + math.random() * (max_d - min_d)
        SpawnSingleShadow(inst, "hunter", angle, dist, (i - 1) * 0.4)
        slots = slots - 1
    end

    -- 2. Acechadoras (en manada a por el árbol)
    local stalkers_to_spawn = math.min(wave.stalkers, slots)
    for i = 1, stalkers_to_spawn do
        local base_angle = (i % 2 == 1) and angle_b or angle_a
        local angle = base_angle + (math.random() - 0.5) * 0.8
        local dist = min_d + math.random() * (max_d - min_d)
        SpawnSingleShadow(inst, "stalker", angle, dist, 0.2 + (i - 1) * 0.25)
    end
end

local function SpawnRitualHerald(inst)
    local min_d = Config.RITUAL_SPAWN_DIST_MIN or 24
    local max_d = Config.RITUAL_SPAWN_DIST_MAX or 32
    local angle = math.random() * TWOPI
    local dist = min_d + math.random() * (max_d - min_d)

    PlayProgressPulse(
        inst,
        "A deeper shadow is rising! Don't let it reach the trunk!",
        "dontstarve/sanity/creature3/taunt"
    )
    SpawnSingleShadow(inst, "herald", angle, dist, 0.5)
end

function M.StopRitual(inst)
    inst._ritual_active = false
    if inst._ritual_task ~= nil then
        inst._ritual_task:Cancel()
        inst._ritual_task = nil
    end
    if inst._ritual_fx_task ~= nil then
        inst._ritual_fx_task:Cancel()
        inst._ritual_fx_task = nil
    end
    if inst:IsValid() and not inst:HasTag("burnt") then
        inst.AnimState:SetAddColour(0, 0, 0, 0)
        Garden.UpdateTreeLight(inst)
    end
    ClearRitualShadows(inst)
end

-- Falla la noche: reinicia progreso y vida, y baja felicidad para no repetirse si se ignora
function M.FailRitual(inst)
    if not inst._ritual_active then
        return
    end

    M.StopRitual(inst)
    inst._ritual_progress = 0
    inst._ritual_hp = nil
    inst._ritual_milestone = 0
    inst._ritual_herald_spawned = false
    inst._ritual_last_regen_cycle = nil
    inst._ritual_failed_cycle = TheWorld.state.cycles

    local loss = Config.RITUAL_FAIL_HAPPINESS_LOSS or 40
    inst._happiness_base = math.max(0, (inst._happiness_base or 0) - loss)

    Garden.SpawnDarkPuff(inst:GetPosition())
    inst.SoundEmitter:PlaySound("dontstarve/sanity/creature1/die")
    Garden.UpdateFlowerVisuals(inst)
    SayNearbyWlom(inst, "It couldn't withstand them... I'll have to tend to it again.")
end

-- Al amanecer conserva tanto el progreso acumulado como la vida restante
local function PauseRitualAtDawn(inst)
    M.StopRitual(inst)
    Garden.SpawnDarkPuff(inst:GetPosition())
    SayNearbyWlom(inst, "Dawn is breaking... it'll hold its strength until nightfall.")
end

function M.DamageRitualTree(inst, amount)
    if not inst._ritual_active or inst:HasTag("burnt") or not inst:IsValid() then
        return
    end

    local max_hp = Config.RITUAL_TREE_MAX_HP or 320
    inst._ritual_hp = math.max(0, (inst._ritual_hp or max_hp) - amount)

    Garden.SpawnDarkPuff(inst:GetPosition())
    inst.SoundEmitter:PlaySound("dontstarve/wilson/hit_nightmare")
    ShakeAllCameras(CAMERASHAKE.FULL, 0.25, 0.02, 0.2, inst, 18)

    inst.AnimState:SetAddColour(0.55, 0.05, 0.50, 0)
    inst:DoTaskInTime(0.18, function()
        if inst:IsValid() and not inst:HasTag("burnt") then
            if inst._ritual_active then
                inst.AnimState:SetAddColour(0.14, 0.03, 0.24, 0)
            else
                inst.AnimState:SetAddColour(0, 0, 0, 0)
            end
        end
    end)

    local hp_pct = inst._ritual_hp / max_hp
    if inst._ritual_hp <= 0 then
        M.FailRitual(inst)
    elseif hp_pct <= 0.25 and not inst._warned_hp_25 then
        inst._warned_hp_25 = true
        inst._warned_hp_60 = true
        SayNearbyWlom(inst, "It can't take much more! Clear them out!")
    elseif hp_pct <= 0.60 and not inst._warned_hp_60 then
        inst._warned_hp_60 = true
        SayNearbyWlom(inst, "The shadows are hurting it... hold them back!")
    end
end

function M.CanStartRitual(inst)
    if not Config.HUMONGOUS_REQUIREMENT_ENABLED then
        return false
    end
    if inst:HasTag("burnt") or inst.size ~= "tall" or inst._ritual_active or inst._humongous_unlocked then
        return false
    end
    if not IsRitualDarkTime() then
        return false
    end
    if inst._ritual_failed_cycle == TheWorld.state.cycles then
        return false
    end

    local stage = Garden.GetStageData(inst)
    if (inst._night_progress or 0) < stage.night_time then
        return false
    end
    if Garden.GetHappiness(inst) < Config.HAPPINESS_MAX then
        return false
    end
    if M.IsTooCloseToHumongous(inst) then
        return false
    end

    return true
end

local function OnRitualTick(inst)
    if not inst:IsValid() or inst:HasTag("burnt") then
        M.StopRitual(inst)
        return
    end

    -- Si aparece un árbol gigante cerca mientras el ritual está activo, se cancela sin penalizar felicidad
    if M.IsTooCloseToHumongous(inst) then
        M.StopRitual(inst)
        inst._ritual_progress = 0
        inst._ritual_hp = nil
        inst._ritual_milestone = 0
        inst._ritual_herald_spawned = false
        return
    end

    if not IsRitualDarkTime() then
        PauseRitualAtDawn(inst)
        return
    end

    local total_needed = Config.RITUAL_TOTAL_TIME or (TUNING.TOTAL_DAY_TIME * 0.5)
    inst._ritual_progress = (inst._ritual_progress or 0) + 1
    local pct = inst._ritual_progress / total_needed

    -- Evolución inmediata al completar el contador
    if inst._ritual_progress >= total_needed then
        M.StopRitual(inst)
        inst._humongous_unlocked = true
        SayNearbyWlom(inst, "We held them off... it's finally awakening!")
        if inst.EvolveToHumongous ~= nil then
            inst:EvolveToHumongous()
        elseif inst.CheckTreeGrowth ~= nil then
            inst:CheckTreeGrowth()
        end
        return
    end

    -- Pulsos de progreso al cruzar 33%, 66% y aparición del Heraldo al 75%
    local milestone = inst._ritual_milestone or 0
    if pct >= 0.75 and not inst._ritual_herald_spawned then
        inst._ritual_herald_spawned = true
        inst._ritual_milestone = math.max(milestone, 2)
        SpawnRitualHerald(inst)
    elseif pct >= 0.66 and milestone < 2 then
        inst._ritual_milestone = 2
        PlayProgressPulse(inst, "Almost there! The shadows are getting desperate!")
    elseif pct >= 0.33 and milestone < 1 then
        inst._ritual_milestone = 1
        PlayProgressPulse(inst, "Its roots are drinking the dark... it's starting to shift.")
    end

    -- Disparo de oleadas con pausas de respiro
    inst._ritual_wave_cd = (inst._ritual_wave_cd or 0) - 1
    if inst._ritual_wave_cd <= 0 then
        local wave = GetWaveConfig(pct)
        SpawnRitualWave(inst, wave)
        inst._ritual_wave_cd = wave.cooldown
    end
end

function M.StartRitual(inst)
    if inst._ritual_active or M.IsTooCloseToHumongous(inst) then
        return
    end

    local max_hp = Config.RITUAL_TREE_MAX_HP or 320
    local is_continuing = (inst._ritual_progress or 0) > 0 and inst._ritual_hp ~= nil

    if is_continuing then
        if inst._ritual_last_regen_cycle ~= TheWorld.state.cycles then
            local regen = max_hp * (Config.RITUAL_NIGHT_REGEN_PCT or 0.25)
            inst._ritual_hp = math.min(max_hp, inst._ritual_hp + regen)
            inst._ritual_last_regen_cycle = TheWorld.state.cycles
        end
    else
        inst._ritual_hp = max_hp
        inst._ritual_milestone = 0
        inst._ritual_herald_spawned = false
        inst._ritual_last_regen_cycle = TheWorld.state.cycles
    end

    local hp_pct = inst._ritual_hp / max_hp
    inst._warned_hp_60 = hp_pct <= 0.60
    inst._warned_hp_25 = hp_pct <= 0.25

    inst._ritual_active = true
    inst._ritual_wave_cd = 3 -- Primera oleada a los 3 s
    inst._ritual_shadows = {}

    inst.AnimState:SetAddColour(0.14, 0.03, 0.24, 0)
    Garden.SpawnDarkPuff(inst:GetPosition())
    inst.SoundEmitter:PlaySound("dontstarve/sanity/creature1/taunt")
    ShakeAllCameras(CAMERASHAKE.FULL, 0.35, 0.02, 0.22, inst, 24)

    if is_continuing then
        SayNearbyWlom(inst, "Night falls again... the ritual resumes!")
    else
        SayNearbyWlom(inst, "The dark is gathering around the roots... I have to defend it!")
    end

    inst._ritual_task = inst:DoPeriodicTask(1, OnRitualTick)
    inst._ritual_fx_task = inst:DoPeriodicTask(2.5, SpawnRitualAmbientFX)
end

function M.TryStartRitual(inst)
    if M.CanStartRitual(inst) then
        M.StartRitual(inst)
    end
end

function M.OnSave(inst, data)
    data.ritual_progress         = inst._ritual_progress
    data.ritual_hp               = inst._ritual_hp
    data.ritual_milestone        = inst._ritual_milestone
    data.ritual_herald_spawned   = inst._ritual_herald_spawned
    data.ritual_failed_cycle     = inst._ritual_failed_cycle
    data.ritual_last_regen_cycle = inst._ritual_last_regen_cycle
end

function M.OnLoad(inst, data)
    if data == nil then
        return
    end
    inst._ritual_progress         = data.ritual_progress or 0
    inst._ritual_hp               = data.ritual_hp
    inst._ritual_milestone        = data.ritual_milestone or 0
    inst._ritual_herald_spawned   = data.ritual_herald_spawned or false
    inst._ritual_failed_cycle     = data.ritual_failed_cycle
    inst._ritual_last_regen_cycle = data.ritual_last_regen_cycle
end

-- ==========================================
-- PREFAB: SOMBRAS CORPÓREAS DEL RITUAL (estilo nightmarecreature)
-- ==========================================
local function CLIENT_HostileToPlayerTest(inst, player)
    -- Siempre visibles y atacables por jugadores cuerdos (como las sombras de las Ruinas)
    return true
end

local function CancelShadowTasks(inst)
    if inst._ai_task ~= nil then
        inst._ai_task:Cancel()
        inst._ai_task = nil
    end
    if inst._attack_task ~= nil then
        inst._attack_task:Cancel()
        inst._attack_task = nil
    end
    if inst._hitstun_task ~= nil then
        inst._hitstun_task:Cancel()
        inst._hitstun_task = nil
    end
    inst._attacking = false
end

local function StopShadowMovement(inst)
    if inst.components.locomotor ~= nil then
        inst.components.locomotor:Stop()
    elseif inst.Physics ~= nil then
        inst.Physics:Stop()
    end
end

local function shadow_despawn(inst)
    if inst._despawning then
        return
    end
    inst._despawning = true
    CancelShadowTasks(inst)
    StopShadowMovement(inst)

    inst:AddTag("NOCLICK")
    inst:AddTag("notarget")
    inst.AnimState:PlayAnimation("disappear", false)
    inst:ListenForEvent("animover", inst.Remove)
    inst:DoTaskInTime(1.5, inst.Remove)
end

-- Las Acechadoras telegrafían brevemente antes de detonar contra el árbol (permite cortarlas)
local function shadow_explode_on_tree(inst, tree)
    if inst._despawning or inst._attacking then
        return
    end
    inst._attacking = true
    StopShadowMovement(inst)

    local tx, _, tz = tree.Transform:GetWorldPosition()
    inst:ForceFacePoint(tx, 0, tz)
    inst.AnimState:PlayAnimation("atk_pre", false)
    inst.SoundEmitter:PlaySound("dontstarve/sanity/" .. (inst._sound_prefix or "creature1") .. "/attack_grunt")

    inst._attack_task = inst:DoTaskInTime(0.45, function()
        if not inst:IsValid() or inst._despawning or inst.components.health:IsDead() then
            return
        end
        -- Si fue stuneada (ej. Exorcización) durante la carga, cancela la detonación
        if inst._wlom_stun_task ~= nil then
            inst._attacking = false
            inst._attack_task = nil
            return
        end

        inst._despawning = true
        CancelShadowTasks(inst)
        StopShadowMovement(inst)

        inst:AddTag("NOCLICK")
        inst:AddTag("notarget")
        inst.AnimState:PlayAnimation("atk", false)
        if tree:IsValid() then
            M.DamageRitualTree(tree, inst._tree_damage or Config.RITUAL_SHADOW_DAMAGE or 15)
        end
        inst:ListenForEvent("animover", inst.Remove)
        inst:DoTaskInTime(1.5, inst.Remove)
    end)
end

-- Ataque telegrafiado (kiteable) de Cazadora y Heraldo hacia jugadores
local function shadow_melee_attack(inst, target)
    if inst._attacking or inst._despawning then
        return
    end
    inst._attacking = true
    StopShadowMovement(inst)

    local tx, _, tz = target.Transform:GetWorldPosition()
    inst:ForceFacePoint(tx, 0, tz)
    inst.AnimState:PlayAnimation("atk_pre", false)
    local snd = inst._sound_prefix or "creature2"
    inst.SoundEmitter:PlaySound("dontstarve/sanity/" .. snd .. "/attack_grunt")

    local windup = inst._variant == "herald" and 0.60 or 0.45
    local reach = inst._variant == "herald" and 3.8 or 3.2
    local recover = inst._variant == "herald" and 0.85 or 0.65

    inst._attack_task = inst:DoTaskInTime(windup, function()
        if not inst:IsValid() or inst._despawning or inst.components.health:IsDead() then
            return
        end
        if inst._wlom_stun_task ~= nil then
            inst._attacking = false
            inst._attack_task = nil
            return
        end

        inst.AnimState:PlayAnimation("atk", false)
        inst.SoundEmitter:PlaySound("dontstarve/sanity/" .. snd .. "/attack")

        inst._attack_task = inst:DoTaskInTime(0.15, function()
            if not inst:IsValid() or inst._despawning or inst.components.health:IsDead() then
                return
            end

            if target:IsValid()
                and not target:HasTag("playerghost")
                and target.components.health ~= nil
                and not target.components.health:IsDead()
                and target.components.combat ~= nil
                and inst:GetDistanceSqToInst(target) <= (reach * reach)
            then
                local dmg = inst._player_damage or Config.RITUAL_HUNTER_PLAYER_DMG or 25
                target.components.combat:GetAttacked(inst, dmg)
            end

            inst._attack_task = inst:DoTaskInTime(recover, function()
                if inst:IsValid() then
                    inst._attacking = false
                    inst._attack_task = nil
                end
            end)
        end)
    end)
end

local function FindHunterTarget(inst, tree)
    local current = inst._player_target
    if current ~= nil
        and current:IsValid()
        and not current:HasTag("playerghost")
        and current.components.health ~= nil
        and not current.components.health:IsDead()
        and tree:GetDistanceSqToInst(current) <= (36 * 36)
    then
        return current
    end

    local tx, _, tz = tree.Transform:GetWorldPosition()
    local players = FindPlayersInRange(tx, 0, tz, 34, true)
    local closest, closest_sq = nil, math.huge
    for _, p in ipairs(players) do
        if p:IsValid() and not p:HasTag("playerghost") and p.components.health ~= nil and not p.components.health:IsDead() then
            local dsq = inst:GetDistanceSqToInst(p)
            if dsq < closest_sq then
                closest = p
                closest_sq = dsq
            end
        end
    end

    inst._player_target = closest
    return closest
end

local function SyncShadowCombatTarget(inst, target)
    if inst.replica ~= nil and inst.replica.combat ~= nil then
        local valid = (target ~= nil and target:IsValid()) and target or inst._target_tree
        if valid ~= nil and valid:IsValid() then
            inst.replica.combat:SetTarget(valid)
        end
    end
end

local function shadow_ai_tick(inst)
    if inst._despawning or inst._attacking or inst._hitstunned or inst.components.health:IsDead() then
        return
    end

    -- Respeta el stun de Exorcización (wlom_powers)
    if inst._wlom_stun_task ~= nil then
        StopShadowMovement(inst)
        SyncShadowCombatTarget(inst, inst._target_tree)
        if not inst.AnimState:IsCurrentAnimation("idle_loop") then
            inst.AnimState:PlayAnimation("idle_loop", true)
        end
        return
    end

    local tree = inst._target_tree
    if tree == nil or not tree:IsValid() or tree:HasTag("burnt") or not tree._ritual_active then
        shadow_despawn(inst)
        return
    end

    -- Cazadora y Heraldo: persiguen al jugador; si no hay nadie, atacan al árbol
    if inst._variant == "hunter" or inst._variant == "herald" then
        local player = FindHunterTarget(inst, tree)
        if player ~= nil then
            SyncShadowCombatTarget(inst, player)
            local atk_dist = inst._variant == "herald" and 3.0 or 2.5
            local dist_sq = inst:GetDistanceSqToInst(player)
            if dist_sq <= (atk_dist * atk_dist) then
                shadow_melee_attack(inst, player)
                return
            end

            local px, _, pz = player.Transform:GetWorldPosition()
            inst:ForceFacePoint(px, 0, pz)
            inst.components.locomotor:WalkForward()
            if not inst.AnimState:IsCurrentAnimation("walk_loop") then
                inst.AnimState:PlayAnimation("walk_loop", true)
            end
            return
        end
    end

    -- Acechadora (o Cazadora/Heraldo sin jugadores defendiendo): directo al árbol
    SyncShadowCombatTarget(inst, tree)
    local tx, _, tz = tree.Transform:GetWorldPosition()
    local tree_reach = inst._variant == "herald" and 2.9 or 2.3
    if inst:GetDistanceSqToInst(tree) <= (tree_reach * tree_reach) then
        shadow_explode_on_tree(inst, tree)
        return
    end

    inst:ForceFacePoint(tx, 0, tz)
    inst.components.locomotor:WalkForward()
    if not inst.AnimState:IsCurrentAnimation("walk_loop") then
        inst.AnimState:PlayAnimation("walk_loop", true)
    end
end

local function shadow_on_attacked(inst, data)
    local snd = inst._sound_prefix or "creature1"
    inst.SoundEmitter:PlaySound("dontstarve/sanity/" .. snd .. "/attack_grunt")

    inst.AnimState:SetAddColour(0.6, 0.2, 0.8, 0)
    inst:DoTaskInTime(0.12, function()
        if inst:IsValid() and inst._wlom_stun_task == nil then
            inst.AnimState:SetAddColour(0, 0, 0, 0)
        end
    end)

    if (inst._variant == "hunter" or inst._variant == "herald")
        and data ~= nil and data.attacker ~= nil and data.attacker:HasTag("player")
    then
        inst._player_target = data.attacker
    end

    -- Breve frenazo al recibir un golpe (si no está en medio de un ataque; el Heraldo es más resistente)
    if not inst._attacking and not inst._despawning and inst._variant ~= "herald" then
        inst._hitstunned = true
        StopShadowMovement(inst)
        if inst._hitstun_task ~= nil then
            inst._hitstun_task:Cancel()
        end
        inst._hitstun_task = inst:DoTaskInTime(0.16, function()
            if inst:IsValid() then
                inst._hitstunned = false
                inst._hitstun_task = nil
            end
        end)
    end
end

local function shadow_on_death(inst, data)
    CancelShadowTasks(inst)
    StopShadowMovement(inst)

    inst:AddTag("NOCLICK")
    inst:AddTag("notarget")

    if inst._target_tree ~= nil and inst._target_tree._ritual_shadows ~= nil then
        inst._target_tree._ritual_shadows[inst] = nil
    end

    -- Recompensa de cordura al atacante (como las criaturas de pesadilla vanilla)
    local killer = data ~= nil and data.afflicter or nil
    if killer ~= nil and killer:IsValid() and killer.components.sanity ~= nil and inst._sanity_reward ~= nil then
        killer.components.sanity:DoDelta(inst._sanity_reward)
    end

    -- Botín ocasional de Darkness / Nightmare Fuel y empujón de progreso si cae el Heraldo
    local pos = inst:GetPosition()
    if inst._variant == "herald" then
        for _ = 1, 2 do
            local drop = SpawnPrefab("wlom_darkness")
            if drop ~= nil then
                drop.Transform:SetPosition(pos.x + (math.random() - 0.5) * 1.5, 0, pos.z + (math.random() - 0.5) * 1.5)
            end
        end
        local tree = inst._target_tree
        if tree ~= nil and tree:IsValid() and tree._ritual_active then
            tree._ritual_progress = (tree._ritual_progress or 0) + 15
            PlayProgressPulse(tree, "The deep shadow broke apart! The tree is surging!")
        end
    elseif inst._variant == "hunter" and math.random() < 0.35 then
        local drop = SpawnPrefab("nightmarefuel")
        if drop ~= nil then
            drop.Transform:SetPosition(pos.x, 0, pos.z)
        end
    elseif math.random() < 0.12 then
        local drop = SpawnPrefab("nightmarefuel")
        if drop ~= nil then
            drop.Transform:SetPosition(pos.x, 0, pos.z)
        end
    end

    local snd = inst._sound_prefix or "creature1"
    inst.SoundEmitter:PlaySound("dontstarve/sanity/" .. snd .. "/die")
    Garden.SpawnDarkPuff(pos)
    inst.AnimState:PlayAnimation("disappear", false)
    inst:ListenForEvent("animover", inst.Remove)
    inst:DoTaskInTime(1.5, inst.Remove)
end

local function shadow_set_variant(inst, variant)
    if variant == "hunter" then
        inst._variant       = "hunter"
        inst._sound_prefix  = "creature2"
        inst._move_speed    = Config.RITUAL_HUNTER_SPEED or 4.2
        inst._player_damage = Config.RITUAL_HUNTER_PLAYER_DMG or 25
        inst._tree_damage   = Config.RITUAL_HUNTER_TREE_DMG or 30
        inst._sanity_reward = 10

        inst.AnimState:SetBank("shadowcreature2")
        inst.AnimState:SetBuild("shadow_insanity2_basic")
        inst.AnimState:PlayAnimation("appear", false)
        inst.AnimState:PushAnimation("idle_loop", true)
        inst.AnimState:SetMultColour(0.45, 0.15, 0.75, 0.90)
        inst.Transform:SetScale(1.15, 1.15, 1.15)

        inst.components.locomotor.walkspeed = inst._move_speed
        inst.components.locomotor.runspeed  = inst._move_speed
        inst.components.health:SetMaxHealth(Config.RITUAL_HUNTER_HP or 200)
        inst.components.combat:SetDefaultDamage(inst._player_damage)

    elseif variant == "herald" then
        inst._variant       = "herald"
        inst._sound_prefix  = "creature3"
        inst._move_speed    = Config.RITUAL_HERALD_SPEED or 2.8
        inst._player_damage = Config.RITUAL_HERALD_PLAYER_DMG or 40
        inst._tree_damage   = Config.RITUAL_HERALD_TREE_DMG or 45
        inst._sanity_reward = 25

        inst.AnimState:SetBank("shadowcreature3")
        inst.AnimState:SetBuild("shadow_insanity3_basic")
        inst.AnimState:HideSymbol("red")
        inst.AnimState:PlayAnimation("appear", false)
        inst.AnimState:PushAnimation("idle_loop", true)
        inst.AnimState:SetMultColour(0.32, 0.08, 0.58, 0.95)
        inst.Transform:SetScale(1.25, 1.25, 1.25)

        inst.components.locomotor.walkspeed = inst._move_speed
        inst.components.locomotor.runspeed  = inst._move_speed
        inst.components.health:SetMaxHealth(Config.RITUAL_HERALD_HP or 420)
        inst.components.combat:SetDefaultDamage(inst._player_damage)

        if inst.components.sanityaura == nil then
            inst:AddComponent("sanityaura")
        end
        inst.components.sanityaura.aura = -TUNING.SANITYAURA_MED
    end
end

local function shadow_fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.Transform:SetFourFaced()

    -- Físicas idénticas a nightmarecreature.lua (no se apilan en un mismo punto y atraviesan obstáculos)
    MakeCharacterPhysics(inst, 10, 1.0)
    RemovePhysicsColliders(inst)
    inst.Physics:SetCollisionGroup(COLLISION.SANITY)
    inst.Physics:CollidesWith(COLLISION.SANITY)

    inst.AnimState:SetBank("shadowcreature1")
    inst.AnimState:SetBuild("shadow_insanity1_basic")
    inst.AnimState:PlayAnimation("appear", false)
    inst.AnimState:PushAnimation("idle_loop", true)
    inst.AnimState:SetMultColour(0.75, 0.45, 0.95, 0.80)
    inst.AnimState:UsePointFiltering(true)

    -- Tags oficiales de nightmarecreature.lua (atacables por cuerdos + sinergias de sombras/exorcismo)
    inst:AddTag("nightmarecreature")
    inst:AddTag("gestaltnoloot")
    inst:AddTag("monster")
    inst:AddTag("hostile")
    inst:AddTag("shadow")
    inst:AddTag("notraptrigger")
    inst:AddTag("shadow_aligned")
    inst:AddTag("wlom_ritual_shadow")

    inst.HostileToPlayerTest = CLIENT_HostileToPlayerTest

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists       = false
    inst._variant       = "stalker"
    inst._sound_prefix  = "creature1"
    inst._move_speed    = Config.RITUAL_SHADOW_SPEED or 3.1
    inst._player_damage = Config.RITUAL_SHADOW_DAMAGE or 15
    inst._tree_damage   = Config.RITUAL_SHADOW_DAMAGE or 15
    inst._sanity_reward = 5

    inst:AddComponent("inspectable")

    inst:AddComponent("locomotor")
    inst.components.locomotor:SetTriggersCreep(false)
    inst.components.locomotor.pathcaps = { ignorecreep = true }
    inst.components.locomotor.walkspeed = inst._move_speed
    inst.components.locomotor.runspeed  = inst._move_speed

    inst:AddComponent("health")
    inst.components.health:SetMaxHealth(Config.RITUAL_SHADOW_HP or 75)

    inst:AddComponent("combat")
    inst.components.combat:SetDefaultDamage(inst._player_damage)

    -- Evita que DropTarget() (ej. stun de Exorcización) deje replica.combat._target en nil,
    -- lo que haría que combat_replica:CanBeAttacked bloquee a jugadores cuerdos
    local old_DropTarget = inst.components.combat.DropTarget
    inst.components.combat.DropTarget = function(self, hasnexttarget)
        old_DropTarget(self, hasnexttarget)
        SyncShadowCombatTarget(inst, inst._target_tree)
    end

    inst:ListenForEvent("attacked", shadow_on_attacked)
    inst:ListenForEvent("death", shadow_on_death)

    inst.SetShadowVariant    = shadow_set_variant
    inst.DespawnRitualShadow = shadow_despawn
    inst.SetRitualTarget = function(self, tree)
        self._target_tree = tree
        SyncShadowCombatTarget(self, tree)
        if self._ai_task ~= nil then
            self._ai_task:Cancel()
        end
        self._ai_task = self:DoPeriodicTask(0.2, shadow_ai_tick, 0.6)
    end

    inst.OnRemoveEntity = function(self)
        CancelShadowTasks(self)
        if self._target_tree ~= nil and self._target_tree._ritual_shadows ~= nil then
            self._target_tree._ritual_shadows[self] = nil
        end
    end

    return inst
end

function M.MakePrefab()
    return Prefab("wlom_ritual_shadow", shadow_fn, SHADOW_ASSETS)
end

return M