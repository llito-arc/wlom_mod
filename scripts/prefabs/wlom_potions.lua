-- ===========================================================================
--                     WLOM POTIONS & BUFFS
-- ===========================================================================
-- Prefabs generados:
--   Ítems:
--     * wlom_potion_nightvision  (Visión nocturna prestada)
--     * wlom_potion_heal         (Curación instantánea: +50 HP, +5 Hambre)
--     * wlom_potion_regen        (Regeneración: +10 HP/+10 Hambre + 200 HP en 3 min)
--     * wlom_potion_speed        (+50% velocidad fuera de combate; se corta al pegar o recibir golpe)
--   Buffs internos:
--     * wlom_buff_nightvision
--     * wlom_buff_regen
--     * wlom_buff_speed
-- ===========================================================================

local POTION_TUNING = {
    NIGHTVISION_DURATION = 240, -- 4 minutos (medio día)

    REGEN_TOTAL_HP       = 200, -- 200 HP totales
    REGEN_DURATION       = 180, -- 3 minutos (180 s)
    REGEN_TICK_INTERVAL  = 1.8, -- +2 HP cada 1.8 s (100 ticks = 200 HP)
    REGEN_BREAK_COMBAT   = false, -- Ponlo en true si también quieres que se corte en combate

    SPEED_MULT           = 1.50, -- +50% de velocidad
    SPEED_DURATION       = 180,  -- 3 minutos (se corta al instante si pegas o te pegan)
}

--------------------------------------------------------------------------
-- HELPER COMÚN PARA BUFFS CON TEMPORIZADOR
--------------------------------------------------------------------------
local function MakeTimedBuff(name, duration, on_attached, on_detached, client_fn)
    local function OnTimerDone(inst, data)
        if data.name == "buffover" then
            inst.components.debuff:Stop()
        end
    end

    local function OnAttached(inst, target)
        inst.entity:SetParent(target.entity)
        inst.Transform:SetPosition(0, 0, 0)

        inst._on_target_death = function()
            inst.components.debuff:Stop()
        end
        inst:ListenForEvent("death", inst._on_target_death, target)

        if on_attached ~= nil then
            on_attached(inst, target)
        end
    end

    local function OnExtended(inst, target)
        inst.components.timer:StopTimer("buffover")
        inst.components.timer:StartTimer("buffover", duration)
    end

    local function OnDetached(inst, target)
        if target ~= nil and inst._on_target_death ~= nil then
            inst:RemoveEventCallback("death", inst._on_target_death, target)
            inst._on_target_death = nil
        end

        if on_detached ~= nil then
            on_detached(inst, target)
        end

        inst:Remove()
    end

    local function fn()
        local inst = CreateEntity()

        if client_fn ~= nil then
            -- Buff sincronizado en red (necesario para efectos visuales en cliente como Visión Nocturna)
            inst.entity:AddTransform()
            inst.entity:AddNetwork()
            inst:AddTag("CLASSIFIED")

            if not TheNet:IsDedicated() then
                client_fn(inst)
            end

            inst.entity:SetPristine()
            if not TheWorld.ismastersim then
                return inst
            end
        else
            if not TheWorld.ismastersim then
                inst:DoTaskInTime(0, inst.Remove)
                return inst
            end
            inst.entity:AddTransform()
            inst.entity:Hide()
            inst.persists = false
        end

        inst:AddTag("CLASSIFIED")

        inst:AddComponent("debuff")
        inst.components.debuff:SetAttachedFn(OnAttached)
        inst.components.debuff:SetDetachedFn(OnDetached)
        inst.components.debuff:SetExtendedFn(OnExtended)
        inst.components.debuff.keepondespawn = true

        inst:AddComponent("timer")
        inst.components.timer:StartTimer("buffover", duration)
        inst:ListenForEvent("timerdone", OnTimerDone)

        return inst
    end

    return Prefab(name, fn)
end

--------------------------------------------------------------------------
-- 1. BUFF: VISIÓN NOCTURNA PRESTADA (funciona en cualquier jugador)
--------------------------------------------------------------------------
local WLOM_VISION_CC = nil

local function GetVisionCCTable()
    if WLOM_VISION_CC == nil then
        local cc_path = resolvefilepath("images/colour_cubes/wlom_vision_cc.tex")
        WLOM_VISION_CC = {
            day = cc_path,
            dusk = cc_path,
            night = cc_path,
            full_moon = cc_path,
        }
    end
    return WLOM_VISION_CC
