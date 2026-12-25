local Widget = require "widgets/widget"
local UIAnim = require "widgets/uianim"
local Image = require "widgets/image"
local Text = require "widgets/text"

local POS_STORAGE_KEY = "wlom_power_ring_pos_v2"

local RADIUS = 66
local BADGE_SCALE = 0.54
local HOVER_SCALE = 0.64
local CENTER_SCALE = 0.50
local DRAG_MARGIN = 85

local DEFAULT_RATIO_X = 0.14
local DEFAULT_RATIO_Y = 0.34

local COLOR_TEXT_MAIN  = { 0.92, 0.85, 1.0, 1 }

local COLOR_ACTIVE_ON  = { 0.65, 0.25, 0.95 }    -- Poder activo seleccionado
local COLOR_ACTIVE_OFF = { 0.24, 0.20, 0.32 }    -- Poder activo sin seleccionar
local COLOR_DRIFT_ON   = { 0.25, 0.82, 0.55 }    -- Deriva encendida
local COLOR_DRIFT_OFF  = { 0.45, 0.20, 0.26 }    -- Deriva apagada
local COLOR_CENTER     = { 0.16, 0.14, 0.22, 1 } -- Botón central de arrastre
local COLOR_ACTION     = { 0.42, 0.16, 0.52 } -- Botón de acción directa (Exorcización)

local function GetVisualScale()
    local sw, sh = TheSim:GetScreenSize()
    local prop = math.min((sw or 1280) / 1280, (sh or 720) / 720)
    local hud = (TheFrontEnd ~= nil and TheFrontEnd.GetHUDScale ~= nil) and TheFrontEnd:GetHUDScale() or 1
    return math.max(0.5, prop * hud)
end

--------------------------------------------------------------------------
-- BOTÓN CIRCULAR DE HABILIDAD / TOGGLE
--------------------------------------------------------------------------
local WlomBadgeButton = Class(Widget, function(self, data, on_click, on_hover)
    Widget._ctor(self, data.id)

    self.data = data
    self.onclick = on_click
    self.onhover = on_hover

    self.anim_root = self:AddChild(Widget("anim_root"))
    self.anim_root:SetScale(BADGE_SCALE, BADGE_SCALE, BADGE_SCALE)

    self.backing = self.anim_root:AddChild(UIAnim())
    self.backing:GetAnimState():SetBank("status_meter")
    self.backing:GetAnimState():SetBuild("status_meter")
    self.backing:GetAnimState():PlayAnimation("bg")

    self.circleframe = self.anim_root:AddChild(UIAnim())
    self.circleframe:GetAnimState():SetBank("status_meter")
    self.circleframe:GetAnimState():SetBuild("status_meter")
    self.circleframe:GetAnimState():PlayAnimation("frame")
    self.circleframe:GetAnimState():SetPercent("frame", 0)

    local atlas = data.atlas or GetInventoryItemAtlas(data.icon) or "images/inventoryimages.xml"
    self.icon = self.anim_root:AddChild(Image(atlas, data.icon))
    self.icon:SetScale(0.55, 0.55, 0.55)

    self.cd_text = self.anim_root:AddChild(Text(NUMBERFONT, 44, ""))
    self.cd_text:SetPosition(0, 2, 0)
    self.cd_text:SetColour(0.95, 0.90, 1.0, 1)
    self.cd_text:Hide()

    self._cooldown = 0
    self._empowered = false

    self:SetClickable(true)
end)

function WlomBadgeButton:OnGainFocus()
    WlomBadgeButton._base.OnGainFocus(self)
    self.anim_root:SetScale(HOVER_SCALE, HOVER_SCALE, HOVER_SCALE)
    if self.onhover ~= nil then
        self.onhover(true, self)
    end
end

function WlomBadgeButton:OnLoseFocus()
    WlomBadgeButton._base.OnLoseFocus(self)
    self.anim_root:SetScale(BADGE_SCALE, BADGE_SCALE, BADGE_SCALE)
    if self.onhover ~= nil then
        self.onhover(false, nil)
    end
end

