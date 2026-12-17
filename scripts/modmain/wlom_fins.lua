-- ===========================================================================
-- CAPAS DE ALETAS Y CABEZA DE GLOM (fin_back + head_back con AddNetwork)
-- ===========================================================================
local WlomFins = {}

local EXTRA_BUILD = "wlom_extra"
local EXTRA_BANK  = "extra_fin"
local FIN_DOWN_OFFSET = { 0, 0, 0 }

-- Animaciones de 1 sola cara (frontales) además de todos los emote* / emoteXL*
local FRONT_ONLY_ANIMS = {
    "eat_pre", "eat", "eat_lag",
    "quick_eat_pre", "quick_eat", "quick_eat_lag",
    "item_hat", "item_in", "item_out",
    "dial_loop", "yawn", "wakeup", "research", "hungry",
    "channel_pre", "channel_loop", "channel_pst",
    "carol", "flute", "horn", "panflute",
    "book", "book_pre", "book_loop", "book_pst",
    "map", "map_pre", "map_loop", "map_pst",
    "bedroll", "bedroll_wakeup",
    "sleep_pre", "sleep_loop", "sleep_pst",
    "knockout", "freeze", "frozen",
    "revive", "rebirth", "portal_jumpin", "portal_jumpout",
}

local FRONT_ONLY_SET = {}
for _, anim in ipairs(FRONT_ONLY_ANIMS) do
    FRONT_ONLY_SET[anim] = true
end

local SYNC_LOCO_ANIMS = {
    { name = "idle_loop", loop = true  },
    { name = "run_loop",  loop = true  },
    { name = "run_pre",   loop = false },
    { name = "run_pst",   loop = false },
}

local HAT_LAYERS = { "HAT", "HAIR_HAT", "HEAD_HAT", "HEAD_HAT_NOHELM", "HEAD_HAT_HELM" }
local MIRROR_LAYER_SET = { HEAD = true }
for _, layer in ipairs(HAT_LAYERS) do
    MIRROR_LAYER_SET[layer] = true
end

local OWNER_BY_ANIMSTATE = setmetatable({}, { __mode = "k" })
local ANIMSTATE_HOOKED = false

local function IsFrontAnim(inst, anim)
    if type(anim) ~= "string" then
        return false
    end
    if FRONT_ONLY_SET[anim] then
        return true
    end
    -- Cualquier animación dentro del estado "emote" es frontal (incluyendo /sit y /squat; las sillas usan estado "sitting")
    if inst.sg ~= nil and inst.sg.currentstate ~= nil and inst.sg.currentstate.name == "emote" then
        return true
    end
    if string.sub(anim, 1, 5) == "emote"
        or string.sub(anim, 1, 4) == "mime"
    then
        return true
    end
    return false
end

local function GetOverlay(inst)
    local overlay = inst._head_overlay
    if overlay == nil and inst._net_head_overlay ~= nil then
        overlay = inst._net_head_overlay:value()
    end
    if overlay ~= nil and overlay:IsValid() then
        return overlay
    end
    return nil
end

