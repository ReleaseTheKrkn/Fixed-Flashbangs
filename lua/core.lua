FixedFlashbangs = FixedFlashbangs or {}

local FFB = FixedFlashbangs

FFB.mod_path = FFB.mod_path or ModPath
FFB.save_path = FFB.save_path or (SavePath .. "fixed_flashbangs.json")
FFB.defaults = FFB.defaults or {
    waypoint_color_mode = "hud",
    waypoint_color_red = 255,
    waypoint_color_green = 166,
    waypoint_color_blue = 0
}

dofile(FFB.mod_path .. "lua/crash_handler.lua")
ModCrashHandler_v1(FFB, {
    name = "Fixed Flashbangs",
    loc_prefix = "fixed_flashbangs",
    menu_file = "menu/options.json"
})

function FFB:LoadSettings()
    local loaded
    local settings_file = io.open(self.save_path, "r")

    if settings_file then
        local contents = settings_file:read("*all")
        settings_file:close()

        local success, decoded = pcall(json.decode, contents)

        if success and type(decoded) == "table" then
            loaded = decoded
        end
    end

    self.settings = self.settings or {}

    for key, default_value in pairs(self.defaults) do
        local loaded_value = loaded and loaded[key]

        if type(loaded_value) == type(default_value) then
            self.settings[key] = loaded_value
        else
            self.settings[key] = default_value
        end
    end

    if self.settings.waypoint_color_mode ~= "hud" and self.settings.waypoint_color_mode ~= "custom" then
        self.settings.waypoint_color_mode = self.defaults.waypoint_color_mode
    end

    for _, key in ipairs({
        "waypoint_color_red",
        "waypoint_color_green",
        "waypoint_color_blue"
    }) do
        self.settings[key] = math.clamp(math.floor(self.settings[key] + 0.5), 0, 255)
    end
end

function FFB:SaveSettings()
    io.save_as_json(self.settings, self.save_path)
end

function FFB:GetWaypointColor()
    if self.settings.waypoint_color_mode == "custom" then
        return Color(
            1,
            self.settings.waypoint_color_red / 255,
            self.settings.waypoint_color_green / 255,
            self.settings.waypoint_color_blue / 255
        )
    end

    local screen_colors = tweak_data and tweak_data.screen_colors

    return screen_colors and screen_colors.text or Color.white
end

if not FFB.settings then
    FFB:LoadSettings()
end
