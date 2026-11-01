// AGHT engine test: throw-mod-hook, the scroll actions of a manual run (run-test.ps1 -Manual).
// throw_probe.sqf gives the player five test hooks and two hand grenades and logs every event a throw raises;
// the player throws with ACE's and Animated Grenade Throwing's own keys and looks for their pick-up on a
// hook that came to rest. Each event shows in the chat as an AGHT_THROW line.
call compile preprocessFileLineNumbers "aght_manual.sqf";

player allowDamage false;
player setDir 0;
private _h = [] execVM "throw_probe.sqf";
waitUntil { scriptDone _h };

["Give me 5 more test hooks", { player addMagazines ["AGHT_mag_hook_grenadeSim", 5]; }] call AGHT_fnc_manualAction;
["Log the loaded mods", { ["MODS", getLoadedModsInfo apply { _x select 1 }] call AGHT_throw_log; }] call AGHT_fnc_manualAction;
hint "Manual run: select the test hook as your throwable and throw it with the mod's own key. Events show in the chat.";
