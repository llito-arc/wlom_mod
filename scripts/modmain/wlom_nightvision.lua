local M = {}

local SAMPLE_RADIUS = 2.8 -- Ignora luces diminutas pegadas al jugador (piedra térmica, etc.)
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

-- Promedia la luz en un anillo alrededor del jugador para ignorar luces de bolsillo
local function GetSurroundingLight(inst)
    local x, _, z = inst.Transform:GetWorldPosition()
    local l1 = TheSim:GetLightAtPoint(x + SAMPLE_RADIUS, 0, z)
    local l2 = TheSim:GetLightAtPoint(x - SAMPLE_RADIUS, 0, z)
    local l3 = TheSim:GetLightAtPoint(x, 0, z + SAMPLE_RADIUS)
    local l4 = TheSim:GetLightAtPoint(x, 0, z - SAMPLE_RADIUS)
    return (l1 + l2 + l3 + l4) * 0.25
end

local function ApplyNightVision(inst)
    if inst.components.playervision == nil then
        return
    end

    if inst._net_nightvision:value() and not inst._near_wlom_extranger then
        inst.components.playervision:ForceNightVision(true)
        inst.components.playervision:SetCustomCCTable(GetVisionCCTable())
    else
        inst.components.playervision:ForceNightVision(false)
        inst.components.playervision:SetCustomCCTable(nil)
    end
end

function M.Update(inst)
    if not inst:IsValid() then
        return
    end

    local is_ghost = inst:HasTag("playerghost")
    local sanity_pct = inst.components.sanity ~= nil and inst.components.sanity:GetPercent() or 0
    local in_dark_phase = TheWorld:HasTag("cave") or TheWorld.state.isnight

    local can_have_vision = (not is_ghost)
        and in_dark_phase
        and (sanity_pct >= TUNING.WLOM_NIGHTVISION_SANITY_THRESHOLD)

    local currently_active = inst._net_nightvision:value()
    local should_have_vision = false

    if can_have_vision then
        local light = GetSurroundingLight(inst)
        if currently_active then
            should_have_vision = light < TUNING.WLOM_NIGHTVISION_OFF_LIGHT
        else
            should_have_vision = light <= TUNING.WLOM_NIGHTVISION_ON_LIGHT
        end
    end

    if currently_active ~= should_have_vision then
        inst._net_nightvision:set(should_have_vision)
        ApplyNightVision(inst)
    end
end

function M.CommonPostInit(inst)
    inst._net_nightvision = net_bool(inst.GUID, "wlom.nightvision", "wlom_nightvisiondirty")
    if not TheWorld.ismastersim then
        inst:ListenForEvent("wlom_nightvisiondirty", ApplyNightVision)
    end
    if not TheNet:IsDedicated() then
        inst:ListenForEvent("wlom_extranger_aura", ApplyNightVision)
    end
end

function M.MasterPostInit(inst)
    inst:ListenForEvent("sanitydelta", M.Update)
    inst:WatchWorldState("isnight", M.Update)
    inst:WatchWorldState("isday", M.Update)
    inst:WatchWorldState("isdusk", M.Update)
end

return M