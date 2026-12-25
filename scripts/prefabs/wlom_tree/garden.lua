local Config = require("prefabs/wlom_tree/config")

local M = {}

function M.GetStageData(inst)
    return Config.STAGES[inst.size] or Config.STAGES.tall
end

function M.SpawnDarkPuff(pos)
    local fx = SpawnPrefab("shadow_puff")
    if fx ~= nil then
        fx.Transform:SetPosition(pos:Get())
    end
end

function M.IsSpaceClear(inst)
    local x, y, z = inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(
        x, y, z, Config.CLEAR_SPACE_RADIUS,
        nil, Config.COMPETING_CANT_TAGS, Config.COMPETING_ONEOF_TAGS
    )
    for _, ent in ipairs(ents) do
        if ent ~= inst and ent:IsValid() then
            return false
        end
    end
    return true
end

function M.GetHappiness(inst)
    local base = inst._happiness_base or 0
    local buff = inst._space_clear and Config.HAPPINESS_CLEAR_BUFF or 0
    return math.min(Config.HAPPINESS_MAX, base + buff)
end

function M.MarkVisited(inst)
    inst._visited_today = true
    inst._neglect_days = 0
end

function M.CheckPlayerVisit(inst)
    local x, y, z = inst.Transform:GetWorldPosition()
    if IsAnyPlayerInRange(x, y, z, Config.VISIT_RADIUS, true) then
        M.MarkVisited(inst)
    end
end

function M.UpdateFlowerVisuals(inst)
    if inst:HasTag("burnt") or inst.prefab == "wlom_tree_sapling" then
        return
    end

    local is_summer_sun = TheWorld.state.issummer and not TheWorld:HasTag("cave")
    if is_summer_sun then
        inst.AnimState:HideSymbol("flower")
        inst.AnimState:SetSymbolLightOverride("flower", 0)
        return
    end

    inst.AnimState:ShowSymbol("flower")

    local h = M.GetHappiness(inst) / Config.HAPPINESS_MAX
    local r = 0.72 + 0.28 * h
    local g = 0.72 + 0.28 * h
    local b = 0.78 + 0.22 * h
    inst.AnimState:SetSymbolMultColour("flower", r, g, b, 1)

    if h >= 1.0 then
        inst.AnimState:SetSymbolLightOverride("flower", 0.45)
    elseif h >= 0.75 then
        inst.AnimState:SetSymbolLightOverride("flower", 0.12)
    else
        inst.AnimState:SetSymbolLightOverride("flower", 0)
    end
end

function M.UpdateFruitVisuals(inst, force_visible)
    if inst:HasTag("burnt") or inst.prefab == "wlom_tree_sapling" then
        return
    end

    local has_fruit
    if force_visible ~= nil then
        has_fruit = force_visible
    else
        has_fruit = inst.components.pickable ~= nil and inst.components.pickable:CanBePicked()
    end

    if not has_fruit and inst._fruit_fx_task ~= nil then
        inst._fruit_fx_task:Cancel()
        inst._fruit_fx_task = nil
    end

    if has_fruit then
        inst.AnimState:ShowSymbol("fruit")
        inst.AnimState:SetSymbolMultColour("fruit", 1, 1, 1, 1)
        inst.AnimState:SetSymbolLightOverride("fruit", 0.25)
    else
        inst.AnimState:HideSymbol("fruit")
        inst.AnimState:SetSymbolLightOverride("fruit", 0)
    end
end

