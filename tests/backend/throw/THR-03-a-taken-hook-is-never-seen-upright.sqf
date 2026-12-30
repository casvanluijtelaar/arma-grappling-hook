// @check THR-03 A missed hook taken with the game's Take goes from sight with its rope in the frame it is taken, never upright
// @tags backend backend-m17 backend-throw THR-03 ROPE-11 US-025 US-076
// @setups sp-cba
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// THR-03 (docs/thrown-hook.md, "A missed hook"), the user's G7 look at US-076 of 2026-12-19: a hook taken from where
// it lay stood upright for a moment before it went into the inventory. p1 throws the short hook onto open ground,
// waits until the server lays it flat and p1's loose rope lies, then takes it with the game's Take. Each frame p1's
// machine logs the holder: every frame it is shown it lies flat, its up within 30 degrees of level, and in the frame
// the game empties it, it is hidden and its loose rope is gone; p1 holds the hook again.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
[{ if (!isNil "bk_takeEh") then { removeMissionEventHandler ["EachFrame", bk_takeEh]; bk_takeEh = nil } }, [], "p1"] call skd_fnc_cleanup;

["p1 throws onto open ground and takes the hook back", {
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
    ["p1", { params ["_h"]; !isNil { _h getVariable "agh_hook_laid" } && { private _k = _h getVariable ["agh_loose_key", -1]; _k >= 0 && { !((agh_loose getOrDefault [_k, createHashMap]) getOrDefault ["moving", true]) } } }, "the hook and its rope lie at rest on p1", 20, [_h]] call skd_fnc_waitUntil;
    ["p1", {
        params ["_u", "_h"];
        bk_takeH = _h; bk_takeLog = [];
        bk_takeEh = addMissionEventHandler ["EachFrame", {
            if (count bk_takeLog > 300) exitWith {};
            bk_takeLog pushBack (if (isNull bk_takeH) then { ["gone"] } else { [asin (((vectorUp bk_takeH) select 2) min 1 max -1), magazineCargo bk_takeH, isObjectHidden bk_takeH, count agh_loose] });
        }];
        _u action ["TakeMagazine", _h, "agh_hook_short"];
        true
    }, [_p1, _h]] call skd_fnc_on;
    ["p1", { params ["_u"]; "agh_hook_short" in magazines _u }, "p1 holds the hook again", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", { isNull bk_takeH }, "the emptied holder goes", 10] call skd_fnc_waitUntil;
    private _log = ["p1", { removeMissionEventHandler ["EachFrame", bk_takeEh]; bk_takeEh = nil; bk_takeLog }] call skd_fnc_on;
    private _shown = _log select { count _x > 1 && { !(_x select 2) } };
    private _tilt = 0;
    { _tilt = _tilt max abs (_x select 0) } forEach _shown;
    private _empty = _log select { count _x > 1 && { (_x select 1) isEqualTo [] } };
    ["frames logged, frames shown, the most its up stood from level in a shown frame (deg), the frames it was empty [up, cargo, hidden, loose ropes]", [count _log, count _shown, _tilt, _empty]] call skd_fnc_evidence;
    [count _shown, ">=", 1, "the hook is seen lying before it is taken"] call skd_fnc_expect;
    [_tilt, "<", 30, "every frame it is seen the hook lies flat, never upright"] call skd_fnc_expect;
    [(_empty findIf { !(_x select 2) || { (_x select 3) > 0 } }), "==", -1, "in every frame the holder is empty it is hidden and its loose rope is gone"] call skd_fnc_expect;
}] call skd_fnc_step;

["with other gear in the holder, the hook taken is gone from it and the gear stays to take", {
    private _g = getTerrainHeightASL [1100, 1104];
    [[1100, 1102, getTerrainHeightASL [1100, 1102]], 0] call (bk_throw get "stand");
    {
        _x params ["_what", "_gear"];
        ["p1", { (_this select 0) removeMagazines "agh_hook_short" }, [_p1]] call skd_fnc_on;
        private _h = ["agh_hook_short", [1100, 1104, _g], [0, 0, 1]] call agh_fnc_missedHook;
        if (isClass (configFile >> "CfgMagazines" >> _gear)) then { _h addMagazineCargoGlobal [_gear, 1] } else { _h addItemCargoGlobal [_gear, 1] };
        ["server", { !isNil { (_this select 0) getVariable "agh_hook_laid" } }, "the server lays the hook", 20, [_h]] call skd_fnc_waitUntil;
        ["p1", { !isObjectHidden (_this select 0) && { (_this select 1) in (itemCargo (_this select 0) + magazineCargo (_this select 0)) } }, "p1 has the holder with the " + _what, 10, [_h, _gear]] call skd_fnc_waitUntil;
        ["p1", { params ["_u", "_h"]; _u action ["TakeMagazine", _h, "agh_hook_short"]; true }, [_p1, _h]] call skd_fnc_on;
        ["p1", { params ["_u", "_h"]; "agh_hook_short" in magazines _u && { _h getVariable ["agh_taken", false] } }, "p1 has the hook, and the holder counts as without it", 10, [_p1, _h]] call skd_fnc_waitUntil;
        private _gone = ["p1", { isNull (_this select 0) || { isObjectHidden (_this select 0) } }, "the holder is hidden", 3, [_h]] call skd_fnc_tryWaitUntil;
        [_gone, "==", false, "the " + _what + " stays in sight"] call skd_fnc_expect;
        deleteVehicle _h;
    } forEach [["first aid kit", "FirstAidKit"], ["magazine", "30Rnd_65x39_caseless_mag"]];
}] call skd_fnc_step;