function WlomBadgeButton:OnControl(control, down)
    if WlomBadgeButton._base.OnControl(self, control, down) then
        return true
    end

    if control == CONTROL_ACCEPT then
        if not down then
            TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/click_move")
            if self.onclick ~= nil then
                self.onclick()
            end
        end
        return true
    end
end

function WlomBadgeButton:SetBadgeColor(r, g, b)
    if self._cooldown > 0 then
        self.backing:GetAnimState():SetMultColour(r * 0.45, g * 0.45, b * 0.45, 1)
    else
        self.backing:GetAnimState():SetMultColour(r, g, b, 1)
    end
end

function WlomBadgeButton:SetCooldown(secs)
    secs = secs or 0
    if self._cooldown == secs then
        return false
    end
    self._cooldown = secs
    if secs > 0 then
        self.cd_text:SetString(tostring(secs))
        self.cd_text:Show()
        self.icon:SetTint(0.38, 0.38, 0.44, 0.65)
    else
        self.cd_text:Hide()
        self.icon:SetTint(1, 1, 1, 1)
    end
    return true
end

function WlomBadgeButton:SetEmpowered(empowered)
    empowered = empowered == true
    if self._empowered == empowered then
        return
    end
    self._empowered = empowered
    if empowered then
        self.circleframe:GetAnimState():SetMultColour(0.95, 0.72, 1.0, 1)
        self.circleframe:GetAnimState():SetAddColour(0.28, 0.10, 0.40, 0)
    else
        self.circleframe:GetAnimState():SetMultColour(1, 1, 1, 1)
        self.circleframe:GetAnimState():SetAddColour(0, 0, 0, 0)
    end
end

--------------------------------------------------------------------------
-- SÍMBOLO CENTRAL PARA ARRASTRAR EL ANILLO
--------------------------------------------------------------------------
local WlomDragHandle = Class(Widget, function(self, on_drag_start, on_drag_stop, on_hover)
    Widget._ctor(self, "WlomDragHandle")

    self.on_drag_start = on_drag_start
    self.on_drag_stop = on_drag_stop
    self.onhover = on_hover

    self.anim_root = self:AddChild(Widget("anim_root"))
    self.anim_root:SetScale(CENTER_SCALE, CENTER_SCALE, CENTER_SCALE)

    self.backing = self.anim_root:AddChild(UIAnim())
    self.backing:GetAnimState():SetBank("status_meter")
    self.backing:GetAnimState():SetBuild("status_meter")
    self.backing:GetAnimState():PlayAnimation("bg")
    self.backing:GetAnimState():SetMultColour(unpack(COLOR_CENTER))

    self.circleframe = self.anim_root:AddChild(UIAnim())
    self.circleframe:GetAnimState():SetBank("status_meter")
    self.circleframe:GetAnimState():SetBuild("status_meter")
    self.circleframe:GetAnimState():PlayAnimation("frame")
    self.circleframe:GetAnimState():SetPercent("frame", 0)

    -- Icono placeholder central
    local icon_name = "compass.tex"
    local atlas = GetInventoryItemAtlas(icon_name) or "images/inventoryimages.xml"
    self.icon = self.anim_root:AddChild(Image(atlas, icon_name))
    self.icon:SetScale(0.48, 0.48, 0.48)

    self:SetClickable(true)
end)

function WlomDragHandle:OnGainFocus()
    WlomDragHandle._base.OnGainFocus(self)
    self.anim_root:SetScale(CENTER_SCALE * 1.12, CENTER_SCALE * 1.12, CENTER_SCALE * 1.12)
    if self.onhover ~= nil then
        self.onhover(true, "Drag Menu")
    end
end

function WlomDragHandle:OnLoseFocus()
    WlomDragHandle._base.OnLoseFocus(self)
    self.anim_root:SetScale(CENTER_SCALE, CENTER_SCALE, CENTER_SCALE)
    if self.onhover ~= nil then
        self.onhover(false, "")
    end
end

function WlomDragHandle:OnControl(control, down)
    if WlomDragHandle._base.OnControl(self, control, down) then
        return true
    end

    if control == CONTROL_ACCEPT then
        if down then
            if self.on_drag_start ~= nil then
                self.on_drag_start()
            end
        else
            if self.on_drag_stop ~= nil then
                self.on_drag_stop()
            end
        end
        return true
    end