end

local function NightVisionClientFn(inst)
    inst._nv_player = nil

    inst._nv_check_task = inst:DoPeriodicTask(0.1, function(ent)
        local parent = ent.entity:GetParent()
        if parent == nil then
            return
        end

        if ent._nv_check_task ~= nil then
            ent._nv_check_task:Cancel()
            ent._nv_check_task = nil
        end

        if parent == ThePlayer and parent.components.playervision ~= nil then
            ent._nv_player = parent
            local cc = GetVisionCCTable()
            if parent.components.playervision.PushForcedNightVision ~= nil then
                parent.components.playervision:PushForcedNightVision(ent, 1, cc, true)
            else
                parent.components.playervision:ForceNightVision(true)
                parent.components.playervision:SetCustomCCTable(cc)
            end
        end
    end)

    inst:ListenForEvent("onremove", function(ent)
        if ent._nv_check_task ~= nil then
            ent._nv_check_task:Cancel()
            ent._nv_check_task = nil
        end

        local p = ent._nv_player
        if p ~= nil and p:IsValid() and p.components.playervision ~= nil then
            if p.components.playervision.PopForcedNightVision ~= nil then
                p.components.playervision:PopForcedNightVision(ent)
            else
                p.components.playervision:ForceNightVision(false)
                p.components.playervision:SetCustomCCTable(nil)
            end
        end
        ent._nv_player = nil
    end)
end

local buff_nightvision = MakeTimedBuff(
    "wlom_buff_nightvision",
    POTION_TUNING.NIGHTVISION_DURATION,
    function(inst, target)
        if target ~= nil and target.components.grue ~= nil and target.components.grue.AddImmunity ~= nil then
            target.components.grue:AddImmunity("wlom_potion_nightvision")
        end
    end,
    function(inst, target)
        if target ~= nil and target:IsValid()
            and target.components.grue ~= nil
            and target.components.grue.RemoveImmunity ~= nil
        then
            target.components.grue:RemoveImmunity("wlom_potion_nightvision")
        end
    end,
    NightVisionClientFn
)

--------------------------------------------------------------------------
-- 2. BUFF: REGENERACIÓN (+200 HP durante 3 minutos)
--------------------------------------------------------------------------
local REGEN_PER_TICK = POTION_TUNING.REGEN_TOTAL_HP
    / (POTION_TUNING.REGEN_DURATION / POTION_TUNING.REGEN_TICK_INTERVAL)

local buff_regen = MakeTimedBuff(
    "wlom_buff_regen",
    POTION_TUNING.REGEN_DURATION,
    function(inst, target)
        inst._regen_task = inst:DoPeriodicTask(POTION_TUNING.REGEN_TICK_INTERVAL, function()
            if target ~= nil and target:IsValid()
                and target.components.health ~= nil
                and not target.components.health:IsDead()
            then
                target.components.health:DoDelta(REGEN_PER_TICK, true, "wlom_potion_regen")
            end
        end)

        if POTION_TUNING.REGEN_BREAK_COMBAT then
            inst._on_combat = function()
                inst.components.debuff:Stop()
            end
            inst:ListenForEvent("attacked", inst._on_combat, target)
            inst:ListenForEvent("onattackother", inst._on_combat, target)
        end
    end,
    function(inst, target)
        if inst._regen_task ~= nil then
            inst._regen_task:Cancel()
            inst._regen_task = nil
        end
        if target ~= nil and inst._on_combat ~= nil then
            inst:RemoveEventCallback("attacked", inst._on_combat, target)
            inst:RemoveEventCallback("onattackother", inst._on_combat, target)
            inst._on_combat = nil
        end
    end
)

