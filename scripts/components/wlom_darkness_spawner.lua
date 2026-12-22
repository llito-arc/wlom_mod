local WlomDarknessSpawner = Class(function(self, inst)
    self.inst = inst
    self.task = nil

    self.check_interval = TUNING.WLOM_DARKNESS_SPAWN_INTERVAL or 15
    self.max_light      = TUNING.WLOM_DARKNESS_MAX_LIGHT or 0.45
    self.min_chance     = TUNING.WLOM_DARKNESS_MIN_CHANCE or 0.05 -- Borde de luz
    self.max_chance     = TUNING.WLOM_DARKNESS_MAX_CHANCE or 0.35 -- Oscuridad total
    self.min_radius     = 2.0
    self.max_radius     = 7.0
    self.max_nearby     = TUNING.WLOM_DARKNESS_MAX_NEARBY or 5
    self.nearby_radius  = 16
end)

function WlomDarknessSpawner:FindDarkSpawnPoint()
    local px, _, pz = self.inst.Transform:GetWorldPosition()

    -- Hace hasta 5 intentos para encontrar suelo válido y suficientemente oscuro
    for _ = 1, 5 do
        local angle = math.random() * TWOPI
        local dist  = self.min_radius + math.random() * (self.max_radius - self.min_radius)
        local tx    = px + math.cos(angle) * dist
        local tz    = pz + math.sin(angle) * dist

        if TheWorld.Map:IsPassableAtPoint(tx, 0, tz) then
            local light = TheSim:GetLightAtPoint(tx, 0, tz)
            if light < self.max_light then
                return tx, tz, light
            end
        end
    end

    return nil
end

function WlomDarknessSpawner:TrySpawn()
    if not self.inst:IsValid() or self.inst:HasTag("playerghost") then
        return
    end

    local px, py, pz = self.inst.Transform:GetWorldPosition()
    local nearby = TheSim:FindEntities(px, py, pz, self.nearby_radius, { "wlom_darkness" })
    if #nearby >= self.max_nearby then
        return
    end

    local tx, tz, light = self:FindDarkSpawnPoint()
    if tx == nil then
        return
    end

    -- 0 en el límite de luz, 1 en oscuridad total
    local darkness = math.clamp(1 - (light / self.max_light), 0, 1)
    local chance = self.min_chance + (self.max_chance - self.min_chance) * darkness

    if math.random() < chance then
        local drop = SpawnPrefab("wlom_darkness")
        if drop ~= nil then
            drop.Transform:SetPosition(tx, 0, tz)
        end
    end
end

function WlomDarknessSpawner:Start()
    if self.task == nil then
        self.task = self.inst:DoPeriodicTask(self.check_interval, function()
            self:TrySpawn()
        end)
    end
end

function WlomDarknessSpawner:Stop()
    if self.task ~= nil then
        self.task:Cancel()
        self.task = nil
    end
end

function WlomDarknessSpawner:OnRemoveFromEntity()
    self:Stop()
end

return WlomDarknessSpawner