end

--------------------------------------------------------------------------
-- WIDGET PRINCIPAL DEL ANILLO PERSISTENTE DE WLOM
--------------------------------------------------------------------------
local WlomRadialMenu = Class(Widget, function(self, owner)
    Widget._ctor(self, "WlomRadialMenu")
    self.owner = owner

    self.dragging = false
    self._move_handler = nil
    self._mouse_up_handler = nil
    self._drag_offset_x = 0
    self._drag_offset_y = 0
    self._ui_scale = GetVisualScale()

    self.active_power = (owner ~= nil and owner._net_active_power ~= nil and owner._net_active_power:value()) or 0
    self.drift_active = (owner ~= nil and owner._net_drift_active ~= nil and owner._net_drift_active:value()) or false

    -- Posicionamiento 1:1 en píxeles de pantalla (coincide exacto con GetScreenPosition)
    self:SetHAnchor(ANCHOR_LEFT)
    self:SetVAnchor(ANCHOR_BOTTOM)
    self:SetScaleMode(SCALEMODE_NONE)

    self.root = self:AddChild(Widget("root"))
    self.root:SetScale(self._ui_scale, self._ui_scale, self._ui_scale)

    local sw, sh = TheSim:GetScreenSize()
    local def_x, def_y = self:ClampToScreen((sw or 1280) * DEFAULT_RATIO_X, (sh or 720) * DEFAULT_RATIO_Y)
    self:SetPosition(def_x, def_y, 0)

    -- Etiqueta discreta debajo del anillo (solo visible al hacer hover)
    self.hover_text = self.root:AddChild(Text(UIFONT, 24, ""))
    self.hover_text:SetPosition(0, -(RADIUS + 34), 0)
    self.hover_text:SetColour(unpack(COLOR_TEXT_MAIN))
    self.hover_text:Hide()

    self._hovered_btn = nil
    self._empowered = false

    local function UpdateHoverLabel()
        if self.dragging or self._hovered_btn == nil then
            self.hover_text:Hide()
            return
        end

        if type(self._hovered_btn) == "string" then
            self.hover_text:SetString(self._hovered_btn)
            self.hover_text:Show()
            return
        end

        local btn = self._hovered_btn
        local label = btn.data.name
        if btn._cooldown > 0 then
            label = string.format("%s (%ds)", label, btn._cooldown)
        elseif self._empowered then
            label = label .. " (Empowered)"
        end
        self.hover_text:SetString(label)
        self.hover_text:Show()
    end

    self._update_hover_label = UpdateHoverLabel

    local function OnButtonHover(is_hovering, target)
        if not self.dragging and is_hovering and target ~= nil then
            self._hovered_btn = target
            UpdateHoverLabel()
        else
            self._hovered_btn = nil
            self.hover_text:Hide()
        end
    end

    -- Botón central para arrastrar
    self.drag_handle = self.root:AddChild(WlomDragHandle(
        function()
            self:StartDrag()
        end,
        function()
            self:StopDrag()
        end,
        OnButtonHover
    ))
    self.drag_handle:SetPosition(0, 0, 0)

    local POWERS = TUNING.WLOM_POWERS or {
        NONE = 0,
        TELEKINESIS = 1,
        SHIELD = 2,
        SLOW = 3,
        MENTAL = 4,
        PACIFY = 5,
    }

    local buttons_data = {
        { id = "telekinesis", power_id = POWERS.TELEKINESIS, name = "Telekinesis",   icon = "purplegem.tex",     type = "mode" },
        { id = "shield",      power_id = POWERS.SHIELD,      name = "Shadow Shield", icon = "ruinshat.tex",      type = "mode",   cd_net = "_net_cd_shield" },
        { id = "slow",        power_id = POWERS.SLOW,        name = "Slow",          icon = "bluegem.tex",       type = "mode",   cd_net = "_net_cd_slow" },
        { id = "mental",      power_id = POWERS.MENTAL,      name = "Mental Attack", icon = "nightmarefuel.tex", type = "mode",   cd_net = "_net_cd_mental" },
        { id = "pacify",      power_id = POWERS.PACIFY,      name = "Pacify",        icon = "panflute.tex",      type = "mode",   cd_net = "_net_cd_pacify" },
        { id = "exorcism",    name = "Exorcism",                                      icon = "purpleamulet.tex",  type = "action", cd_net = "_net_cd_exorcism" },
        { id = "drift",       name = "Drift",                                         icon = "orangegem.tex",     type = "toggle" },
    }

    self.buttons = {}
    local num_buttons = #buttons_data
    local angle_step = (2 * math.pi) / num_buttons

    for i, data in ipairs(buttons_data) do
        local angle = (i - 1) * angle_step - (math.pi / 2)
        local x = math.cos(angle) * RADIUS
        local y = -math.sin(angle) * RADIUS

        local btn = self.root:AddChild(WlomBadgeButton(
            data,
            function()
                if self.owner == nil or not self.owner:IsValid() or self.owner:HasTag("playerghost") then
                    return
                end

                if data.type == "mode" then
                    local next_power = (self.active_power == data.power_id) and POWERS.NONE or data.power_id
                    self.active_power = next_power
                    self:UpdateAllBadgeColors()
                    SendModRPCToServer(GetModRPC("wlom", "set_power"), next_power)

                elseif data.type == "toggle" and data.id == "drift" then
                    local next_drift = not self.drift_active
                    self.drift_active = next_drift
                    self:UpdateAllBadgeColors()
                    SendModRPCToServer(GetModRPC("wlom", "toggle_drift"), next_drift and 1 or 0)
                elseif data.type == "action" and data.id == "exorcism" then
                    SendModRPCToServer(GetModRPC("wlom", "exorcism_cast"))
                end
            end,
            OnButtonHover
        ))

        btn:SetPosition(x, y, 0)
        table.insert(self.buttons, btn)
    end

    self._on_power_dirty = function()
        if self.owner ~= nil and self.owner:IsValid() then
            if self.owner._net_active_power ~= nil then
                self.active_power = self.owner._net_active_power:value()
            end
            if self.owner._net_drift_active ~= nil then
                self.drift_active = self.owner._net_drift_active:value()
            end
            self:UpdateAllBadgeColors()
        end
    end

    if self.owner ~= nil then
        self.owner:ListenForEvent("wlom_powerdirty", self._on_power_dirty)
    end

    self._status_task = self.inst:DoPeriodicTask(0.2, function()
        self:UpdatePowerStatus()
    end)

    self:UpdateAllBadgeColors()
    self:UpdatePowerStatus()
    self:LoadSavedPosition()
end)

