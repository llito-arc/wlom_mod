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

    -- Velocidad extra al llevar el bastón en mano siendo Glom (+15%, como un palo de andar menor)
    WALK_SPEED_MULT = 1.15,

    -- Compatibilidad directa + mejoras completas para la Barrera Mágica
    SHIELD_COST_MULT   = 0.50,
    SHIELD_STAFF_DRAIN = 0.05,
    SHIELD_BUFFS = {
        cost_mult     = 0.50, -- Mitad de coste inicial
        upkeep_mult   = 0.50, -- Mitad de mantenimiento de cordura
        range_mult    = 1.50, -- +50% alcance de lanzamiento y distancia máxima (leash)
        hp_mult       = 1.25, -- +25% vida de barrera (500 HP)
        duration_mult = 1.25, -- +25% duración (37.5s)
        staff_drain   = 0.05,
    },

    -- Mejoras aplicadas a Telekinesis, Exorcización y Ralentización
    TK_BUFFS = {
        max_range         = 1.60, -- +60% distancia máxima
        drag_range        = 1.60, -- +60% radio de arrastre
        lerp_speed        = 1.30, -- +30% velocidad de seguimiento
        sanity_drain      = 0.50, -- Mitad de drenaje de cordura
        move_penalty_mult = 0.35, -- 65% menos penalización de velocidad al canalizar
        exorcism_dps_mult = 1.35, -- +35% daño al exorcizar sombras/fantasmas
        slow_speed_mult   = 0.40, -- Ralentiza al 40% (en vez de 55%)
        slow_vuln_mult    = 1.15, -- +20% daño recibido (en vez de +10%)
    },

    -- Porcentaje de durabilidad del bastón gastado por segundo al canalizar
    TK_DRAIN = {
        item      = 0.008,
        heavy     = 0.015,
        structure = 0.015,
        mob       = 0.015,
        exorcism  = 0.020,
        slow      = 0.020,
    },

    -- Mejoras aplicadas a Ataque Mental
    MENTAL_BUFFS = {
        cost_mult          = 0.50, -- Mitad de coste (principal y propagados)
        range_mult         = 1.50, -- +50% alcance
        spread_radius_mult = 1.40, -- +40% radio de propagación
        duration_mult      = 1.35, -- +35% duración del pánico
        staff_drain        = 0.04, -- 4% de carga al lanzar
    },

    -- Mejoras aplicadas a Deriva
    DRIFT_BUFFS = {
        upkeep_mult     = 0.50,  -- Mitad de mantenimiento de cordura
        radius_mult     = 1.50,  -- +50% radio de atracción
        pull_speed_mult = 1.40,  -- +40% velocidad al atraer objetos
        staff_drain     = 0.004, -- ~0.4%/s solo mientras está atrayendo objetos activamente
    },

    SLOW_BUFFS = {
        cost_mult     = 0.50, -- Mitad de coste inicial
        upkeep_mult   = 0.50, -- Mitad de mantenimiento de cordura
        range_mult    = 1.50, -- +50% alcance y leash
        duration_mult = 1.35, -- +35% duración
        speed_mult    = 0.40, -- Ralentiza al 40% (en vez de 55%)
        vuln_mult     = 1.20, -- +20% de daño recibido (en vez de +10%)
        staff_drain   = 0.04, -- 4% de carga al lanzar
    },

    EXORCISM_BUFFS = {
        cost_mult   = 0.70, -- 
        radius_mult = 1.40, -- +40% radio de búsqueda
        damage_mult = 1.25, -- +25% daño (250 HP)
        stun_mult   = 1.40, -- +40% duración del stun (3.5s)
        staff_drain = 0.05, -- 5% de carga del bastón
    },

    PACIFY_BUFFS = {
        cost_mult     = 0.70, -- 
        range_mult    = 1.50, -- +50% alcance
        duration_mult = 1.35, -- +35% duración del sueño
        staff_drain   = 0.04, -- 4% de carga del bastón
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
-- Registro ligero de árboles de Glom en el servidor (evita escanear GLOBAL.Ents)
local WLOM_TREES = {}
local GARDEN_HERE_RADIUS = 12 -- Si ya estás dentro de este radio, ignora ese árbol y busca el siguiente más cercano

local function RegisterGardenTree(inst)
    if not GLOBAL.TheWorld.ismastersim then
        return
    end

    WLOM_TREES[inst] = true
    inst:ListenForEvent("onremove", function()
        WLOM_TREES[inst] = nil
    end)
end

for _, tree_prefab in ipairs({ "wlom_tree", "wlom_tree_humongous" }) do
    AddPrefabPostInit(tree_prefab, RegisterGardenTree)
end

local function IsTeleportAlly(caster, target)
    if target == nil or not target:IsValid() then
        return false
    end
    if target == caster or target:HasTag("player") then
        return true
    end
    if target:HasTag("companion") or target:HasTag("shadowminion") then
        return true
    end
    if target.components.follower ~= nil then
        local leader = target.components.follower:GetLeader()
        if leader ~= nil and leader:HasTag("player") then
            return true
        end
    end
    return false
end

local function HasActiveTelebase(x, y, z)
    local find_telebase = GLOBAL.rawget(GLOBAL, "FindNearestActiveTelebase")
    if find_telebase ~= nil then
        return find_telebase(x, y, z, nil, 1) ~= nil
    end
    return false
end

-- Prioridad: 1) Telebase activa vanilla -> 2) wlom_tree más cercano (saltando el actual si ya estás en uno)
function WLOM_TELESTAFF.GetGardenDestination(caster, target)
    if target == nil or not target:IsValid() then
        return nil
    end

    local tx, ty, tz = target.Transform:GetWorldPosition()

    -- Si hay un Telelocator Focus activo, dejamos que actúe el destino vanilla
    if HasActiveTelebase(tx, ty, tz) then
        return nil
    end

    local here_sq = GARDEN_HERE_RADIUS * GARDEN_HERE_RADIUS
    local best_tree = nil
    local best_dsq = math.huge

    for tree in pairs(WLOM_TREES) do
        if tree:IsValid()
            and not tree:IsInLimbo()
            and not tree:HasTag("burnt")
            and not tree:HasTag("stump")
        then
            local gx, _, gz = tree.Transform:GetWorldPosition()
            local dx, dz = gx - tx, gz - tz
            local dsq = dx * dx + dz * dz

            if dsq > here_sq and dsq < best_dsq then
                best_dsq = dsq
                best_tree = tree
            end
        else
            WLOM_TREES[tree] = nil
        end
    end

    if best_tree == nil then
        return nil
    end

    local gx, _, gz = best_tree.Transform:GetWorldPosition()
    local spawn_radius = math.max(2.5, (best_tree:GetPhysicsRadius(0) or 0) + 1.5)
    local offset = GLOBAL.FindWalkableOffset(
        GLOBAL.Vector3(gx, 0, gz),
        math.random() * 2 * math.pi,
        spawn_radius,
        12,
        true,
        false
    )

    if offset ~= nil then
        return gx + offset.x, 0, gz + offset.z
    end
    return gx + spawn_radius, 0, gz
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
    local ox, oy, oz = target.Transform:GetWorldPosition()
    local puff_out = GLOBAL.SpawnPrefab("sand_puff_large_front")
    if puff_out ~= nil then
        puff_out.Transform:SetPosition(ox, oy, oz)
    end

    if target.Physics ~= nil then
        target.Physics:Teleport(gx, gy, gz)
    else
        target.Transform:SetPosition(gx, gy, gz)
    end

    if target:HasTag("player") then
        if target.SnapCamera ~= nil then
            target:SnapCamera()
        end
        if target.ScreenFade ~= nil then
            target:ScreenFade(true, 0.5)
        end
    end

    local puff_in = GLOBAL.SpawnPrefab("sand_puff_large_front")
    if puff_in ~= nil then
        puff_in.Transform:SetPosition(gx, gy, gz)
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

    -- Afinidad de velocidad (+15% al llevarlo en mano siendo Wlom)
    if inst.components.equippable ~= nil then
        local old_onequip = inst.components.equippable.onequipfn
        local old_onunequip = inst.components.equippable.onunequipfn

        inst.components.equippable:SetOnEquip(function(item, owner, ...)
            if old_onequip ~= nil then
                old_onequip(item, owner, ...)
            end
            if owner ~= nil and owner:HasTag("wlom") and owner.components.locomotor ~= nil then
                owner.components.locomotor:SetExternalSpeedMultiplier(
                    item,
                    "wlom_telestaff_speed",
                    WLOM_TELESTAFF.WALK_SPEED_MULT
                )
            end
        end)

        inst.components.equippable:SetOnUnequip(function(item, owner, ...)
            if owner ~= nil and owner.components.locomotor ~= nil then
                owner.components.locomotor:RemoveExternalSpeedMultiplier(item, "wlom_telestaff_speed")
            end
            if old_onunequip ~= nil then
                old_onunequip(item, owner, ...)
            end
        end)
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

        if is_glom and IsTeleportAlly(caster, dest_target) then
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