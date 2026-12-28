// @check THR-03 A missed hook taken with the game's Take is hidden on the server and every other machine through agh_fnc_srvTaken, and never seen upright there
// @tags backend backend-m06 backend-throw THR-03 MP-05 AUTH-07
// @setups dedicated-hc-cba
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// THR-03 and MP-05 (docs/thrown-hook.md, "Picked up"; docs/multiplayer.md, "Remote execution, whitelists and
// BattlEye"). On a dedicated server p1 throws the short hook onto open ground, waits until the server lays it flat,
// and takes it with the game's Take. p1's machine asks the server with agh_fnc_srvTaken, a function of the mod's
// whitelist, and no command of the game. Each frame the server and the headless client log the holder: on both it
// is hidden once the game has emptied it there, and every frame it is shown it lies flat, never upright.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
{
    [{ if (!isNil "bk_takeEh") then { removeMissionEventHandler ["EachFrame", bk_takeEh]; bk_takeEh = nil } }, [], _x] call skd_fnc_cleanup;
} forEach ["p1", "server", "hc1"];

["p1 throws onto open ground and takes the hook back; the server and the headless client never show it upright", {
    private _g = getTerrainHeightASL [1100, 1100];
    [[1100, 1100, _g], 0] call (bk_throw get "stand");
    ["p1", { params ["_u"]; _u removeMagazines "agh_hook_short"; _u addMagazine "agh_hook_short" }, [_p1]] call skd_fnc_on;
    // The server takes the launch speed as 5 m/s, so it refuses the throw as one that could not have flown (AUTH-03) and leaves
    // a missed hook: any other hook leaves a rope (THR-03).
    private _launch = ["server", { private _v = agh_throwSpeed; agh_throwSpeed = 5; _v }] call skd_fnc_on;
    [{ agh_throwSpeed = _this select 0 }, [_launch], "server"] call skd_fnc_cleanup;
    (["agh_hook_short", [1100, 1106, getTerrainHeightASL [1100, 1106]], 45] call (bk_throw get "decideP1")) params ["_t", "_dec", "_anchors", "_holders"];
    [_dec select 2, "==", "miss", "the server refuses the hook a rope"] call skd_fnc_expect;
    private _h = _holders select 0;
    ["server", { !isNil { (_this select 0) getVariable "agh_hook_laid" } }, "the server lays the hook", 20, [_h]] call skd_fnc_waitUntil;
    {
        [_x, { params ["_h"]; !isNull _h && { !isObjectHidden _h } }, format ["%1 has the hook shown", _x], 20, [_h]] call skd_fnc_waitUntil;
        [_x, {
            params ["_h"];
            bk_takeH = _h; bk_takeLog = [];
            bk_takeEh = addMissionEventHandler ["EachFrame", {
                if (count bk_takeLog > 600) exitWith {};
                bk_takeLog pushBack (if (isNull bk_takeH) then { ["gone"] } else { [asin (((vectorUp bk_takeH) select 2) min 1 max -1), magazineCargo bk_takeH, isObjectHidden bk_takeH] });
            }];
            true
        }, [_h]] call skd_fnc_on;
    } forEach ["server", "hc1"];
    ["p1", { params ["_u", "_h"]; _u action ["TakeMagazine", _h, "agh_hook_short"]; true }, [_p1, _h]] call skd_fnc_on;
    ["p1", { params ["_u"]; "agh_hook_short" in magazines _u }, "p1 holds the hook again", 10, [_p1]] call skd_fnc_waitUntil;
    {
        [_x, { isNull bk_takeH || { isObjectHidden bk_takeH } }, format ["%1 hides or no longer has the holder", _x], 10] call skd_fnc_waitUntil;
        private _log = [_x, { removeMissionEventHandler ["EachFrame", bk_takeEh]; bk_takeEh = nil; bk_takeLog }] call skd_fnc_on;
        private _shown = _log select { count _x > 1 && { !(_x select 2) } };
        private _tilt = 0;
        { _tilt = _tilt max abs (_x select 0) } forEach _shown;
        private _hidden = _log select { count _x > 1 && { _x select 2 } };
        [format ["%1: frames logged, frames shown, the most its up stood from level in a shown frame (deg), frames hidden", _x], [count _log, count _shown, _tilt, count _hidden]] call skd_fnc_evidence;
        [count _shown, ">=", 1, format ["%1 shows the hook lying before it is taken", _x]] call skd_fnc_expect;
        [_tilt, "<", 30, format ["every frame %1 shows the hook it lies flat, never upright", _x]] call skd_fnc_expect;
    } forEach ["server", "hc1"];
}] call skd_fnc_step;