local function HookAnimStateForOverlay(sample_animstate)
    if ANIMSTATE_HOOKED or sample_animstate == nil then
        return
    end
    ANIMSTATE_HOOKED = true

    local mt = getmetatable(sample_animstate)
    local proto = (mt ~= nil and type(mt.__index) == "table") and mt.__index or AnimState

    local old_PlayAnimation = proto.PlayAnimation
    if old_PlayAnimation ~= nil then
        proto.PlayAnimation = function(self, anim, loop, ...)
            local inst = OWNER_BY_ANIMSTATE[self]
            if inst ~= nil and inst:IsValid() then
                local overlay = GetOverlay(inst)
                if overlay ~= nil then
                    old_PlayAnimation(overlay.AnimState, anim, loop, ...)
                    overlay._cur_anim = anim
                    overlay._queued_anim = nil
                end
                if TheWorld.ismastersim and inst._net_front_anim ~= nil then
                    inst._net_front_anim:set(IsFrontAnim(inst, anim))
                end
            end
            return old_PlayAnimation(self, anim, loop, ...)
        end
    end

    local old_PushAnimation = proto.PushAnimation
    if old_PushAnimation ~= nil then
        proto.PushAnimation = function(self, anim, loop, ...)
            local inst = OWNER_BY_ANIMSTATE[self]
            if inst ~= nil and inst:IsValid() then
                local overlay = GetOverlay(inst)
                if overlay ~= nil then
                    old_PushAnimation(overlay.AnimState, anim, loop, ...)
                    overlay._queued_anim = anim
                end
            end
            return old_PushAnimation(self, anim, loop, ...)
        end
    end

    for _, name in ipairs({ "SetPercent", "SetTime", "SetDeltaTimeMultiplier", "Pause", "Resume" }) do
        local old_fn = proto[name]
        if old_fn ~= nil then
            proto[name] = function(self, ...)
                local inst = OWNER_BY_ANIMSTATE[self]
                if inst ~= nil and inst:IsValid() then
                    local overlay = GetOverlay(inst)
                    if overlay ~= nil then
                        old_fn(overlay.AnimState, ...)
                    end
                end
                return old_fn(self, ...)
            end
        end
    end

    local old_Show = proto.Show
    if old_Show ~= nil then
        proto.Show = function(self, layer, ...)
            local inst = OWNER_BY_ANIMSTATE[self]
            if inst ~= nil and inst:IsValid() and MIRROR_LAYER_SET[layer] then
                local overlay = GetOverlay(inst)
                if overlay ~= nil then
                    old_Show(overlay.AnimState, layer, ...)
                end
            end
            return old_Show(self, layer, ...)
        end
    end

    local old_Hide = proto.Hide
    if old_Hide ~= nil then
        proto.Hide = function(self, layer, ...)
            local inst = OWNER_BY_ANIMSTATE[self]
            if inst ~= nil and inst:IsValid() and MIRROR_LAYER_SET[layer] then
                local overlay = GetOverlay(inst)
                if overlay ~= nil then
                    old_Hide(overlay.AnimState, layer, ...)
                end
            end
            return old_Hide(self, layer, ...)
        end
    end

    local old_OverrideSymbol = proto.OverrideSymbol
    if old_OverrideSymbol ~= nil then
        proto.OverrideSymbol = function(self, symbol, build, new_symbol, ...)
            if symbol == "swap_hat" then
                local inst = OWNER_BY_ANIMSTATE[self]
                if inst ~= nil and inst:IsValid() then
                    local overlay = GetOverlay(inst)
                    if overlay ~= nil then
                        old_OverrideSymbol(overlay.AnimState, symbol, build, new_symbol, ...)
                    end
                end
            end
            return old_OverrideSymbol(self, symbol, build, new_symbol, ...)
        end
    end

    local old_OverrideSkinSymbol = proto.OverrideSkinSymbol
    if old_OverrideSkinSymbol ~= nil then
        proto.OverrideSkinSymbol = function(self, symbol, skin_build, new_symbol, ...)
            if symbol == "swap_hat" then
                local inst = OWNER_BY_ANIMSTATE[self]
                if inst ~= nil and inst:IsValid() then
                    local overlay = GetOverlay(inst)
                    if overlay ~= nil then
                        old_OverrideSkinSymbol(overlay.AnimState, symbol, skin_build, new_symbol, ...)
                    end
                end
            end
            return old_OverrideSkinSymbol(self, symbol, skin_build, new_symbol, ...)
        end
    end

    local old_OverrideItemSkinSymbol = proto.OverrideItemSkinSymbol
    if old_OverrideItemSkinSymbol ~= nil then
        proto.OverrideItemSkinSymbol = function(self, symbol, ...)
            if symbol == "swap_hat" then
                local inst = OWNER_BY_ANIMSTATE[self]
                if inst ~= nil and inst:IsValid() then
                    local overlay = GetOverlay(inst)
                    if overlay ~= nil then
                        old_OverrideItemSkinSymbol(overlay.AnimState, symbol, ...)
                    end
                end
            end
            return old_OverrideItemSkinSymbol(self, symbol, ...)
        end
    end

    local old_ClearOverrideSymbol = proto.ClearOverrideSymbol
    if old_ClearOverrideSymbol ~= nil then
        proto.ClearOverrideSymbol = function(self, symbol, ...)
            if symbol == "swap_hat" then
                local inst = OWNER_BY_ANIMSTATE[self]
                if inst ~= nil and inst:IsValid() then
                    local overlay = GetOverlay(inst)
                    if overlay ~= nil then
                        old_ClearOverrideSymbol(overlay.AnimState, symbol, ...)
                    end
                end
            end
            return old_ClearOverrideSymbol(self, symbol, ...)
        end
    end
end

local function CreateFinDownFollower(inst)
    local fx = CreateEntity()
    fx.entity:AddTransform()
    fx.entity:AddAnimState()
    fx.entity:AddFollower()

    fx:AddTag("FX")
    fx:AddTag("NOCLICK")
    fx:AddTag("NOBLOCK")
    fx.persists = false

    fx.AnimState:SetBank(EXTRA_BANK)
    fx.AnimState:SetBuild(EXTRA_BUILD)
    fx.AnimState:PlayAnimation("fin_back")
    fx.AnimState:Pause()
    fx.AnimState:SetFinalOffset(-1)

    fx.entity:SetParent(inst.entity)
    fx.Follower:FollowSymbol(inst.GUID, "headbase", FIN_DOWN_OFFSET[1], FIN_DOWN_OFFSET[2], FIN_DOWN_OFFSET[3])
    fx:Hide()
    return fx
end

local function SetBaseHeadHidden(inst, hidden)
    if inst._base_head_hidden == hidden then
        return
    end
    inst._base_head_hidden = hidden
    if hidden then
        inst.AnimState:HideSymbol("headbase")
        inst.AnimState:HideSymbol("headbase_hat")
        inst.AnimState:HideSymbol("swap_hat")
    else
        inst.AnimState:ShowSymbol("headbase")
        inst.AnimState:ShowSymbol("headbase_hat")
        inst.AnimState:ShowSymbol("swap_hat")
    end
end

