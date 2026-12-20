if not FixedFlashbangs or not FixedFlashbangs.settings then
    dofile(ModPath .. "lua/core.lua")
end

FixedFlashbangs.waypoint_icon = FixedFlashbangs.waypoint_icon or "fixed_flashbang_warning"
FixedFlashbangs.waypoint_texture = FixedFlashbangs.waypoint_texture or "guis/textures/pd2/blackmarket/icons/grenades/outline/concussion"
FixedFlashbangs.waypoint_size = FixedFlashbangs.waypoint_size or 56 -- warning icon height, in pixels

if FixedFlashbangs._waypoint_installed then
    return
end

FixedFlashbangs._waypoint_installed = true

local FFB = FixedFlashbangs

FFB._active_flashbangs = FFB._active_flashbangs or setmetatable({}, {
    __mode = "k"
})

local function waypoint_id(grenade)
    if grenade._fixed_flashbang_waypoint_id then
        return grenade._fixed_flashbang_waypoint_id
    end

    if not alive(grenade._unit) then
        return
    end

    grenade._fixed_flashbang_waypoint_id = "fixed_flashbang_" .. tostring(grenade._unit:key())

    return grenade._fixed_flashbang_waypoint_id
end

local function live_waypoint(id)
    if not id or not managers.hud or not managers.hud.get_waypoint_data then
        return
    end

    return managers.hud:get_waypoint_data(id)
end

function FFB:RemoveFlashbangWaypoint(grenade)
    local id = grenade and grenade._fixed_flashbang_waypoint_id

    if id and managers.hud then
        managers.hud:remove_waypoint(id)
    end

    if grenade then
        self._active_flashbangs[grenade] = nil
        grenade._fixed_flashbang_waypoint_active = nil
        grenade._fixed_flashbang_waypoint_position = nil
        grenade._fixed_flashbang_waypoint_sized = nil
        grenade._fixed_flashbang_waypoint_bitmap = nil
        grenade._fixed_flashbang_waypoint_hud_colors = nil
        grenade._fixed_flashbang_waypoint_color_mode = nil
    end
end

local function copy_color(color)
    if not color then
        return
    end

    return Color(color.a, color.r, color.g, color.b)
end

local function set_object_rgb_preserving_alpha(object, color)
    if not object or not object.set_color then
        return
    end

    local current = object:color()
    local alpha = current and current.a or 1

    object:set_color(color:with_alpha(alpha))
end

function FFB:CaptureHUDWaypointColors(grenade, data)
    grenade._fixed_flashbang_waypoint_hud_colors = {
        bitmap = data.bitmap and copy_color(data.bitmap:color()),
        arrow = data.arrow and copy_color(data.arrow:color()),
        distance = data.distance and copy_color(data.distance:color())
    }
end

function FFB:ApplyWaypointColor(grenade, data)
    data = data or live_waypoint(grenade and grenade._fixed_flashbang_waypoint_id)

    if not data then
        return
    end

    local mode = self.settings.waypoint_color_mode
    local previous_mode = grenade._fixed_flashbang_waypoint_color_mode

    if mode == "custom" then
        if previous_mode ~= "custom" then
            self:CaptureHUDWaypointColors(grenade, data)
        end

        local color = self:GetWaypointColor()

        set_object_rgb_preserving_alpha(data.bitmap, color)
        set_object_rgb_preserving_alpha(data.arrow, color)
        set_object_rgb_preserving_alpha(data.distance, color)
    elseif previous_mode == "custom" then
        local colors = grenade._fixed_flashbang_waypoint_hud_colors or {}
        local fallback = self:GetWaypointColor()

        set_object_rgb_preserving_alpha(data.bitmap, colors.bitmap or fallback)
        set_object_rgb_preserving_alpha(data.arrow, colors.arrow or fallback)
        set_object_rgb_preserving_alpha(data.distance, colors.distance or fallback)
    else
        self:CaptureHUDWaypointColors(grenade, data)
    end

    grenade._fixed_flashbang_waypoint_color_mode = mode
