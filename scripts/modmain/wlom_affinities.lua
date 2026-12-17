local GLOBAL = GLOBAL

-- ===========================================================================
-- TABLAS DE EQUIPO DE SOMBRAS
-- ===========================================================================
-- Todo el equipo de sombras (clásico + endgame): -50% drenaje de cordura
local SHADOW_EQUIPMENT = {
    nightsword          = true,
    armor_sanity        = true,
    purpleamulet        = true,
    batbat              = true,
    skeletonhat         = true,
    armor_skeleton      = true,
    dreadstonehat       = true,
    armor_dreadstone    = true,
    voidclothhat        = true,
    armor_voidcloth     = true,
    voidcloth_scythe    = true,
    voidcloth_umbrella  = true,
}

-- Solo equipo clásico de sombras: +durabilidad (gasta 75% en vez de 100%)
local CLASSIC_SHADOW_GEAR = {
    nightsword   = true,
    armor_sanity = true,
    batbat       = true,
    purpleamulet = true,
}

local CLASSIC_WEAR_MULT = 0.75

-- ===========================================================================
-- 1. COMODIDAD CON EQUIPO DE SOMBRAS (-50% drenaje pasivo de cordura)
-- ===========================================================================
local function WlomShadowSanityBonus(inst)
    local bonus_rate = 0

    if inst.components.inventory ~= nil then
        for _, item in pairs(inst.components.inventory.equipslots) do
            if item ~= nil and SHADOW_EQUIPMENT[item.prefab] and item.components.equippable ~= nil then
                local dap = item.components.equippable:GetDapperness(inst, false)
                if dap ~= nil and dap < 0 then
                    -- Devuelve la mitad del drenaje negativo
                    bonus_rate = bonus_rate + (-dap * 0.5)
                end
            end
        end
    end

    return bonus_rate
end

-- ===========================================================================
-- 2. DURABILIDAD EXTRA EN EQUIPO CLÁSICO DE SOMBRAS
-- ===========================================================================
local function InjectClassicShadowDurability(inst)
    if not GLOBAL.TheWorld.ismastersim then
        return
    end

    -- Armas con usos (nightsword, batbat)
    if inst.components.finiteuses ~= nil then
        local old_Use = inst.components.finiteuses.Use
        inst.components.finiteuses.Use = function(self, num)
            local cost = num or 1
            local owner = self.inst.components.inventoryitem and self.inst.components.inventoryitem.owner
            if owner ~= nil and owner:HasTag("wlom") then
                cost = cost * CLASSIC_WEAR_MULT
            end
            if old_Use ~= nil then
                return old_Use(self, cost)
            end
        end
    end

    -- Armadura (armor_sanity)
    if inst.components.armor ~= nil then
        local old_TakeDamage = inst.components.armor.TakeDamage
        inst.components.armor.TakeDamage = function(self, damage_amount)
            local dmg = damage_amount or 0
            local owner = self.inst.components.inventoryitem and self.inst.components.inventoryitem.owner
            if owner ~= nil and owner:HasTag("wlom") and dmg > 0 then
                dmg = dmg * CLASSIC_WEAR_MULT
            end
            if old_TakeDamage ~= nil then
                return old_TakeDamage(self, dmg)
            end
        end
    end

    -- Combustible por tiempo (purpleamulet)
    if inst.components.fueled ~= nil then
        local old_DoDelta = inst.components.fueled.DoDelta
        inst.components.fueled.DoDelta = function(self, amount, doer)
            local delta = amount or 0
            local owner = self.inst.components.inventoryitem and self.inst.components.inventoryitem.owner
            if owner ~= nil and owner:HasTag("wlom") and delta < 0 then
                delta = delta * CLASSIC_WEAR_MULT
            end
            if old_DoDelta ~= nil then
                return old_DoDelta(self, delta, doer)
            end
        end
    end
end

-- ===========================================================================
-- REGISTRO
-- ===========================================================================
AddPlayerPostInit(function(inst)
    if not GLOBAL.TheWorld.ismastersim then
        return
    end

    if inst:HasTag("wlom") and inst.components.sanity ~= nil then
        local old_custom_rate_fn = inst.components.sanity.custom_rate_fn
        inst.components.sanity.custom_rate_fn = function(player, dt)
            local base = old_custom_rate_fn ~= nil and old_custom_rate_fn(player, dt) or 0
            return base + WlomShadowSanityBonus(player)
        end
    end
end)

for prefab, _ in pairs(CLASSIC_SHADOW_GEAR) do
    AddPrefabPostInit(prefab, InjectClassicShadowDurability)
end