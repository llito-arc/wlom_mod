-- ===========================================================================
-- EFECTOS VISUALES GENERALES DE GLOM (Escudo FX)
-- ===========================================================================
local WlomVisuals = {}

local SHIELD_R, SHIELD_G, SHIELD_B = 61 / 255, 14 / 255, 99 / 255 -- #3d0e63

local function ApplyShieldBaseTint(inst)
    if inst.AnimState ~= nil then
        inst.AnimState:SetMultColour(0.55, 0.20, 0.80, 0.78)
        inst.AnimState:SetAddColour(SHIELD_R * 0.30, SHIELD_G * 0.30, SHIELD_B * 0.30, 0)
    end
end

local function OnShieldFlashClient(inst)
    if TheNet:IsDedicated() or inst.AnimState == nil then
        return
    end
    inst.AnimState:SetMultColour(0.85, 0.45, 1.0, 0.90)
    inst.AnimState:SetAddColour(SHIELD_R, SHIELD_G, SHIELD_B, 0)

    if inst._flash_task ~= nil then
        inst._flash_task:Cancel()
    end
    inst._flash_task = inst:DoTaskInTime(0.12, function()
        inst._flash_task = nil
        ApplyShieldBaseTint(inst)
    end)
end

local function UpdateShieldFeedback(inst)
    if inst.AnimState == nil then
        return
    end

    local pct = (inst._hp_pct ~= nil and inst._hp_pct:value() or 100) / 100

    -- Por encima del 75% de vida se mantiene estable
    if pct >= 0.75 then
        inst.Transform:SetPosition(0, 0.15, 0)
        if inst._flash_task == nil then
            ApplyShieldBaseTint(inst)
        end
        return
    end

    -- Urgencia de 0 (75% vida) a 1 (0% vida)
    local u = math.clamp((0.75 - pct) / 0.75, 0, 1)
    local t = GetTime()

    -- Temblor sutil proporcional al daño recibido
    local jitter = 0.01 + u * 0.04
    inst.Transform:SetPosition(
        math.sin(t * 47) * jitter,
        0.15 + math.cos(t * 53) * jitter,
        0
    )

    -- Parpadeo cada vez más rápido y marcado conforme baja la vida
    if inst._flash_task == nil then
        local freq = 2.5 + u * 8.5 -- De 2.5 Hz a 11 Hz
        local wave = 0.5 + 0.5 * math.sin(t * freq * math.pi * 2)
        local alpha = Lerp(0.28 + (1 - u) * 0.35, 0.88, wave)
        local boost = wave * (0.20 + u * 0.45)

        inst.AnimState:SetMultColour(
            0.55 + boost * 0.45,
            0.20 + boost * 0.35,
            0.80 + boost * 0.20,
            alpha
        )
        inst.AnimState:SetAddColour(
            SHIELD_R * (0.30 + boost),
            SHIELD_G * (0.30 + boost),
            SHIELD_B * (0.30 + boost),
            0
        )
    end
end

local function shield_fx_fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddLight()
    inst.entity:AddNetwork()

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")
    inst:AddTag("NOBLOCK")
    inst:AddTag("wlom_shield_fx")

    inst.Transform:SetScale(0.78, 0.78, 0.78)

    inst.AnimState:SetBank("forcefield")
    inst.AnimState:SetBuild("forcefield")
    inst.AnimState:PlayAnimation("open")
    inst.AnimState:PushAnimation("idle_loop", true)
    -- Sin bloom y con LightOverride bajo para quitar el brillo blanco
    inst.AnimState:SetLightOverride(0.25)
    ApplyShieldBaseTint(inst)

    -- Luz morada tenue (#3d0e63), solo la justa
    inst.Light:SetRadius(0.85)
    inst.Light:SetIntensity(0.35)
    inst.Light:SetFalloff(0.90)
    inst.Light:SetColour(SHIELD_R, SHIELD_G, SHIELD_B)
    inst.Light:Enable(true)

    inst._flash_event = net_event(inst.GUID, "wlom_shield_fx.flash")
    inst._hp_pct = net_byte(inst.GUID, "wlom_shield_fx.hp_pct")
    inst._hp_pct:set(100)

    if not TheNet:IsDedicated() then
        inst:ListenForEvent("wlom_shield_fx.flash", OnShieldFlashClient)
        inst:DoPeriodicTask(0, UpdateShieldFeedback)
    end

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst.Flash = function(fx)
        fx._flash_event:push()
    end

    inst.SetHealthPercent = function(fx, pct)
        local val = math.clamp(math.floor((pct or 0) * 100 + 0.5), 0, 100)
        fx._hp_pct:set(val)
    end

    inst.kill_fx = function(fx)
        fx.Light:Enable(false)
        fx.AnimState:PlayAnimation("close")
        fx:ListenForEvent("animover", fx.Remove)
        fx:DoTaskInTime(0.6, fx.Remove)
    end

    return inst
end

-- Dependencia de "forcefieldfx" para cargar sus assets vanilla sin riesgo de rutas
WlomVisuals.ShieldFxPrefab = Prefab("wlom_shield_fx", shield_fx_fn, nil, { "forcefieldfx" })

return WlomVisuals