function WlomRadialMenu:IsEmpowered()
    if self.owner == nil or not self.owner:IsValid() or self.owner.replica == nil or self.owner.replica.inventory == nil then
        return false
    end
    local hand = self.owner.replica.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
    return hand ~= nil and hand.prefab == "telestaff"
end

function WlomRadialMenu:UpdatePowerStatus()
    if self.owner == nil or not self.owner:IsValid() then
        return
    end

    local empowered = self:IsEmpowered()
    local changed = (self._empowered ~= empowered)
    self._empowered = empowered

    if self.drag_handle ~= nil and self.drag_handle.circleframe ~= nil then
        if empowered then
            self.drag_handle.circleframe:GetAnimState():SetMultColour(0.95, 0.72, 1.0, 1)
            self.drag_handle.circleframe:GetAnimState():SetAddColour(0.28, 0.10, 0.40, 0)
        else
            self.drag_handle.circleframe:GetAnimState():SetMultColour(1, 1, 1, 1)
            self.drag_handle.circleframe:GetAnimState():SetAddColour(0, 0, 0, 0)
        end
    end

    local any_cd_changed = false
    for _, btn in ipairs(self.buttons) do
        btn:SetEmpowered(empowered)
        if btn.data.cd_net ~= nil then
            local netvar = self.owner[btn.data.cd_net]
            local secs = (netvar ~= nil and netvar:value()) or 0
            if btn:SetCooldown(secs) then
                any_cd_changed = true
            end
        end
    end

    if any_cd_changed then
        self:UpdateAllBadgeColors()
    end

    if (changed or any_cd_changed) and self._update_hover_label ~= nil then
        self._update_hover_label()
    end
end