function M.PlayFruitSpawnFX(inst)
    if inst:HasTag("burnt") or not inst:IsValid() then
        return
    end

    if inst._fruit_fx_task ~= nil then
        inst._fruit_fx_task:Cancel()
        inst._fruit_fx_task = nil
    end

    inst.AnimState:ShowSymbol("fruit")
    inst.AnimState:SetSymbolMultColour("fruit", 1, 1, 1, 0)
    inst.SoundEmitter:PlaySound("dontstarve/wilson/pickup_plants")

    local x, y, z = inst.Transform:GetWorldPosition()
    M.SpawnDarkPuff(Vector3(x, y + 2.5, z))

    local step = 0
    local total_steps = 8 -- ~0.4 s de fade-in con destello
    inst._fruit_fx_task = inst:DoPeriodicTask(0.05, function(target)
        step = step + 1
        local t = math.min(1, step / total_steps)
        target.AnimState:SetSymbolMultColour("fruit", 1, 1, 1, t)
        target.AnimState:SetSymbolLightOverride("fruit", 0.25 + 0.55 * (1 - t))

        if step >= total_steps then
            target._fruit_fx_task:Cancel()
            target._fruit_fx_task = nil
            M.UpdateFruitVisuals(target)
        end
    end)
end

function M.GetDarknessShelterRadius(inst)
    if inst:HasTag("burnt") or inst.prefab == "wlom_tree_sapling" then
        return 0
    end
    return M.GetStageData(inst).darkness_shelter_radius
end

function M.UpdateTreeLight(inst)
    if inst.Light == nil then
        return
    end
    local should_light = not inst:HasTag("burnt") and (TheWorld.state.isnight or TheWorld:HasTag("cave"))
    if should_light then
        local stage = M.GetStageData(inst)
        inst.Light:SetRadius(stage.light_radius)
        inst.Light:SetIntensity(stage.light_intensity)
    end
    inst.Light:Enable(should_light)
end

function M.TryConsumeNearbyGem(inst)
    if (inst._happiness_base or 0) >= Config.HAPPINESS_MAX then
        return false
    end
    if inst.components.timer ~= nil and inst.components.timer:TimerExists("gem_cd") then
        return false
    end

    local x, y, z = inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, Config.GEM_EAT_RADIUS, nil, { "INLIMBO", "FX" })
    for _, ent in ipairs(ents) do
        if ent.prefab == "purplegem"
            and ent:IsValid()
            and ent.components.inventoryitem ~= nil
            and not ent.components.inventoryitem:IsHeld()
        then
            M.SpawnDarkPuff(ent:GetPosition())
            if ent.components.stackable ~= nil and ent.components.stackable:IsStack() then
                ent.components.stackable:Get():Remove()
            else
                ent:Remove()
            end

            inst._happiness_base = math.min(Config.HAPPINESS_MAX, (inst._happiness_base or 0) + Config.HAPPINESS_PURPLEGEM)
            M.MarkVisited(inst)
            if inst.components.timer ~= nil then
                inst.components.timer:StartTimer("gem_cd", Config.GEM_COOLDOWN)
            end
            inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
            return true
        end
    end
    return false
end

function M.TryPurifyNearbyFuel(inst)
    if inst:HasTag("burnt") or inst.components.timer == nil then
        return false
    end
    if inst.components.timer:TimerExists("purify_fuel") then
        return false
    end

    local x, y, z = inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, Config.FUEL_PURIFY_RADIUS, nil, { "INLIMBO", "FX" })
    for _, ent in ipairs(ents) do
        if ent.prefab == "nightmarefuel"
            and ent:IsValid()
            and ent.components.inventoryitem ~= nil
            and not ent.components.inventoryitem:IsHeld()
        then
            M.SpawnDarkPuff(ent:GetPosition())
            if ent.components.stackable ~= nil and ent.components.stackable:IsStack() then
                ent.components.stackable:Get():Remove()
            else
                ent:Remove()
            end

            inst.components.timer:StartTimer("purify_fuel", Config.FUEL_PURIFY_TIME)
            inst.SoundEmitter:PlaySound("dontstarve/common/nightmareAddFuel")
            return true
        end
    end

    return false
end

