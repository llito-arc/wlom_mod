local Config = require("prefabs/wlom_tree/config")

local M = {}

local TREE_MUST_TAGS = { "wlom_darkness_shelter" }
local TREE_CANT_TAGS = { "burnt", "INLIMBO" }

-- El aura es 100% hasta el 65% del radio y se difumina suavemente hasta el borde (100%)
local INNER_RADIUS_RATIO = Config.NIGHT_AURA_EDGE_RATIO or 0.65
local RELEASE_EPSILON    = 0.004 -- Margen para soltar el override sin salto visual

local function SmoothStep(t)
    t = math.clamp(t, 0, 1)
    return t * t * (3 - 2 * t)
end

local function GetBaseAmbient(world)
    local al = world.components.ambientlighting
    if al ~= nil then
        if al.GetVisualColour ~= nil then
            local r, g, b = al:GetVisualColour()
            if r ~= nil and g ~= nil and b ~= nil then
                return r, g, b
            end
        end
        if al.GetRealColour ~= nil then
            local r, g, b = al:GetRealColour()
            if r ~= nil and g ~= nil and b ~= nil then
                return r, g, b
            end
        end
    end
    if world.state.isnight then
        return 0.0, 0.0, 0.0
    end
    if world.state.isdusk then
        return 0.65, 0.55, 0.60
    end
    return 1.0, 1.0, 1.0
end

-- Devuelve un factor continuo [0..1] según la cercanía al árbol más influyente
local function GetGardenFactor(player)
    local x, _, z = player.Transform:GetWorldPosition()
    local trees = TheSim:FindEntities(x, 0, z, Config.NIGHT_AURA_MAX_SEARCH, TREE_MUST_TAGS, TREE_CANT_TAGS)

    local best = 0
    for _, tree in ipairs(trees) do
        if tree:IsValid() and tree._net_stage_id ~= nil then
            local stage = Config.STAGE_BY_ID[tree._net_stage_id:value()]
            local radius = stage ~= nil and stage.night_aura_radius or 0
            if radius > 0 then
                local tx, _, tz = tree.Transform:GetWorldPosition()
                local dx, dz = x - tx, z - tz
                local dist_sq = dx * dx + dz * dz
                if dist_sq <= radius * radius then
                    local dist = math.sqrt(dist_sq)
                    local inner = radius * INNER_RADIUS_RATIO
                    local factor
                    if dist <= inner or radius <= inner then
                        factor = 1
                    else
                        factor = SmoothStep(1 - (dist - inner) / (radius - inner))
                    end
                    if factor > best then
                        best = factor
                        if best >= 1 then
                            return 1
                        end
                    end
                end
            end
        end
    end

    return best
end

local function StopFadeTask(world)
    if world._wlom_night_fade_task ~= nil then
        world._wlom_night_fade_task:Cancel()
        world._wlom_night_fade_task = nil
    end
end

local function ReleaseOverride(world)
    StopFadeTask(world)
    world._wlom_night_cur = nil
    if world._wlom_night_override_active then
        world._wlom_night_override_active = false
        world:PushEvent("overrideambientlighting", nil)
    end
end

local function GetDesiredColour(world, factor)
    local r0, g0, b0 = GetBaseAmbient(world)
    if factor <= 0 then
        return r0, g0, b0
    end

    local c = Config.NIGHT_AURA_AMBIENT
    return
        r0 + (c[1] - r0) * factor,
        g0 + (c[2] - g0) * factor,
        b0 + (c[3] - b0) * factor
end

local function EnsureFadeTask(world)
    if world._wlom_night_fade_task ~= nil then
        return
    end

    local last_time = GetTime()
    -- Con suavizado exponencial, 3 / fade_time alcanza ~95% del objetivo en fade_time segundos
    local fade_time = math.max(0.15, Config.NIGHT_AURA_FADE_TIME or 1.5)
    local rate = 3.0 / fade_time

    world._wlom_night_fade_task = world:DoPeriodicTask(0, function()
        local now = GetTime()
        local dt = math.min(0.1, math.max(0, now - last_time))
        last_time = now

        local factor = world._wlom_night_aura_target or 0
        local tr, tg, tb = GetDesiredColour(world, factor)

        if world._wlom_night_cur == nil then
            local r0, g0, b0 = GetBaseAmbient(world)
            world._wlom_night_cur = { r0, g0, b0 }
        end

        local cur = world._wlom_night_cur
        local blend = 1 - math.exp(-rate * dt)

        cur[1] = cur[1] + (tr - cur[1]) * blend
        cur[2] = cur[2] + (tg - cur[2]) * blend
        cur[3] = cur[3] + (tb - cur[3]) * blend

        local diff = math.max(
            math.abs(cur[1] - tr),
            math.abs(cur[2] - tg),
            math.abs(cur[3] - tb)
        )

        -- Si ya salimos del aura y el color coincide con el ambiente real, soltamos sin salto
        if factor <= 0 and diff <= RELEASE_EPSILON then
            ReleaseOverride(world)
            return
        end

        world._wlom_night_override_active = true
        world:PushEvent("overrideambientlighting", Point(cur[1], cur[2], cur[3]))

        -- Si estamos al 100% dentro del jardín y ya alcanzamos el color fijo, pausamos el bucle
        if factor >= 1 and diff <= RELEASE_EPSILON then
            local c = Config.NIGHT_AURA_AMBIENT
            cur[1], cur[2], cur[3] = c[1], c[2], c[3]
            world:PushEvent("overrideambientlighting", Point(c[1], c[2], c[3]))
            StopFadeTask(world)
        end
    end)
end

local function UpdateClientAura(world)
    local player = ThePlayer
    if player == nil or not player:IsValid() or world == nil then
        ReleaseOverride(world)
        return
    end

    -- Si la visión nocturna está activa, soltamos al instante para no oscurecerla
    local has_nv = player.components.playervision ~= nil and player.components.playervision:HasNightVision()
    if has_nv then
        ReleaseOverride(world)
        world._wlom_night_aura_target = 0
        return
    end

    local target = 0
    if not world.state.isnight and not world:HasTag("cave") then
        target = GetGardenFactor(player)
    end

    world._wlom_night_aura_target = target

    if target > 0 or world._wlom_night_override_active then
        EnsureFadeTask(world)
    end
end

function M.RegisterClient()
    if TheNet:IsDedicated() or TheWorld == nil or TheWorld._wlom_night_aura_registered then
        return
    end
    TheWorld._wlom_night_aura_registered = true
    TheWorld._wlom_night_aura_target = 0
    TheWorld._wlom_night_override_active = false
    TheWorld._wlom_night_cur = nil

    -- Comprobación más frecuente (0.1s) + reacción instantánea al cambio de fase
    TheWorld:DoPeriodicTask(0.1, UpdateClientAura)
    TheWorld:WatchWorldState("isnight", function(world)
        UpdateClientAura(world)
    end)
    TheWorld:WatchWorldState("isdusk", function(world)
        UpdateClientAura(world)
    end)
end

return M