function WlomRadialMenu:ClampToScreen(x, y)
    local sw, sh = TheSim:GetScreenSize()
    local margin = DRAG_MARGIN * self._ui_scale
    local max_x = math.max(margin, (sw or 1280) - margin)
    local max_y = math.max(margin, (sh or 720) - margin)
    return math.clamp(x, margin, max_x), math.clamp(y, margin, max_y)
end

function WlomRadialMenu:StartDrag()
    if self.dragging then
        return
    end

    local mouse = TheInput:GetScreenPosition()
    if mouse == nil then
        return
    end

    local wx, wy = self:GetPosition():Get()
    self._drag_offset_x = wx - mouse.x
    self._drag_offset_y = wy - mouse.y
    self.dragging = true
    self.hover_text:Hide()

    self._move_handler = TheInput:AddMoveHandler(function(x, y)
        if not self.dragging then
            return
        end
        local nx, ny = self:ClampToScreen(x + self._drag_offset_x, y + self._drag_offset_y)
        self:SetPosition(nx, ny, 0)
    end)

    self._mouse_up_handler = TheInput:AddMouseButtonHandler(function(button, down)
        if button == MOUSEBUTTON_LEFT and not down then
            self:StopDrag()
        end
    end)
end

function WlomRadialMenu:StopDrag()
    if not self.dragging then
        return
    end

    self.dragging = false

    if self._move_handler ~= nil then
        self._move_handler:Remove()
        self._move_handler = nil
    end

    if self._mouse_up_handler ~= nil then
        self._mouse_up_handler:Remove()
        self._mouse_up_handler = nil
    end

    local wx, wy = self:GetPosition():Get()
    self:SavePosition(wx, wy)
end

function WlomRadialMenu:SavePosition(x, y)
    local sw, sh = TheSim:GetScreenSize()
    if sw == nil or sh == nil or sw <= 0 or sh <= 0 then
        return
    end
    local rx = math.clamp(x / sw, 0, 1)
    local ry = math.clamp(y / sh, 0, 1)
    TheSim:SetPersistentString(POS_STORAGE_KEY, string.format("%.4f,%.4f", rx, ry), false)
end

function WlomRadialMenu:LoadSavedPosition()
    TheSim:GetPersistentString(POS_STORAGE_KEY, function(load_success, str)
        if load_success and type(str) == "string" and self.inst:IsValid() then
            local sx, sy = string.match(str, "^([%-%d%.]+),([%-%d%.]+)$")
            local rx, ry = tonumber(sx), tonumber(sy)
            if rx ~= nil and ry ~= nil then
                local sw, sh = TheSim:GetScreenSize()
                local x, y = self:ClampToScreen(rx * (sw or 1280), ry * (sh or 720))
                self:SetPosition(x, y, 0)
            end
        end
    end)
end

function WlomRadialMenu:UpdateAllBadgeColors()
    for _, btn in ipairs(self.buttons) do
        if btn.data.type == "mode" then
            if self.active_power == btn.data.power_id then
                btn:SetBadgeColor(unpack(COLOR_ACTIVE_ON))
            else
                btn:SetBadgeColor(unpack(COLOR_ACTIVE_OFF))
            end
        elseif btn.data.type == "toggle" and btn.data.id == "drift" then
            if self.drift_active then
                btn:SetBadgeColor(unpack(COLOR_DRIFT_ON))
            else
                btn:SetBadgeColor(unpack(COLOR_DRIFT_OFF))
            end
        elseif btn.data.type == "action" then
            btn:SetBadgeColor(unpack(COLOR_ACTION))
        end
    end
end

function WlomRadialMenu:OnRemove()
    if self._status_task ~= nil then
        self._status_task:Cancel()
        self._status_task = nil
    end
    if self._move_handler ~= nil then
        self._move_handler:Remove()
        self._move_handler = nil
    end
    if self._mouse_up_handler ~= nil then
        self._mouse_up_handler:Remove()
        self._mouse_up_handler = nil
    end
    if self.owner ~= nil and self.owner:IsValid() and self._on_power_dirty ~= nil then
        self.owner:RemoveEventCallback("wlom_powerdirty", self._on_power_dirty)
        self._on_power_dirty = nil
    end
end

return WlomRadialMenu