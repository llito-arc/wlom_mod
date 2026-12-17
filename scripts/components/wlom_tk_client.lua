local function Lerp(a, b, t)
    return a + (b - a) * t
end

local function GetClientTargetMode(target)
    if target:HasTag("epic") then
        return "boss"
    end
    if target.replica.inventoryitem ~= nil then
        return target:HasTag("heavy") and "heavy" or "item"
    end
    if TUNING.WLOM_MOVABLE_STRUCTURES ~= nil and TUNING.WLOM_MOVABLE_STRUCTURES[target.prefab] then
        return "structure"
    end
    return "mob"
end

local WlomTkClient = Class(function(self, inst)
    self.inst = inst
    self.rpc_timer = 0
    self.last_sent_x = nil
    self.last_sent_z = nil
end)

function WlomTkClient:Refresh()
    if self.inst ~= ThePlayer then
        return
    end

    local active = self.inst._net_telekinesis ~= nil and self.inst._net_telekinesis:value()

    if active then
        self.rpc_timer = 0
        self.last_sent_x = nil
        self.last_sent_z = nil
        self.inst:StartWallUpdatingComponent(self)
    else
        self:Stop()
    end
end

function WlomTkClient:Stop()
    self.inst:StopWallUpdatingComponent(self)
end

function WlomTkClient:OnWallUpdate(dt)
    if self.inst ~= ThePlayer or not self.inst:IsValid() then
        self:Stop()
        return
    end

    if self.inst._net_telekinesis == nil or not self.inst._net_telekinesis:value() then
        self:Stop()
        return
    end

    local pos = TheInput:GetWorldPosition()
    if pos == nil then
        return
    end

    -- 1. Enviar cursor al servidor a 30Hz
    self.rpc_timer = self.rpc_timer + dt
    if self.rpc_timer >= FRAMES then
        self.rpc_timer = 0
        local moved = self.last_sent_x == nil
            or math.abs(pos.x - self.last_sent_x) > 0.03
            or math.abs(pos.z - self.last_sent_z) > 0.03

        if moved then
            self.last_sent_x = pos.x
            self.last_sent_z = pos.z
            SendModRPCToServer(GetModRPC("wlom", "tk_cursor"), pos.x, pos.z)
        end
    end

    -- 2. In-betweens visuales según categoría (excepto jefes)
    local target = self.inst._net_tk_target ~= nil and self.inst._net_tk_target:value() or nil
    if target == nil or not target:IsValid() or target:IsInLimbo() then
        return
    end

    local mode = GetClientTargetMode(target)
    if mode == "boss" then
        return
    end

    local cfg = TUNING.WLOM_TK_MODES[mode]
    local px, py, pz = self.inst.Transform:GetWorldPosition()
    local tx, ty, tz = target.Transform:GetWorldPosition()

    local dx = pos.x - px
    local dz = pos.z - pz
    local d = math.sqrt(dx * dx + dz * dz)
    local dest_x, dest_z = pos.x, pos.z

    if d > cfg.drag_range then
        local scale = cfg.drag_range / d
        dest_x = px + dx * scale
        dest_z = pz + dz * scale
    end

    local alpha = 1 - math.exp(-cfg.lerp_speed * math.min(dt, 0.1))
    local next_x = Lerp(tx, dest_x, alpha)
    local next_z = Lerp(tz, dest_z, alpha)

    if TheWorld.Map:IsPassableAtPoint(next_x, 0, next_z) then
        target.Transform:SetPosition(next_x, cfg.hover_y, next_z)
    end
end

WlomTkClient.OnRemoveFromEntity = WlomTkClient.Stop

return WlomTkClient