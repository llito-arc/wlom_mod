local assets = {
    Asset("ANIM", "anim/wlom_darkness.zip"),
    Asset("ATLAS", "images/inventoryimages/wlom_darkness.xml"),
    Asset("IMAGE", "images/inventoryimages/wlom_darkness.tex"),
}

local prefabs = {
    "wlom_darkness_burst_fx",
}

local BANK  = "darkness"
local BUILD = "wlom_darkness"

-- Ajustes visuales de opacidad y tiempos (en segundos)
local MAX_ALPHA       = 1.0
local SPAWN_FADE_TIME = 0.85
local PICK_HOLD_TIME  = 0.15
local PICK_FADE_TIME  = 0.75

-- Duración en el suelo según la luz (en segundos)
local DARK_LIFETIME   = 180 -- Oscuridad total
local EDGE_LIFETIME   = 12  -- Borde de una hoguera (light ~0.35)
local BRIGHT_LIFETIME = 4   -- Luz directa / día (light >= 0.65)

-- Protección del jardín de Glom (en segundos)
local SHELTER_SEARCH_RADIUS  = 18 -- Debe ser >= al radio del árbol grande

local SHORT_DARK_LIFETIME    = TUNING.TOTAL_DAY_TIME * 1.0 -- 8 min de noche (árbol pequeño)
local SHORT_BRIGHT_LIFETIME  = 180                         -- 3 min de día (árbol pequeño)

local TALL_DARK_LIFETIME     = TUNING.TOTAL_DAY_TIME * 2.0 -- 16 min de noche (árbol grande)
local TALL_BRIGHT_LIFETIME   = TUNING.TOTAL_DAY_TIME * 1.0 -- 8 min de día (árbol grande)

-- ===========================================================================
--                          UTILIDADES DE FADE (CLIENTE)
-- ===========================================================================
local function StopFadeTask(inst)
    if inst._fade_task ~= nil then
        inst._fade_task:Cancel()
        inst._fade_task = nil
    end
end

local function SmoothStep(t)
    t = math.clamp(t, 0, 1)
    return t * t * (3 - 2 * t)
end

local function StartFadeIn(inst)
    if TheNet:IsDedicated() or inst.AnimState == nil then
        return
    end

    StopFadeTask(inst)
    local start_time = GetTime()
    inst.AnimState:SetMultColour(1, 1, 1, 0)

    inst._fade_task = inst:DoPeriodicTask(0, function()
        local t = (GetTime() - start_time) / SPAWN_FADE_TIME
        local alpha = SmoothStep(t) * MAX_ALPHA
        inst.AnimState:SetMultColour(1, 1, 1, alpha)

        if t >= 1 then
            StopFadeTask(inst)
        end
    end)
end

local function SetInstantAlpha(inst)
    if TheNet:IsDedicated() or inst.AnimState == nil then
        return
    end

    StopFadeTask(inst)
    inst.AnimState:SetMultColour(1, 1, 1, MAX_ALPHA)
end

local function StartBurstFadeOut(inst)
    if TheNet:IsDedicated() or inst.AnimState == nil then
        return
    end

    StopFadeTask(inst)
    local start_time = GetTime()
    inst.AnimState:SetMultColour(1, 1, 1, MAX_ALPHA)

    inst._fade_task = inst:DoPeriodicTask(0, function()
        local elapsed = GetTime() - start_time
        if elapsed <= PICK_HOLD_TIME then
            inst.AnimState:SetMultColour(1, 1, 1, MAX_ALPHA)
            return
        end

        local t = (elapsed - PICK_HOLD_TIME) / PICK_FADE_TIME
        local alpha = (1 - SmoothStep(t)) * MAX_ALPHA
        inst.AnimState:SetMultColour(1, 1, 1, alpha)

        if t >= 1 then
            StopFadeTask(inst)
        end
    end)
end

-- ===========================================================================
--                     FX DE EXPLOSIÓN ("pick" / despawn)
-- ===========================================================================
local function burst_fx_fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")
    inst:AddTag("NOBLOCK")

    inst.AnimState:SetBank(BANK)
    inst.AnimState:SetBuild(BUILD)
    inst.AnimState:PlayAnimation("pick", false)

    if not TheNet:IsDedicated() then
        StartBurstFadeOut(inst)
    end

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false
    inst:ListenForEvent("animover", inst.Remove)
    inst:DoTaskInTime(1.2, inst.Remove)

    return inst
end

local function SpawnBurstFX(x, y, z)
    local fx = SpawnPrefab("wlom_darkness_burst_fx")
    if fx ~= nil then
        fx.Transform:SetPosition(x, y, z)
    end
end

-- ===========================================================================
--                     DESGASTE EN EL SUELO SEGÚN LA LUZ
-- ===========================================================================
local function StopDecayTask(inst)
    if inst._decay_task ~= nil then
        inst._decay_task:Cancel()
        inst._decay_task = nil
    end
end

local SHELTER_MUST_TAGS = { "wlom_darkness_shelter" }
local SHELTER_CANT_TAGS = { "burnt", "INLIMBO" }

local function GetShelterLevel(x, z)
    local trees = TheSim:FindEntities(x, 0, z, SHELTER_SEARCH_RADIUS, SHELTER_MUST_TAGS, SHELTER_CANT_TAGS)
    local best = 0

    for _, tree in ipairs(trees) do
        if tree:IsValid() then
            local radius = tree.GetDarknessShelterRadius ~= nil and tree:GetDarknessShelterRadius() or 12
            if radius > 0 then
                local tx, _, tz = tree.Transform:GetWorldPosition()
                local dx, dz = x - tx, z - tz
                if (dx * dx + dz * dz) <= (radius * radius) then
                    local level = (tree.size == "tall") and 2 or 1
                    if level > best then
                        best = level
                        if best == 2 then
                            break
                        end
                    end
                end
            end
        end
    end

    return best
