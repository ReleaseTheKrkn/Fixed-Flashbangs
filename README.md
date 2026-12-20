# __PAYDAY 2 Mod - Fixed Flashbangs__

### __Mod Functions__
* Replaces the solid white screen with a light blur. The blur is stronger the more directly you were looking at the flashbang, and it clears in 2 seconds.
* The ear-ringing lasts 3 seconds at most.
* When a live flashbang lands close enough to affect you, a warning marker appears on it until it goes off, you shoot it, or you move out of range.
* Getting hit by more flashbangs won't stretch the blur or ringing past those limits.
* *Works in any lobby, as host or client. It only changes what you see and hear; other players aren't affected.*

-----

### __Requirements__
* The current 64-bit version of PAYDAY 2 (Update 247 or later)
* The 64-bit [SuperBLT](https://modworkshop.net/mod/58342)
* *The old 32-bit "legacy" version of the game isn't supported.*

-----

### __Mod Installation__
* Extract the `Fixed Flashbangs` folder into PAYDAY 2's **mods** folder.

-----

### __Settings__
**Options > Mod Options > Fixed Flashbangs**:
* **Waypoint Color:** *Follow HUD* (default) matches your other waypoints, whether you use the normal HUD or a HUD mod. *Custom RGB* lets you pick your own color.
* **Reset to Defaults:** puts everything back to how it started, after asking you to confirm.

**Advanced:** these numbers can be changed near the top of the mod's Lua files:
* `maximum_blur` in `lua/environment.lua`: blur strength (default `0.3`). Keep it below `0.5`, or the white flash comes back.
* `visual_duration` in `lua/environment.lua`: seconds until the blur clears (default `2`).
* `tinnitus_duration` in `lua/playerdamage.lua`: longest the ringing can last, in seconds (default `3`).
* `waypoint_size` in `lua/quickflashgrenade.lua`: warning icon height in pixels (default `56`).

-----

### __Problems, Questions, or Recommendations__
If anything with the mod causes any problems, it should show either in the Diesel crash log or the one it is able to generate. Its own details are saved to `mods/Fixed Flashbangs/crash_log.txt`. This will help with troubleshooting as needed.
Or if you have any other questions or recommendations, then feel free to reach out.

-----

***__Disclosure__**: This mod was partially created with AI-assistance. It is openly available to read, copy, or integrate as you like.*

-----
