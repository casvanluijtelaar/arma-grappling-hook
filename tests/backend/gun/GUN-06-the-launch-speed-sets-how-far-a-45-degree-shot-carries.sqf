// @check GUN-06 The grapple gun fires its hook at the launch speed setting: at the default 31.3 m/s a shot at 45 degrees carries about 100 m over flat ground, and at 20 m/s as far as that speed carries
// @tags backend backend-m17 backend-gun GUN-06 GUN-02 CFG-01
// @setups sp-cba
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// GUN-06 and the setting agh_gunSpeed (spec/04-functional-requirements.md, section 1), the user's words of 2026-12-21:
// "the gun is waaay to powerful. I'm think maybe it should have a max range of a 100meters or so", "maybe it should
// also be configurable" and "just make the launch speed the configurable option". p1 fires the short gun hook over the
// open ground south of the stack, the hook turned a frame after it leaves to 45 degrees up at the speed it left with
// (bk_gun "fire"). With the setting at its default the hook leaves at 31.3 m/s, and it comes down where a shot at that
// speed and 45 degrees with no air friction comes down from the height it left at, within 3 %: about 101 m, a shot of
// about 100 m over flat ground. With the setting at 20 m/s on p1, whose machine gives the shot its speed, it leaves at
// 20 m/s and comes down as far as that speed carries, about 42 m. Each is a miss beyond reach, as the short rope is
// 15 m.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
private _scene = call (bk_rope get "scene");
private _speed0 = ["p1", { agh_gunSpeed }] call skd_fnc_on;
[{ agh_gunSpeed = _this select 0 }, [_speed0], "p1"] call skd_fnc_cleanup;

private _shot = {
    params ["_speed"];
    private _open = _scene get "open";
    ["p1", { agh_gunSpeed = _this select 0; true }, [_speed]] call skd_fnc_on;
    ["p1", _open, 180] call skd_fnc_place;
    ["p1", { isTouchingGround (_this select 0) && { vectorMagnitude velocity (_this select 0) < 0.1 } }, "p1 stands still", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0, "agh_gunhook_short"] call (call skd_lib_backend_gun get "arm") }, [_p1], 20] call skd_fnc_on;
    ["p1", { ((_this select 0) ammo "agh_gun") == 1 }, "the gun is loaded", 10, [_p1]] call skd_fnc_waitUntil;
    // 45 degrees up, to the south.
    private _target = _open vectorAdd [0, -1000, 1000];
    (["p1", _target] call (bk_gun get "shoot")) params ["_t", "_dec", "_anchors", "_snd", "_holders"];
    private _origin = _t get "origin";
    [count _holders, "==", 1, "one missed hook"] call skd_fnc_expect;
    private _last = getPosASL (_holders param [0, objNull]);
    private _v = _t get "speed";
    // Where a shot at the speed it left with and 45 degrees, with no air friction, comes down from the height it left at.
    private _h = (_origin select 2) - getTerrainHeightASL _last;
    private _c = _v * sqrt 0.5;
    private _want = _c * (_c + sqrt (_c * _c + 2 * 9.81 * (_h max 0))) / 9.81;
    private _d = _origin distance2D _last;
    ["the setting, the speed the hook left with, the origin, where it came down, how far it carried, how far the speed carries", [_speed, _v, _origin, _last, _d, _want]] call skd_fnc_evidence;
    [_v, "~=", [_speed, 1], format ["the hook leaves at the setting's %1 m/s", _speed]] call skd_fnc_expect;
    [_d, "~=", [_want, 0.03 * _want], "it comes down where a 45 degree shot at that speed comes down"] call skd_fnc_expect;
    [_dec select [2, 2], "==", ["miss", "outOfReach"], "a miss beyond reach"] call skd_fnc_expect;
    { [{ deleteVehicle (_this select 0) }, [_x], "server"] call skd_fnc_cleanup } forEach _holders;
    _d
};

["at the default launch speed, 31.3 m/s, a 45 degree shot carries about 100 m", {
    [_speed0, "==", 31.3, "the launch speed setting is 31.3 m/s by default"] call skd_fnc_expect;
    private _d = [_speed0] call _shot;
    [_d, "~=", [101, 4], "about 100 m over flat ground, from the height of the muzzle"] call skd_fnc_expect;
}] call skd_fnc_step;

["at 20 m/s a 45 degree shot carries about 42 m", {
    private _d = [20] call _shot;
    [_d, "~=", [42, 3], "about 42 m"] call skd_fnc_expect;
}] call skd_fnc_step;