end

local function refresh_waypoint_colors(self)
    for grenade in pairs(self._active_flashbangs) do
        if grenade and not grenade._destroyed then
            self:ApplyWaypointColor(grenade)
        end
    end
end

function FFB:RefreshWaypointColors()
    self:Protect("waypoint colors", refresh_waypoint_colors, self)
end

function FFB:PlayerIsInFlashRange(grenade)
    if not grenade or grenade._destroyed or not alive(grenade._unit) then
        return false
    end

    local player = managers.player and managers.player:player_unit()

    if not alive(player) then
        return false
    end

    local range = grenade._range or 0

    return range > 0 and mvector3.distance(player:position(), grenade._unit:position()) <= range
end

function FFB:UpdateFlashbangWaypoint(grenade)
    if not self:PlayerIsInFlashRange(grenade) then
        self:RemoveFlashbangWaypoint(grenade)

        return
    end

    local id = waypoint_id(grenade)

    if not id or not managers.hud then
        return
    end

    self._active_flashbangs[grenade] = true

    -- Use a copy: the grenade unit is deleted when it explodes.
    local position = grenade._fixed_flashbang_waypoint_position

    if not position then
        position = Vector3()
        grenade._fixed_flashbang_waypoint_position = position
    end

    grenade._unit:m_position(position)

    if not grenade._fixed_flashbang_waypoint_active then
        managers.hud:add_waypoint(id, {
            icon = self.waypoint_icon,
            position = position,
            distance = true,
            no_sync = true,
            present_timer = 0
        })

        grenade._fixed_flashbang_waypoint_active = true
    end

    local data = live_waypoint(id)

    if data then
        mvector3.set(data.position, position)

        if grenade._fixed_flashbang_waypoint_bitmap ~= data.bitmap then
            local height = self.waypoint_size
            local width = math.round(height * 46 / 109)

            data.bitmap:set_size(width, height)
            data.size = Vector3(width, height, 0)
            grenade._fixed_flashbang_waypoint_bitmap = data.bitmap
            grenade._fixed_flashbang_waypoint_sized = true
            grenade._fixed_flashbang_waypoint_color_mode = nil
        end

        self:ApplyWaypointColor(grenade, data)
    end
end

if tweak_data and tweak_data.hud_icons then
    tweak_data.hud_icons[FFB.waypoint_icon] = {
        texture = FFB.waypoint_texture,
        texture_rect = {
            105,
            74,
            46,
            109
        }
    }
end

local update_warning = FFB:Wrap("flashbang warning", FFB.UpdateFlashbangWaypoint)
local remove_warning = FFB:Wrap("flashbang warning cleanup", FFB.RemoveFlashbangWaypoint)

if FFB:HasMethods(QuickFlashGrenade, "QuickFlashGrenade", {
    "_activate",
    "update",
    "_state_detonated",
    "_handle_hiding_and_destroying",
    "pre_destroy"
}, "flashbang warning") then
    Hooks:PostHook(QuickFlashGrenade, "_activate", "FixedFlashbangs_AddWarningOnActivation", function(self)
        update_warning(FFB, self)
    end)

    Hooks:PreHook(QuickFlashGrenade, "update", "FixedFlashbangs_UpdateWarning", function(self)
        update_warning(FFB, self)
    end)

    Hooks:PreHook(QuickFlashGrenade, "_state_detonated", "FixedFlashbangs_RemoveWarningOnDetonation", function(self)
        remove_warning(FFB, self)
    end)

    Hooks:PreHook(QuickFlashGrenade, "_handle_hiding_and_destroying", "FixedFlashbangs_RemoveWarningOnHide", function(self)
        remove_warning(FFB, self)
    end)

    Hooks:PreHook(QuickFlashGrenade, "pre_destroy", "FixedFlashbangs_RemoveWarningOnDestroy", function(self)
        remove_warning(FFB, self)
    end)
end
