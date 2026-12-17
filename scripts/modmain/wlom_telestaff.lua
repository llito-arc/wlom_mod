-- ===========================================================================
--             WLOM TELESTAFF SYNERGY (RECHARGE, TK API & GARDEN HOOK)
-- ===========================================================================
local ActionHandler = GLOBAL.ActionHandler

-- 1. CONFIGURACIÓN
local TELESTAFF_FUELS = {
    wlom_darkness = 0.15, -- +15% de carga por Darkness
    nightmarefuel = 0.25, -- +25% de carga por Nightmare Fuel
}

-- Umbral mínimo (1%) para que la telekinesis deje de potenciar sin destruir el bastón
local TK_MIN_USE_PCT = 0.01

-- API pública para conectar con wlom_telekinesis.lua y el futuro Jardín
local WLOM_TELESTAFF = {
    -- Coste de cordura al teletransportar siendo Glom (en vez de 50 vanilla)
    TELEPORT_SANITY_COST = 25,

    SHIELD_COST_MULT   = 0.50, -- Reduce un 50% el coste inicial de cordura (10 en vez de 20)
    SHIELD_STAFF_DRAIN = 0.05,
    
    -- Mejoras aplicadas a la Telekinesis mientras el bastón tiene carga
    TK_BUFFS = {
        max_range         = 1.60, -- +60% distancia máxima antes de que se suelte el objetivo
        drag_range        = 1.60, -- +60% radio al que puedes alejar el objetivo con el cursor
        lerp_speed        = 1.30, -- +30% velocidad a la que el objetivo sigue al cursor
        sanity_drain      = 0.50, -- Reduce a la mitad la cordura gastada por segundo al channeling
        move_penalty_mult = 0.35, -- Reduce un 65% la lentitud al caminar channeling (corres casi normal)
    },

    -- Porcentaje de durabilidad del bastón gastado por segundo según el tipo de objetivo
    TK_DRAIN = {
        item      = 0.008, -- ~0.8%/s en objetos ligeros
        heavy     = 0.015, -- ~1.5%/s en objetos pesados
        structure = 0.015, -- ~2.5%/s en estructuras
        mob       = 0.015, -- ~3.0%/s en criaturas
        boss      = 0.020, -- ~4.0%/s en jefes
    },
}
GLOBAL.WLOM_TELESTAFF = WLOM_TELESTAFF

function WLOM_TELESTAFF.GetEquippedStaff(inst)
    if inst == nil or not inst:IsValid() or inst.components.inventory == nil then
        return nil
    end

    local hand = inst.components.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
    if hand ~= nil and hand.prefab == "telestaff" then
        return hand
    end
    return nil
end

function WLOM_TELESTAFF.HasEmpoweredStaff(inst)
    local staff = WLOM_TELESTAFF.GetEquippedStaff(inst)
    if staff ~= nil
        and staff.components.finiteuses ~= nil
        and staff.components.finiteuses:GetPercent() > TK_MIN_USE_PCT
    then
        return staff
    end
    return nil
end

-- Drena un porcentaje (0.0 a 1.0) de forma segura sin romper el bastón al llegar abajo
function WLOM_TELESTAFF.DrainForTelekinesis(staff, pct_amount)
    if staff == nil or not staff:IsValid() or staff.components.finiteuses == nil then
        return false
    end

    local fu = staff.components.finiteuses
    local min_uses = fu.total * TK_MIN_USE_PCT
    local current = fu:GetUses()

    if current <= min_uses then
        return false
    end

    local new_uses = math.max(min_uses, current - (fu.total * pct_amount))
    fu:SetUses(new_uses)
    return new_uses > min_uses
end

-- Gancho futuro para el Jardín de Glom:
-- Cuando el jardín exista, devuelve (x, y, z). Mientras devuelva nil, usa el teletransporte normal.
function WLOM_TELESTAFF.GetGardenDestination(caster, target)
    return nil
end

