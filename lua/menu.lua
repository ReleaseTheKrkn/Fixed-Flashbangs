if not FixedFlashbangs or not FixedFlashbangs.settings then
    dofile(ModPath .. "lua/core.lua")
end

local FFB = FixedFlashbangs

Hooks:Add("LocalizationManagerPostInit", "FixedFlashbangs_Localization", function(localization_manager)
    localization_manager:load_localization_file(FFB.mod_path .. "loc/english.txt")
end)

Hooks:Add("MenuManagerInitialize", "FixedFlashbangs_Menu", function()
    local function save_and_refresh()
        FFB:SaveSettings()

        if FFB.RefreshWaypointColors then
            FFB:RefreshWaypointColors()
        end
    end

    MenuCallbackHandler.FixedFlashbangsSetColorMode = function(_, item)
        local mode = item:value()

        FFB.settings.waypoint_color_mode = mode == "custom" and "custom" or "hud"
        save_and_refresh()
    end

    MenuCallbackHandler.FixedFlashbangsSetRed = function(_, item)
        FFB.settings.waypoint_color_red = math.clamp(math.floor(tonumber(item:value()) + 0.5), 0, 255)
        save_and_refresh()
    end

    MenuCallbackHandler.FixedFlashbangsSetGreen = function(_, item)
        FFB.settings.waypoint_color_green = math.clamp(math.floor(tonumber(item:value()) + 0.5), 0, 255)
        save_and_refresh()
    end

    MenuCallbackHandler.FixedFlashbangsSetBlue = function(_, item)
        FFB.settings.waypoint_color_blue = math.clamp(math.floor(tonumber(item:value()) + 0.5), 0, 255)
        save_and_refresh()
    end

    MenuCallbackHandler.FixedFlashbangsResetSettings = function(_, item)
        FFB:ConfirmResetSettings(item)
    end

    MenuHelper:LoadFromJsonFile(FFB.mod_path .. "menu/options.json", FFB, FFB.settings)
end)
