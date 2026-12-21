// @check THR-01 A thrown hook leaves at the launch speed setting, 14 m/s by default, and lands where that speed carries it; set to 10 m/s it leaves at 10 m/s
// @tags backend backend-m17 backend-throw THR-01 CFG-01 US-042
// @setups sp-cba
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// THR-01 and the thrown hook launch speed setting (spec/04-functional-requirements.md, section 1), the user's decision
// of 2026-12-21: "just put the m/s in settings and set a default. 14ms sounds good". On the server and on p1
// agh_throwSpeed is 14, and the thrown hooks' initSpeed is 14. p1 throws the short hook as the game throws it over
// open ground, at the game's own elevation: it leaves at 14 m/s, a speed that carries a throw at 45 degrees
// 14 x 14 / 9.81 = 20 m over flat ground, and the missed hook lies where a throw at that speed and elevation with no air
// friction comes down, within 1.5 m. With the setting at 10 m/s on p1 a throw leaves at 10 m/s and comes down where
// 10 m/s carries it. The cleanup sets it back. A script cannot aim the game's throw; the helper that steers a throw
// onto a target sets its own speed, so the throws here go as the game throws them.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
private _speed0 = ["p1", { agh_throwSpeed }] call skd_fnc_on;
[{ agh_throwSpeed = _this select 0 }, [_speed0], "p1"] call skd_fnc_cleanup;

// A throw as thrown from [x, y], its speed, and how far it carried against how far its speed carries.
private _throw = {
    params ["_x0", "_y0"];
    [[_x0, _y0, getTerrainHeightASL [_x0, _y0]], 180] call (bk_throw get "stand");
    ["p1", { (_this select 0) removeMagazines "agh_hook_short"; true }, [_p1]] call skd_fnc_on;
    (["agh_hook_short", [], 45] call (bk_throw get "decideP1")) params ["_t", "_dec", "_anchors", "_new"];
    private _v = _t get "speed";
    private _s = _t get "sin";
    private _at = _t get "at";
    [count _new, "==", 1, "one missed hook"] call skd_fnc_expect;
    private _land = getPosASL (_new param [0, objNull]);
    // Where a throw from where it was a frame after leaving the hand, at that speed and elevation, comes down.
    private _vh = _v * sqrt ((1 - _s * _s) max 0);
    private _vz = _v * _s;
    private _h = (_at select 2) - (_land select 2);
    private _carry = _vh * (_vz + sqrt ((_vz * _vz + 2 * 9.81 * _h) max 0)) / 9.81;
    [_v, _s, _at, _land, _at distance2D _land, _carry]
};

["the launch speed is 14 m/s on the server and on p1, and the thrown hooks' initSpeed is its default", {
    private _srv = ["server", { agh_throwSpeed }] call skd_fnc_on;
    private _cl = ["p1", { [agh_throwSpeed, getNumber (configFile >> "CfgMagazines" >> "agh_hook_short" >> "initSpeed"), getNumber (configFile >> "CfgMagazines" >> "agh_hook_long" >> "initSpeed")] }] call skd_fnc_on;
    ["the server's launch speed; p1's, and the short and long hooks' initSpeed", [_srv, _cl]] call skd_fnc_evidence;
    [_srv, "==", 14, "the server's launch speed is 14 m/s"] call skd_fnc_expect;
    [_cl, "==", [14, 14, 14], "p1's launch speed and both hooks' initSpeed are 14 m/s"] call skd_fnc_expect;
}] call skd_fnc_step;

["at the default a throw leaves at 14 m/s, which carries 20 m at 45 degrees, and comes down where 14 m/s carries it", {
    private _r = [1000, 960] call _throw;
    ["the speed, the elevation's sine, where it was then, where it lies, how far it carried, how far the speed carries", _r] call skd_fnc_evidence;
    [_r select 0, "~=", [14, 0.3], "the hook leaves at 14 m/s"] call skd_fnc_expect;
    [_r select 4, "~=", [_r select 5, 1.5], "it lies where a throw at that speed and elevation comes down"] call skd_fnc_expect;
    [(_r select 0) ^ 2 / 9.81, "~=", [20, 0.9], "that speed carries a throw at 45 degrees about 20 m over flat ground"] call skd_fnc_expect;
}] call skd_fnc_step;

["set to 10 m/s, a throw leaves at 10 m/s and comes down where 10 m/s carries it", {
    ["p1", { agh_throwSpeed = 10; agh_throwSpeed }] call skd_fnc_on;
    private _r = [1010, 960] call _throw;
    ["the speed, the elevation's sine, where it was then, where it lies, how far it carried, how far the speed carries", _r] call skd_fnc_evidence;
    [_r select 0, "~=", [10, 0.3], "the hook leaves at 10 m/s"] call skd_fnc_expect;
    [_r select 4, "~=", [_r select 5, 1.5], "it lies where a throw at that speed and elevation comes down"] call skd_fnc_expect;
}] call skd_fnc_step;
