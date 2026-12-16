// @check CLB-12 On a rope, the jump key pushes off and is the mod's: its press and release return true, so the game does not step over or vault with it
// @tags backend backend-m02 backend-climb CLB-12 CTL-01 CMP-06 US-014 US-067
// @setups sp-cba sp-cba-ace
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-12, US-067 criterion 8: push off defaults to the player's own jump key, the game's GetOver. p1 hangs at
// rest on the long rope A with 12 m of rope above its hands, the face within the wall reach of its feet. The
// key's press, as CBA calls it, pushes off (the swing moves away from the face) and returns true, as does
// its release: a CBA key handler that returns true keeps the key from the game, so it does not step over.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["on a rope, the jump key pushes off and keeps the press from the game", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { [] };
        [_u, 12] call (_s get "toLen");
        private _bind = ["Grappling hooks", "agh_pushOff"] call CBA_fnc_getKeybind;
        private _k = (_bind select 5) select 0;
        private _gameKey = ((actionKeys "GetOver") select { _x < 256 }) param [0, 47];
        private _out = agh_climb_hold get "out";
        private _v0 = (agh_climb_hold get "vel") vectorDotProduct _out;
        private _down = [findDisplay 46, _k, false, false, false] call (_bind select 3);
        private _v1 = (agh_climb_hold get "vel") vectorDotProduct _out;
        private _up = [findDisplay 46, _k, false, false, false] call (_bind select 4);
        [_k, _gameKey, _down, _up, _v0, _v1, agh_climb_hold get "pushing", (_u getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF"]
    }, [_p1, _a], 60] call skd_fnc_on;
    ["[key, the game's GetOver key, press returns, release returns, speed out before, after, pushing, off the rope]", _r] call skd_fnc_evidence;
    [count _r, "==", 8, "p1 got on and pressed the key"] call skd_fnc_expect;
    _r params ["_k", "_gameKey", "_down", "_up", "_v0", "_v1", "_pushing", "_off"];
    [_k, "==", _gameKey, "push off is bound to the player's own jump key"] call skd_fnc_expect;
    [_down, "==", true, "the press on a rope is the mod's"] call skd_fnc_expect;
    [_up, "==", true, "the release on a rope is the mod's"] call skd_fnc_expect;
    [_v1 - _v0, "~=", [3, 0.05], "the press adds the push-off speed straight out from the face"] call skd_fnc_expect;
    [_pushing, "==", true, "p1 is pushing off"] call skd_fnc_expect;
    [_off, "==", false, "p1 is still on the rope"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
["p1", { _this call (call skd_lib_backend_rope get "heal"); true }, [_p1]] call skd_fnc_on;