function M.OnPurifyTimerDone(inst, data)
    if data == nil or data.name ~= "purify_fuel" then
        return
    end
    if inst:HasTag("burnt") or not inst:IsValid() then
        return
    end

    local x, y, z = inst.Transform:GetWorldPosition()
    local count = Config.FUEL_PURIFY_COUNT or 1

    for _ = 1, count do
        local dist = Config.DARKNESS_SPAWN_MIN_DIST
            + math.random() * (Config.DARKNESS_SPAWN_MAX_DIST - Config.DARKNESS_SPAWN_MIN_DIST)
        local offset = FindWalkableOffset(Vector3(x, y, z), math.random() * TWOPI, dist, 8, true, false)

        local sx = offset ~= nil and (x + offset.x) or x
        local sz = offset ~= nil and (z + offset.z) or z

        local dark = SpawnPrefab("wlom_darkness")
        if dark ~= nil then
            dark.Transform:SetPosition(sx, 0, sz)
            M.SpawnDarkPuff(Vector3(sx, 0, sz))
        end
    end

    inst.SoundEmitter:PlaySound("dontstarve/common/nightmareAddFuel")
end

function M.OnNewDay(inst)
    if inst:HasTag("burnt") or not inst:IsValid() then
        return
    end

    if inst._visited_today then
        inst._visited_today = false
        inst._neglect_days = 0
    else
        inst._neglect_days = math.min(Config.DECAY_MAX_MULT, (inst._neglect_days or 0) + 1)
        local loss = Config.DECAY_BASE * inst._neglect_days
        inst._happiness_base = math.max(0, (inst._happiness_base or 0) - loss)
    end

    M.UpdateFlowerVisuals(inst)
end

function M.SetupTrader(inst, on_accept_extra)
    inst:AddComponent("trader")
    inst.components.trader:SetAcceptTest(function(target, item)
        if target:HasTag("burnt") or item.prefab ~= "wlom_darkness" then
            return false
        end
        if (target._happiness_base or 0) >= Config.HAPPINESS_MAX then
            return false
        end
        if target.components.timer ~= nil and target.components.timer:TimerExists("darkness_cd") then
            return false
        end
        return true
    end)
    inst.components.trader.onaccept = function(target, giver, item)
        target._happiness_base = math.min(Config.HAPPINESS_MAX, (target._happiness_base or 0) + Config.HAPPINESS_DARKNESS)
        M.MarkVisited(target)
        if target.components.timer ~= nil then
            target.components.timer:StartTimer("darkness_cd", Config.DARKNESS_COOLDOWN)
        end
        M.SpawnDarkPuff(target:GetPosition())
        target.SoundEmitter:PlaySound("dontstarve/common/nightmareAddFuel")
        if on_accept_extra ~= nil then
            on_accept_extra(target)
        end
    end
end

function M.TrySpawnDarkness(inst)
    if inst:HasTag("burnt") or inst.components.timer == nil then
        return
    end
    if TheWorld.state.issummer and not TheWorld:HasTag("cave") then
        return
    end
    if inst.components.timer:TimerExists("darkness_spawn_cd") then
        return
    end

    local stage = M.GetStageData(inst)
    local x, y, z = inst.Transform:GetWorldPosition()
    local nearby = TheSim:FindEntities(x, y, z, stage.darkness_shelter_radius, nil, { "INLIMBO", "FX" })
    local count = 0
    for _, ent in ipairs(nearby) do
        if ent.prefab == "wlom_darkness" and ent:IsValid() then
            count = count + (ent.components.stackable ~= nil and ent.components.stackable:StackSize() or 1)
        end
    end

    if count < stage.darkness_max_nearby then
        local dist = Config.DARKNESS_SPAWN_MIN_DIST + math.random() * (Config.DARKNESS_SPAWN_MAX_DIST - Config.DARKNESS_SPAWN_MIN_DIST)
        local offset = FindWalkableOffset(Vector3(x, y, z), math.random() * TWOPI, dist, 8, true, false)
        if offset ~= nil then
            local dark = SpawnPrefab("wlom_darkness")
            if dark ~= nil then
                local sx, sz = x + offset.x, z + offset.z
                dark.Transform:SetPosition(sx, 0, sz)
                M.SpawnDarkPuff(Vector3(sx, 0, sz))
            end
        end
    end

    inst.components.timer:StartTimer("darkness_spawn_cd", stage.darkness_spawn_cd)
