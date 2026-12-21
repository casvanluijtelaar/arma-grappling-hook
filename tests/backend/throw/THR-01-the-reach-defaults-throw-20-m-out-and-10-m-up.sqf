// @check THR-01 The thrown hook's reach is 20 m horizontal and 10 m vertical by default: a throw leaves at the speed that carries 20 m at 45 degrees and rises 10 m straight up, and a throw as thrown lands where that speed carries it
// @tags backend backend-m17 backend-throw THR-01 CFG-01 US-016
// @setups sp-cba
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// THR-01 and the reach settings (spec/04-functional-requirements.md, section 1), the user's look at US-076 of
// 2026-12-21: "straight up is definitely not enough, those suggestions look good". On the server and on p1 the
// settings agh_throwReachHorizontal and agh_throwReachVertical are 20 and 10. On p1, agh_fnc_throwSpeed gives the speed
// that carries a hook 20 m at 45 degrees over flat ground, sqrt(9.81 x 20), and the speed that raises it 10 m straight
// up, sqrt(2 x 9.81 x 10). p1 throws the short hook as the game throws it over open ground: it leaves at
// agh_fnc_throwSpeed's speed for its elevation, and the missed hook lies where a throw at that speed and elevation with
// no air friction comes down, within 1.5 m.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
private _x0 = 1000;
private _y0 = 960;

["the reach settings are 20 m horizontal and 10 m vertical, and the throw's speed follows from them", {
    private _srv = ["server", { [agh_throwReachHorizontal, agh_throwReachVertical] }] call skd_fnc_on;
    private _cl = ["p1", { [agh_throwReachHorizontal, agh_throwReachVertical, [sqrt 0.5] call agh_fnc_throwSpeed, [1] call agh_fnc_throwSpeed] }] call skd_fnc_on;
    ["the server's reach, p1's reach, p1's speed at 45 degrees and straight up", [_srv, _cl]] call skd_fnc_evidence;
    [_srv, "==", [20, 10], "the server's reach is 20 m horizontal and 10 m vertical"] call skd_fnc_expect;
    [_cl select [0, 2], "==", [20, 10], "p1's reach is 20 m horizontal and 10 m vertical"] call skd_fnc_expect;
    [_cl select 2, "~=", [sqrt (9.81 * 20), 0.01], "at 45 degrees the speed carries 20 m over flat ground"] call skd_fnc_expect;
    [_cl select 3, "~=", [sqrt (2 * 9.81 * 10), 0.01], "straight up the speed rises 10 m"] call skd_fnc_expect;
}] call skd_fnc_step;

["a throw as thrown leaves at that speed and lands where it carries", {
    [[_x0, _y0, getTerrainHeightASL [_x0, _y0]], 180] call (bk_throw get "stand");
    ["p1", { (_this select 0) removeMagazines "agh_hook_short"; true }, [_p1]] call skd_fnc_on;
    (["agh_hook_short", [], 45] call (bk_throw get "decideP1")) params ["_t", "_dec", "_anchors", "_new"];
    private _v = _t get "speed";
    private _s = _t get "sin";
    private _at = _t get "at";
    private _want = ["p1", { [_this select 0] call agh_fnc_throwSpeed }, [_s]] call skd_fnc_on;
    [count _new, "==", 1, "one missed hook"] call skd_fnc_expect;
    private _land = getPosASL (_new param [0, objNull]);
    // Where a throw from where it was a frame after leaving the hand, at that speed and elevation, comes down.
    private _vh = _v * sqrt ((1 - _s * _s) max 0);
    private _vz = _v * _s;
    private _h = (_at select 2) - (_land select 2);
    private _carry = _vh * (_vz + sqrt ((_vz * _vz + 2 * 9.81 * _h) max 0)) / 9.81;
    private _d = _at distance2D _land;
    ["the speed, agh_fnc_throwSpeed's for the elevation, the elevation's sine, where it was then, where it lies, how far it carried, how far the speed carries", [_v, _want, _s, _at, _land, _d, _carry]] call skd_fnc_evidence;
    [_v, "~=", [_want, 0.5], "the hook leaves at agh_fnc_throwSpeed's speed for its elevation"] call skd_fnc_expect;
    [_d, "~=", [_carry, 1.5], "it lies where a throw at that speed and elevation comes down"] call skd_fnc_expect;
}] call skd_fnc_step;
