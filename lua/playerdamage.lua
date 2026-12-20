if not FixedFlashbangs or not FixedFlashbangs.settings then
    dofile(ModPath .. "lua/core.lua")
end

FixedFlashbangs.tinnitus_duration = FixedFlashbangs.tinnitus_duration or 3 -- longest ringing, in seconds

if FixedFlashbangs._playerdamage_installed then
    return
end

FixedFlashbangs._playerdamage_installed = true

local function cap_tinnitus(player_damage)
    local data = player_damage._tinnitus_data

    if not data then
        return
    end

    local now = managers.player:player_timer():time()
    local cap = FixedFlashbangs.tinnitus_duration

    data.end_t = math.min(data.end_t or now + cap, now + cap)
    data.duration = math.min(data.duration or cap, cap)
end

if FixedFlashbangs:HasMethods(PlayerDamage, "PlayerDamage", {"on_flashbanged"}, "tinnitus limit") then
    Hooks:PostHook(PlayerDamage, "on_flashbanged", "FixedFlashbangs_CapTinnitus", function(self)
        FixedFlashbangs:Protect("tinnitus limit", cap_tinnitus, self)
    end)
end