--------------------------------------------------------------------------
-- 3. BUFF: VELOCIDAD FUERA DE COMBATE (+50%, se borra al pegar o recibir golpe)
--------------------------------------------------------------------------
local buff_speed = MakeTimedBuff(
    "wlom_buff_speed",
    POTION_TUNING.SPEED_DURATION,
    function(inst, target)
        if target.components.locomotor ~= nil then
            target.components.locomotor:SetExternalSpeedMultiplier(target, "wlom_potion_speed", POTION_TUNING.SPEED_MULT)
        end

        inst._on_combat = function()
            inst.components.debuff:Stop()
        end

        inst:ListenForEvent("attacked", inst._on_combat, target)
        inst:ListenForEvent("onattackother", inst._on_combat, target)
        inst:ListenForEvent("onhitother", inst._on_combat, target)
    end,
    function(inst, target)
        if target ~= nil and target:IsValid() then
            if target.components.locomotor ~= nil then
                target.components.locomotor:RemoveExternalSpeedMultiplier(target, "wlom_potion_speed")
            end
            if inst._on_combat ~= nil then
                inst:RemoveEventCallback("attacked", inst._on_combat, target)
                inst:RemoveEventCallback("onattackother", inst._on_combat, target)
                inst:RemoveEventCallback("onhitother", inst._on_combat, target)
            end
        end
        inst._on_combat = nil
    end
)

--------------------------------------------------------------------------
-- FÁBRICA DE POCIONES CONSUMIBLES
--------------------------------------------------------------------------
local IMAGE_DIR = "images/inventoryimages/" -- Cambia a "images/" si los guardaste directamente en images/

local POTION_DEFS = {
    {
        name = "wlom_potion_nightvision",
        anim = "vision",
        icon = "wlom_vision",
        health = 0,
        hunger = 0,
        sanity = 0,
        buff = "wlom_buff_nightvision",
        fx = "statue_transition_2",
    },
    {
        name = "wlom_potion_heal",
        anim = "health1",
        icon = "wlom_health1",
        health = 50,
        hunger = 5,
        sanity = 0,
        fx = "wortox_soul_heal_fx",
    },
    {
        name = "wlom_potion_regen",
        anim = "health2",
        icon = "wlom_health2",
        health = 10,
        hunger = 10,
        sanity = 0,
        buff = "wlom_buff_regen",
        fx = "wortox_soul_heal_fx",
    },
    {
        name = "wlom_potion_speed",
        anim = "speed",
        icon = "wlom_speed",
        health = 0,
        hunger = 0,
        sanity = 0,
        buff = "wlom_buff_speed",
        fx = "sand_puff",
    },
}

local function MakePotion(def)
    local assets = {
        Asset("ANIM", "anim/wlom_potions.zip"),
        Asset("IMAGE", IMAGE_DIR .. def.icon .. ".tex"),
        Asset("ATLAS", IMAGE_DIR .. def.icon .. ".xml"),
    }

    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()

        MakeInventoryPhysics(inst)

        inst.AnimState:SetBank("wlom_potions")
        inst.AnimState:SetBuild("wlom_potions")
        inst.AnimState:PlayAnimation(def.anim)

        inst:AddTag("wlom_potion")
        inst:AddTag("preparedfood") -- Permite que también Warly pueda beberla

        MakeInventoryFloatable(inst, "small", 0.05, 0.7)

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        inst:AddComponent("inspectable")

        inst:AddComponent("inventoryitem")
        inst.components.inventoryitem.imagename = def.icon
        inst.components.inventoryitem.atlasname = IMAGE_DIR .. def.icon .. ".xml"

        inst:AddComponent("stackable")
        inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

        inst:AddComponent("edible")
        inst.components.edible.foodtype = FOODTYPE.GOODIES
        inst.components.edible.healthvalue = def.health or 0
        inst.components.edible.hungervalue = def.hunger or 0
        inst.components.edible.sanityvalue = def.sanity or 0

        inst.components.edible:SetOnEatenFn(function(potion, eater)
            if eater == nil or not eater:IsValid() then
                return
            end

            if def.buff ~= nil and eater.components.debuffable ~= nil then
                eater.components.debuffable:AddDebuff(def.buff, def.buff)
            end

            if def.on_drink ~= nil then
                def.on_drink(potion, eater)
            end

            if def.fx ~= nil then
                local fx = SpawnPrefab(def.fx)
                if fx ~= nil then
                    local x, y, z = eater.Transform:GetWorldPosition()
                    fx.Transform:SetPosition(x, y, z)
                end
            end
        end)

        MakeHauntableLaunch(inst)

        return inst
    end

    return Prefab(def.name, fn, assets)
end

local prefabs = {
    buff_nightvision,
    buff_regen,
    buff_speed,
}

for _, def in ipairs(POTION_DEFS) do
    table.insert(prefabs, MakePotion(def))
end

return unpack(prefabs)