-- ===========================================================================
-- 2. ACCIÓN DE RECARGA EXCLUSIVA PARA GLOM
-- ===========================================================================
local WLOM_RECHARGE_TELESTAFF = AddAction("WLOM_RECHARGE_TELESTAFF", "Recharge", function(act)
    local target = act.target
    local fuel = act.invobject
    local doer = act.doer

    if doer == nil or not doer:HasTag("wlom") then
        return false
    end

    if target == nil or fuel == nil or target.prefab ~= "telestaff" then
        return false
    end

    local amount = TELESTAFF_FUELS[fuel.prefab]
    local fu = target.components.finiteuses
    if amount == nil or fu == nil then
        return false
    end

    if fu:GetPercent() >= 1 then
        return false
    end

    local new_uses = math.min(fu.total, fu:GetUses() + (fu.total * amount))
    fu:SetUses(new_uses)

    if doer.SoundEmitter ~= nil then
        doer.SoundEmitter:PlaySound("dontstarve/common/nightmareAddFuel")
    end

    if fuel.components.stackable ~= nil then
        fuel.components.stackable:Get():Remove()
    else
        fuel:Remove()
    end

    return true
end)
WLOM_RECHARGE_TELESTAFF.priority = 10

AddStategraphActionHandler("wilson", ActionHandler(GLOBAL.ACTIONS.WLOM_RECHARGE_TELESTAFF, "doshortaction"))
AddStategraphActionHandler("wilson_client", ActionHandler(GLOBAL.ACTIONS.WLOM_RECHARGE_TELESTAFF, "doshortaction"))

-- Handler cliente/servidor (misma predicción permisiva en cliente para evitar desincronización)
AddComponentAction("USEITEM", "inventoryitem", function(inst, doer, target, actions, right)
    if not right or target == nil or doer == nil then
        return
    end

    if TELESTAFF_FUELS[inst.prefab] == nil or target.prefab ~= "telestaff" then
        return
    end

    if not doer:HasTag("wlom") then
        return
    end

    local valid_target = true
    if GLOBAL.TheWorld.ismastersim then
        local fu = target.components.finiteuses
        valid_target = fu ~= nil and fu:GetPercent() < 1
    end

    if valid_target then
        table.insert(actions, GLOBAL.ACTIONS.WLOM_RECHARGE_TELESTAFF)
    end
end)

-- ===========================================================================
-- 3. HOOK DEL TELESTAFF (COSTE DE CORDURA Y DESTINO AL JARDÍN)
-- ===========================================================================
local function TeleportToGarden(staff, target, caster, gx, gy, gz)
    if target.Physics ~= nil then
        target.Physics:Teleport(gx, gy, gz)
    else
        target.Transform:SetPosition(gx, gy, gz)
    end

    local fx = GLOBAL.SpawnPrefab("sand_puff_large_front")
    if fx ~= nil then
        fx.Transform:SetPosition(gx, gy, gz)
    end

    if caster.SoundEmitter ~= nil then
        caster.SoundEmitter:PlaySound("dontstarve/common/staffteleport")
    end

    if caster.components.sanity ~= nil then
        caster.components.sanity:DoDelta(-WLOM_TELESTAFF.TELEPORT_SANITY_COST)
    end

    if staff.components.finiteuses ~= nil then
        staff.components.finiteuses:Use(1)
    end
end

AddPrefabPostInit("telestaff", function(inst)
    if not GLOBAL.TheWorld.ismastersim then
        return
    end

    if inst.components.spellcaster == nil then
        return
    end

    local old_spell = inst.components.spellcaster.spell
    if old_spell == nil then
        return
    end

    inst.components.spellcaster:SetSpellFn(function(staff, target, pos, doer)
        local caster = doer or (staff.components.inventoryitem ~= nil and staff.components.inventoryitem:GetGrandOwner()) or nil
        local dest_target = target or caster
        local is_glom = caster ~= nil and caster:HasTag("wlom")

        if is_glom and dest_target ~= nil and dest_target:HasTag("player") then
            local gx, gy, gz = WLOM_TELESTAFF.GetGardenDestination(caster, dest_target)
            if gx ~= nil and gy ~= nil and gz ~= nil then
                TeleportToGarden(staff, dest_target, caster, gx, gy, gz)
                return
            end
        end

        -- Ejecuta el teletransporte vanilla y ajusta el gasto real de cordura a TELEPORT_SANITY_COST (25)
        local sanity = is_glom and caster.components.sanity or nil
        local sanity_before = sanity ~= nil and sanity.current or nil

        local res = old_spell(staff, target, pos, doer)

        if sanity ~= nil and sanity_before ~= nil then
            local spent = sanity_before - sanity.current
            local target_cost = WLOM_TELESTAFF.TELEPORT_SANITY_COST
            if spent > target_cost then
                sanity:DoDelta(spent - target_cost)
            end
        end

        return res
    end)
end)