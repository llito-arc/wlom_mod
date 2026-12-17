local assets =
{
    Asset("ANIM", "anim/wlom_flower.zip"),
}

local prefabs =
{
    "shadow_puff",
}
local names = {"f1", "f2", "f3", "f4", "f5", "f6", "f7", "f8", "f9", "f10", "f11"}

local function setflowertype(inst, name)
    if inst.animname == nil or (name ~= nil and inst.animname ~= name) then
        inst.animname = name or names[math.random(#names)]
        inst.AnimState:PlayAnimation(inst.animname)
    end
end

-- Timer callback for the 1 real-life hour lifespan
local function ontimerdone(inst, data)
    if data ~= nil and data.name == "lifetime" then
        local fx = SpawnPrefab("shadow_puff")
        if fx ~= nil then
            fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
        end
        inst:Remove()
    end
end

local function onpickedfn(inst, picker)
    if picker ~= nil and picker.components.health ~= nil and not picker.components.health:IsDead() then
        if not picker:HasTag("wlom") then
            picker.components.health:DoDelta(-3, false, inst.prefab)
        else
            picker.components.health:DoDelta(1, false, inst.prefab)
        end
    end

    local fx = SpawnPrefab("shadow_puff")
    if fx ~= nil then
        fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddLight() -- 1. Initialize the Light Entity
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("wlom_flower")
    inst.AnimState:SetBuild("wlom_flower")
    inst.AnimState:SetRayTestOnBB(true)
    inst.AnimState:SetLightOverride(0.65)

    -- Luz morada sutil y difuminada (no interfiere con la visión nocturna)
    inst.Light:SetFalloff(0.85)
    inst.Light:SetIntensity(0.22)
    inst.Light:SetRadius(2.0)
    inst.Light:SetColour(125 / 255, 55 / 255, 195 / 255)
    inst.Light:Enable(true)

    inst:AddTag("flower")
    inst:AddTag("wlom_flower")
    inst:AddTag("cattoy")

    inst:SetDeploySmartRadius(DEPLOYSPACING_RADIUS[DEPLOYSPACING.LESS] / 2)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    -- Aura de cordura (3/min por flor) con caída suave para que se sumen en el jardín
    inst:AddComponent("sanityaura")
    inst.components.sanityaura.aura = 3 / 60
    inst.components.sanityaura.fallofffn = function(inst, observer, distsq)
        if distsq <= 16 then -- Hasta 4 metros: 100% de efecto
            return 1
        end
        return 1 + (distsq - 16) / 16 -- Caída suave hasta los 10 metros
    end
    -- ========================================================
    -- MICRO-HEATER (Extra thematic feature)
    -- ========================================================
    -- Provides a tiny amount of warmth. A field of these could save a freezing player.
    inst:AddComponent("heater")
    inst.components.heater.heat = 15

    -- Pickable Setup
    inst:AddComponent("pickable")
    inst.components.pickable.picksound = "dontstarve/wilson/pickup_plants"
    -- nil item prevents it from giving petals; 0 reset time means it never regrows
    inst.components.pickable:SetUp(nil, 0) 
    inst.components.pickable.onpickedfn = onpickedfn
    inst.components.pickable.remove_when_picked = true
    inst.components.pickable.quickpick = true

    if not POPULATING then
        setflowertype(inst)
    end

    -- Built-in persistence for animations and timers
    inst.OnSave = function(inst, data)
        data.anim = inst.animname
    end

    inst.OnLoad = function(inst, data)
        setflowertype(inst, data ~= nil and data.anim or nil)
    end

    return inst
end

return Prefab("wlom_flower", fn, assets, prefabs)