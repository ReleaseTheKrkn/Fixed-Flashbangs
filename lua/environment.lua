if not FixedFlashbangs or not FixedFlashbangs.settings then
    dofile(ModPath .. "lua/core.lua")
end

FixedFlashbangs.visual_duration = FixedFlashbangs.visual_duration or 2 -- seconds until the blur clears
FixedFlashbangs.maximum_blur = FixedFlashbangs.maximum_blur or 0.3 -- keep below 0.5 or the white flash returns

if FixedFlashbangs._environment_installed then
    return
end

FixedFlashbangs._environment_installed = true

if not FixedFlashbangs:HasMethods(EnvironmentControllerManager, "EnvironmentControllerManager", {
    "set_flashbang",
    "update",
    "set_flashbang_value",
    "test_line_of_sight"
}, "softened flashbang") then
    return
end

local FFB = FixedFlashbangs
local FEATURE = "softened flashbang"
local FLASHBANG_TEST_OFFSET = Vector3(0, 0, 150)
local original_set_flashbang = EnvironmentControllerManager.set_flashbang
local original_update = EnvironmentControllerManager.update
local original_set_flashbang_value = EnvironmentControllerManager.set_flashbang_value

local function current_fixed_strength(controller, t)
    local end_t = controller._fixed_flashbang_end_t

    if not end_t or t >= end_t then
        return 0
    end

    local duration = FixedFlashbangs.visual_duration
    local remaining = math.clamp((end_t - t) / duration, 0, 1)

    return (controller._fixed_flashbang_strength or 0) * remaining
end

local function softened_set_flashbang(self, flashbang_pos, no_offset, no_effect)
    local test_pos = no_offset and flashbang_pos or flashbang_pos + FLASHBANG_TEST_OFFSET
    local exposure = self:test_line_of_sight(test_pos, 200, 1000, 3000)

    if exposure > 0 then
        local now = TimerManager:game():time()
        local strength = math.min(exposure * FixedFlashbangs.maximum_blur, FixedFlashbangs.maximum_blur)
        local active_strength = current_fixed_strength(self, now)

        if strength > active_strength then
            self._fixed_flashbang_strength = strength
            self._fixed_flashbang_end_t = now + FixedFlashbangs.visual_duration
            self._current_flashbang = strength
        end

        self._current_flashbang_flash = 0

        local player = managers.player and managers.player:player_unit()

        if alive(player) and exposure > 0.5 then
            PlayerStandard.say_line(player:sound(), "g41x_any")
        end
    end

    if not no_effect then
        World:effect_manager():spawn({
            effect = Idstring("effects/particles/explosions/explosion_grenade"),
            position = flashbang_pos,
            normal = Vector3(0, 0, 1)
        })
    end
end

local function release_flashbang(self)
    self._current_flashbang = 0
    self._current_flashbang_flash = 0
    self._fixed_flashbang_strength = nil
    self._fixed_flashbang_end_t = nil
    self._flashbang_multiplier = 1
end

local function update_fade(self)
    local end_t = self._fixed_flashbang_end_t

    if end_t then
        local strength = current_fixed_strength(self, TimerManager:game():time())

        if strength > 0 then
            self._current_flashbang = strength
            self._current_flashbang_flash = 0
            self._flashbang_multiplier = 0
        else
            release_flashbang(self)
        end
    end
end

function EnvironmentControllerManager:set_flashbang(flashbang_pos, line_of_sight, travel_dis, linear_dis, duration, no_offset, no_effect)
    if not flashbang_pos then
        return
    end

    if FFB:Protect(FEATURE, softened_set_flashbang, self, flashbang_pos, no_offset, no_effect) then
        return
    end

    return original_set_flashbang(self, flashbang_pos, line_of_sight, travel_dis, linear_dis, duration, no_offset, no_effect)
end

function EnvironmentControllerManager:update(t, dt)
    if self._fixed_flashbang_end_t and not FFB:Protect(FEATURE, update_fade, self) then
        release_flashbang(self)
    end

    return original_update(self, t, dt)
end

function EnvironmentControllerManager:set_flashbang_value(flashbang, flash)
    if (flashbang or 0) <= 0 and (flash or flashbang or 0) <= 0 then
        self._fixed_flashbang_strength = nil
        self._fixed_flashbang_end_t = nil
    end

    return original_set_flashbang_value(self, flashbang, flash)
end