-- En el bank "wilson", el símbolo "face" NO existe en animaciones _up reales;
-- si devuelve coordenadas distintas de 0 mientras facing == FACING_UP, la animación es frontal.
local function IsPlayingLocomotion(inst)
    for _, info in ipairs(SYNC_LOCO_ANIMS) do
        if inst.AnimState:IsCurrentAnimation(info.name) then
            return true, info
        end
    end
    return false, nil
end

local function IsFrontOnlyAnim(inst, facing, is_loco)
    -- Si el cliente ya empezó a caminar/quedarse quieto, cortar cualquier estado frontal al instante
    if is_loco then
        return false
    end

    -- Señal replicada del servidor (cubre todos los emotes y frontales en las 4 direcciones)
    if inst._net_front_anim ~= nil and inst._net_front_anim:value() then
        return true
    end

    -- Respaldo inmediato en cliente para predicciones locales (ej. eat_lag)
    for _, anim in ipairs(FRONT_ONLY_ANIMS) do
        if inst.AnimState:IsCurrentAnimation(anim) then
            return true
        end
    end
    return false
end

local function UpdateVisualLayers(inst)
    if not inst:IsValid() or inst._fin_down_fx == nil then
        return
    end

    local overlay = GetOverlay(inst)

    if inst:HasTag("playerghost") then
        inst._fin_down_fx:Hide()
        SetBaseHeadHidden(inst, false)
        if overlay ~= nil then
            overlay:Hide()
        end
        return
    end

    local facing = inst.AnimState:GetCurrentFacing()
    local is_loco, loco_info = IsPlayingLocomotion(inst)
    local front_only = IsFrontOnlyAnim(inst, facing, is_loco)

    if facing == FACING_DOWN or front_only then
        inst._fin_down_fx:Show()
    else
        inst._fin_down_fx:Hide()
    end

    if overlay ~= nil then
        if facing == FACING_UP and not front_only then
            SetBaseHeadHidden(inst, true)
            overlay:Show()

            -- En cliente con predicción local (locomotor), sincronizar idle/run al instante
            if inst == ThePlayer and inst.components.locomotor ~= nil and loco_info ~= nil then
                if not overlay.AnimState:IsCurrentAnimation(loco_info.name) then
                    overlay.AnimState:PlayAnimation(loco_info.name, loco_info.loop)
                end
                overlay._cur_anim = loco_info.name
                overlay._queued_anim = nil
            end

            if overlay._queued_anim ~= nil and overlay.AnimState:IsCurrentAnimation(overlay._queued_anim) then
                overlay._cur_anim = overlay._queued_anim
                overlay._queued_anim = nil
            end

            if overlay._cur_anim ~= nil
                and inst.AnimState:IsCurrentAnimation(overlay._cur_anim)
                and overlay.AnimState:IsCurrentAnimation(overlay._cur_anim)
            then
                local target_time = inst.AnimState:GetCurrentAnimationTime()
                local overlay_time = overlay.AnimState:GetCurrentAnimationTime()
                if math.abs(overlay_time - target_time) > 0.015 then
                    overlay.AnimState:SetTime(target_time)
                end
            end
        else
            SetBaseHeadHidden(inst, false)
            overlay:Hide()
        end
    else
        SetBaseHeadHidden(inst, false)
    end
end

function WlomFins.CommonPostInit(inst)
    HookAnimStateForOverlay(inst.AnimState)
    OWNER_BY_ANIMSTATE[inst.AnimState] = inst

    inst._net_front_anim   = net_bool(inst.GUID, "wlom._front_anim")
    inst._net_head_overlay = net_entity(inst.GUID, "wlom._head_overlay", "wlom_head_overlay_dirty")

    inst:ListenForEvent("onremove", function()
        OWNER_BY_ANIMSTATE[inst.AnimState] = nil
    end)

    if not TheNet:IsDedicated() then
        inst._fin_down_fx = CreateFinDownFollower(inst)
        inst:ListenForEvent("wlom_head_overlay_dirty", UpdateVisualLayers)
        inst:DoPeriodicTask(0, UpdateVisualLayers)
    end
end

function WlomFins.MasterPostInit(inst)
    local overlay = SpawnPrefab("wlom_head_overlay")
    overlay.entity:SetParent(inst.entity)
    inst._head_overlay = overlay
    inst._net_head_overlay:set(overlay)
end

local function head_overlay_fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.Transform:SetFourFaced()

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")
    inst:AddTag("NOBLOCK")

    inst.AnimState:SetBank("wilson")
    inst.AnimState:SetBuild(EXTRA_BUILD)
    inst.AnimState:OverrideSymbol("headbase", "wlom", "headbase")
    inst.AnimState:OverrideSymbol("headbase_hat", "wlom", "headbase_hat")
    for _, layer in ipairs(HAT_LAYERS) do
        inst.AnimState:Hide(layer)
    end
    inst.AnimState:PlayAnimation("idle_loop", true)
    inst.AnimState:SetFinalOffset(1)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false
    return inst
end

WlomFins.HeadOverlayPrefab = Prefab("wlom_head_overlay", head_overlay_fn)

return WlomFins