end

local function GetDecayRateForLight(light, shelter_level)
    if shelter_level == 2 then
        local t = math.clamp((light - 0.05) / 0.60, 0, 1)
        local lifetime = TALL_DARK_LIFETIME + (TALL_BRIGHT_LIFETIME - TALL_DARK_LIFETIME) * t
        return 1 / lifetime
    elseif shelter_level == 1 then
        local t = math.clamp((light - 0.05) / 0.60, 0, 1)
        local lifetime = SHORT_DARK_LIFETIME + (SHORT_BRIGHT_LIFETIME - SHORT_DARK_LIFETIME) * t
        return 1 / lifetime
    end

    if light <= 0.05 then
        return 1 / DARK_LIFETIME
    elseif light <= 0.35 then
        local t = (light - 0.05) / 0.30
        local lifetime = DARK_LIFETIME + (EDGE_LIFETIME - DARK_LIFETIME) * t
        return 1 / lifetime
    elseif light <= 0.65 then
        local t = (light - 0.35) / 0.30
        local lifetime = EDGE_LIFETIME + (BRIGHT_LIFETIME - EDGE_LIFETIME) * t
        return 1 / lifetime
    else
        return 1 / BRIGHT_LIFETIME
    end
end

local function StartDecayTask(inst)
    StopDecayTask(inst)
    inst._stability = 1.0

    inst._decay_task = inst:DoPeriodicTask(1, function()
        if inst._despawning or inst.components.inventoryitem:IsHeld() then
            StopDecayTask(inst)
            return
        end

        local x, _, z = inst.Transform:GetWorldPosition()
        local light = TheSim:GetLightAtPoint(x, 0, z)
        local shelter_level = GetShelterLevel(x, z)
        inst._stability = inst._stability - GetDecayRateForLight(light, shelter_level)

        if inst._stability <= 0 then
            StopDecayTask(inst)
            inst:Despawn()
        end
    end)
end

-- ===========================================================================
--                         ÍTEM FÍSICO: wlom_darkness
-- ===========================================================================
local function OnDropped(inst)
    -- Al soltarlo desde el inventario entra directo en idle_loop sin fade-in
    inst.AnimState:PlayAnimation("idle_loop", true)
    inst._instant_alpha_event:push()
    StartDecayTask(inst)
end

local function OnPickup(inst, pickupguy, src_pos)
    StopDecayTask(inst)
    inst:Hide()

    if src_pos ~= nil then
        SpawnBurstFX(src_pos.x, src_pos.y, src_pos.z)
    else
        local x, y, z = inst.Transform:GetWorldPosition()
        SpawnBurstFX(x, y, z)
    end
end

local function Despawn(inst)
    if inst._despawning then
        return
    end
    inst._despawning = true

    StopDecayTask(inst)
    StopFadeTask(inst)

    local x, y, z = inst.Transform:GetWorldPosition()
    inst:Hide()
    SpawnBurstFX(x, y, z)
    inst:Remove()
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst:AddTag("wlom_darkness")

    inst.AnimState:SetBank(BANK)
    inst.AnimState:SetBuild(BUILD)
    inst.AnimState:PlayAnimation("spawn")
    inst.AnimState:PushAnimation("idle_loop", true)

    inst._instant_alpha_event = net_event(inst.GUID, "wlom_darkness.instant_alpha")

    if not TheNet:IsDedicated() then
        inst:ListenForEvent("wlom_darkness.instant_alpha", SetInstantAlpha)
        StartFadeIn(inst)
    end

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("tradable")
    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

    inst:AddComponent("edible")
    inst.components.edible.foodtype = FOODTYPE.WLOM_DARKNESS
    inst.components.edible.healthvalue = 0
    inst.components.edible.hungervalue = 2
    inst.components.edible.sanityvalue = 3

    inst.components.edible:SetOnEatenFn(function(inst, eater)
        if eater ~= nil and eater:IsValid() then
            local fx = SpawnPrefab("statue_transition_2")
            if fx ~= nil then
                local x, y, z = eater.Transform:GetWorldPosition()
                fx.Transform:SetPosition(x, y + 1, z)
                fx.Transform:SetScale(0.5, 0.5, 0.5)
            end
        end
    end)

    inst:AddComponent("fuel")
    inst.components.fuel.fueltype = FUELTYPE.WLOM_DARKNESS
    inst.components.fuel.fuelvalue = 1 -- El escudo aplica el 15% exacto al recibirlo

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "wlom_darkness"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/wlom_darkness.xml"
    inst.components.inventoryitem:SetOnDroppedFn(OnDropped)
    inst.components.inventoryitem:SetOnPickupFn(OnPickup)
    inst.components.inventoryitem:SetOnPutInInventoryFn(StopDecayTask)
    -- Cuando tengas el icono de inventario, descomenta estas dos líneas:
    -- inst.components.inventoryitem.atlasname = "images/inventoryimages/wlom_darkness.xml"
    -- inst.components.inventoryitem.imagename = "wlom_darkness"

    inst.Despawn = Despawn
    StartDecayTask(inst)

    return inst
end

return Prefab("wlom_darkness", fn, assets, prefabs),
    Prefab("wlom_darkness_burst_fx", burst_fx_fn, assets)