end

local function IsSpotFreeForPlant(x, z)
    local blockers = TheSim:FindEntities(x, 0, z, 1.6, nil, { "FX", "NOCLICK", "DECOR", "INLIMBO" })
    return #blockers == 0
end

function M.TrySpawnGardenLife(inst)
    if inst:HasTag("burnt") or inst.components.timer == nil then
        return
    end
    if TheWorld.state.issummer and not TheWorld:HasTag("cave") then
        return
    end
    if inst.components.timer:TimerExists("garden_spawn_cd") then
        return
    end

    local stage = M.GetStageData(inst)
    local radius = stage.garden_radius
    local caps = stage.garden_caps

    local x, y, z = inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, radius, nil, { "INLIMBO", "FX" })

    local counts = { fireflies = 0, mushroom = 0, berry = 0 }
    for _, ent in ipairs(ents) do
        if ent:IsValid() then
            if ent.prefab == "fireflies" then
                counts.fireflies = counts.fireflies + 1
            elseif ent.prefab == "red_mushroom" or ent.prefab == "green_mushroom" or ent.prefab == "blue_mushroom" then
                counts.mushroom = counts.mushroom + 1
            elseif ent.prefab == "berrybush_juicy" then
                counts.berry = counts.berry + 1
            end
        end
    end

    local available = {}
    if counts.fireflies < caps.fireflies then table.insert(available, "fireflies") end
    if counts.mushroom  < caps.mushroom  then table.insert(available, "mushroom")  end
    if counts.berry     < caps.berry     then table.insert(available, "berry")     end

    if #available > 0 then
        local choice = available[math.random(#available)]
        local prefab = (choice == "fireflies" and "fireflies")
            or (choice == "berry" and "berrybush_juicy")
            or Config.MUSHROOM_PREFABS[math.random(#Config.MUSHROOM_PREFABS)]

        local dist = Config.GARDEN_SPAWN_MIN_DIST + math.random() * (radius - Config.GARDEN_SPAWN_MIN_DIST)
        local offset = FindWalkableOffset(Vector3(x, y, z), math.random() * TWOPI, dist, 12, true, false)
        if offset ~= nil then
            local sx, sz = x + offset.x, z + offset.z
            if choice == "fireflies" or IsSpotFreeForPlant(sx, sz) then
                local spawned = SpawnPrefab(prefab)
                if spawned ~= nil then
                    spawned.Transform:SetPosition(sx, 0, sz)
                    M.SpawnDarkPuff(Vector3(sx, 0, sz))
                end
            end
        end
    end

    inst.components.timer:StartTimer("garden_spawn_cd", stage.garden_spawn_cd)
end

function M.TrySpawnFlower(inst)
    if inst:HasTag("burnt") or inst.components.timer == nil then
        return
    end
    if TheWorld.state.issummer and not TheWorld:HasTag("cave") then
        return
    end
    if inst.components.timer:TimerExists("flower_spawn_cd") then
        return
    end

    local stage = M.GetStageData(inst)
    local max_flowers = stage.flower_max or 0
    if max_flowers <= 0 then
        return
    end

    local radius = stage.garden_radius
    local x, y, z = inst.Transform:GetWorldPosition()
    local existing = TheSim:FindEntities(x, y, z, radius, { "wlom_flower" }, { "INLIMBO", "FX" })

    if #existing < max_flowers then
        local dist = Config.GARDEN_SPAWN_MIN_DIST + math.random() * (radius - Config.GARDEN_SPAWN_MIN_DIST)
        local offset = FindWalkableOffset(Vector3(x, y, z), math.random() * TWOPI, dist, 12, true, false)
        if offset ~= nil then
            local sx, sz = x + offset.x, z + offset.z
            if IsSpotFreeForPlant(sx, sz) then
                local flower = SpawnPrefab("wlom_flower")
                if flower ~= nil then
                    flower.Transform:SetPosition(sx, 0, sz)
                    M.SpawnDarkPuff(Vector3(sx, 0, sz))
                end
            end
        end
    end

    inst.components.timer:StartTimer("flower_spawn_cd", stage.flower_spawn_cd)
end

function M.IsTooCloseToHumongous(inst)
    if TheWorld._wlom_humongous_trees == nil then
        return false
    end

    local min_dist = Config.HUMONGOUS_MIN_DISTANCE or 200
    local min_dist_sq = min_dist * min_dist
    local x, _, z = inst.Transform:GetWorldPosition()

    for tree in pairs(TheWorld._wlom_humongous_trees) do
        if not tree:IsValid() then
            TheWorld._wlom_humongous_trees[tree] = nil
        elseif tree ~= inst and not tree:HasTag("burnt") then
            local tx, _, tz = tree.Transform:GetWorldPosition()
            local dx, dz = tx - x, tz - z
            if (dx * dx + dz * dz) < min_dist_sq then
                return true
            end
        end
    end
    return false
end

function M.CanEvolveToHumongous(inst)
    if M.IsTooCloseToHumongous(inst) then
        return false
    end
    if not Config.HUMONGOUS_REQUIREMENT_ENABLED then
        return true
    end

    return inst._humongous_unlocked == true
end

function M.UnlockHumongousEvolution(inst)
    if inst:HasTag("burnt") or not inst:IsValid() or M.IsTooCloseToHumongous(inst) then
        return false
    end

    inst._humongous_unlocked = true
    M.SpawnDarkPuff(inst:GetPosition())

    if inst.CheckTreeGrowth ~= nil then
        inst:CheckTreeGrowth()
    end
    return true
end

function M.InspectTree(inst, viewer)
    if viewer == nil or viewer.prefab ~= "wlom" then
        return nil
    end
    if inst:HasTag("burnt") then
        return "BURNT"
    end
    if inst._ritual_active then
        return "RITUAL_ACTIVE"
    end
    if inst.prefab ~= "wlom_tree_sapling" and TheWorld.state.issummer and not TheWorld:HasTag("cave") then
        return "SUMMER"
    end

    -- Estados de evolución a gigante (solo en fase tall)
    if inst.size == "tall" and Config.HUMONGOUS_REQUIREMENT_ENABLED then
        local stage = M.GetStageData(inst)
        local is_mature = (inst._night_progress or 0) >= (stage.night_time or 0)
        local is_happy = M.GetHappiness(inst) >= Config.HAPPINESS_MAX

        if is_mature and is_happy and M.IsTooCloseToHumongous(inst) then
            return "TOO_CLOSE_GIANT"
        end
        if (inst._ritual_progress or 0) > 0 then
            return "RITUAL_PROGRESS"
        end
        if is_mature and is_happy then
            return "RITUAL_READY"
        end
    end

    local h = M.GetHappiness(inst)
    if h >= Config.HAPPINESS_MAX then
        return "HAPPY"
    elseif not inst._space_clear then
        return "CROWDED"
    elseif h >= 40 then
        return "NEUTRAL"
    end
    return "SAD"
end

function M.OnDestroyBurnt(inst, worker)
    inst:RemoveComponent("workable")

    inst.SoundEmitter:PlaySound("dontstarve/forest/treeCrumble")
    if not (worker ~= nil and worker:HasTag("playerghost")) then
        inst.SoundEmitter:PlaySound("dontstarve/wilson/use_axe_tree")
    end

    RemovePhysicsColliders(inst)

    local fx = SpawnPrefab("collapse_small")
    if fx ~= nil then
        fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
    end

    inst.components.lootdropper:DropLoot()
    inst:Remove()
end

return M