local Config = require("prefabs/wlom_tree/config")

local M = {}

local TREE_MUST_TAGS = { "wlom_darkness_shelter" }
local TREE_CANT_TAGS = { "burnt", "INLIMBO" }

local function SmoothStep(t)
    t = math.clamp(t, 0, 1)
    return t * t * (3 - 2 * t)
end

local function GetBaseAmbient(world)
    local al = world.components.ambientlighting
    if al ~= nil and al.GetRealColour ~= nil then
        local r, g, b = al:GetRealColour()
        if r ~= nil and g ~= nil and b ~= nil then
            return r, g, b
        end
    end
    if world.state.isdusk then
        return 0.65, 0.55, 0.60
    end
    return 1.0, 1.0, 1.0
end

local function IsPlayerInGarden(player)
    local x, _, z = player.Transform:GetWorldPosition()
    local trees = TheSim:FindEntities(x, 0, z, Config.NIGHT_AURA_MAX_SEARCH, TREE_MUST_TAGS, TREE_CANT_TAGS)

    for _, tree in ipairs(trees) do
        if tree:IsValid() and tree._net_stage_id ~= nil then
            local stage = Config.STAGE_BY_ID[tree._net_stage_id:value()]
            local radius = stage ~= nil and stage.night_aura_radius or 0
            if radius > 0 then
                local tx, _, tz = tree.Transform:GetWorldPosition()
                local dx, dz = x - tx, z - tz
                if (dx * dx + dz * dz) <= (radius * radius) then
                    return true
                end
            end
        end
    end

    return false
end

local function StopFadeTask(world)
    if world._wlom_night_fade_task ~= nil then
        world._wlom_night_fade_task:Cancel()
        world._wlom_night_fade_task = nil
    end
end

local function ResetImmediate(world)
    StopFadeTask(world)
    if world._wlom_night_aura_alpha ~= 0 then
        world._wlom_night_aura_alpha = 0
        world._wlom_night_aura_target = 0
        world:PushEvent("overrideambientlighting", nil)
    end
end

local function ApplyAlpha(world, alpha)
    if alpha <= 0 then
        world:PushEvent("overrideambientlighting", nil)
        return
    end

    local k = SmoothStep(alpha)
    local r0, g0, b0 = GetBaseAmbient(world)
    local c = Config.NIGHT_AURA_AMBIENT

    local r = r0 + (c[1] - r0) * k
    local g = g0 + (c[2] - g0) * k
    local b = b0 + (c[3] - b0) * k
    world:PushEvent("overrideambientlighting", Point(r, g, b))
end

local function SetNightTarget(world, active)
    if world == nil then
        return
    end

    local target = active and 1 or 0
    if world._wlom_night_aura_target == target then
        return
    end
    world._wlom_night_aura_target = target

    if world._wlom_night_fade_task == nil then
        local last_time = GetTime()
        local fade_time = math.max(0.1, Config.NIGHT_AURA_FADE_TIME or 1.5)

        world._wlom_night_fade_task = world:DoPeriodicTask(0, function()
            local now = GetTime()
            local dt = math.min(0.1, now - last_time)
            last_time = now

            local cur = world._wlom_night_aura_alpha or 0
            local dst = world._wlom_night_aura_target or 0
            local step = dt / fade_time

            if cur < dst then
                cur = math.min(dst, cur + step)
            elseif cur > dst then
                cur = math.max(dst, cur - step)
            end

            world._wlom_night_aura_alpha = cur
            ApplyAlpha(world, cur)

            if cur == dst then
                StopFadeTask(world)
            end
        end)
    end
end

local function UpdateClientAura(world)
    local player = ThePlayer
    if player == nil or not player:IsValid() or world == nil then
        ResetImmediate(world)
        return
    end

    -- Si se activa la visión nocturna, soltamos el override al instante para no oscurecerla
    local has_nv = player.components.playervision ~= nil and player.components.playervision:HasNightVision()
    if has_nv then
        ResetImmediate(world)
        return
    end

    if world.state.isnight or world:HasTag("cave") then
        SetNightTarget(world, false)
        return
    end

    SetNightTarget(world, IsPlayerInGarden(player))
end

function M.RegisterClient()
    if TheNet:IsDedicated() or TheWorld == nil or TheWorld._wlom_night_aura_registered then
        return
    end
    TheWorld._wlom_night_aura_registered = true
    TheWorld._wlom_night_aura_alpha = 0
    TheWorld._wlom_night_aura_target = 0
    TheWorld:DoPeriodicTask(0.25, UpdateClientAura)
end

return M