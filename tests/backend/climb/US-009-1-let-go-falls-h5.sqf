// @check US-009 A player who lets go 5 m up falls at once, however long they held still
// @tags backend backend-m00 backend-climb US-009 CLB-02 let-go-h5
// @setups sp-cba sp-cba-ace
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-009 1 and CLB-02 at the heights and holds of finding M00-002. p1 places the long rope and, from the
// top, climbs down to 5 m, holds still for no time, one frame, 0.1 s, 0.5 s or 2 s, and lets go: off the
// rope in the frame, 5 cm lower within 0.3 s, and at rest on the ground. The finding saw a player stay in
// the air at about 20 frames a second; a Shakedown game client whose window is not shown runs at about 19
// (Shakedown's docs/troubleshooting.md, "unhealthy"), and each let go keeps the frame rate it ran at and
// the real and game seconds of its 5 cm wait as evidence. A game time well under the real time says the
// game's simulation stood still, which Shakedown's health watch ends as invalid. The height is held to
// 0.75 m: the climb stops in the frame it reaches the height, and one long frame at agh_speedDown carries
// the climber up to 0.5 m on (the frame rate falls to about 7 for a moment on the project's machine). A
// stall of a frame over 0.25 s that carries it further is made again from the top, at most three times.

private _height = 5;
call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

{
    private _wait = _x;
    [format ["let go %1 m up after %2", _height, [format ["%1 s", _wait], "one frame"] select (_wait == 1)], {
        // A let go carried more than 0.75 m off its height, or a hold that a frame carried to the ground
        // before the let go, while a frame of the way down lasted over 0.25 s, a stall of the machine, is
        // made again from the top, at most three times: the stall moved the climber, and the let go is
        // still held at its height. Every try is kept as evidence.
        private _tries = [];
        private _r = createHashMap;
        for "_try" from 1 to 3 do {
            ["p1", _scene get "onTopA", 180] call skd_fnc_place;
            _r = ["p1", { _this call skd_lib_backend_letgo }, [_p1, _a, _height, _wait, _scene get "ground"], 40] call skd_fnc_on;
            _tries pushBack _r;
            private _err = _r getOrDefault ["error", ""];
            private _moved = (_err isEqualTo "" && { abs ((_r get "height") - _height) > 0.75 }) || { (_err find "off the rope before the let go") == 0 };
            if !(_moved && { (_r getOrDefault ["longest", 0]) > 0.25 }) exitWith {};
            ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 5, [_a]] call skd_fnc_waitUntil;
        };
        ["let go", _tries] call skd_fnc_evidence;
        [_r getOrDefault ["error", ""], "==", "", "p1 got on the rope and held it to the height"] call skd_fnc_expect;
        [_r get "height", "~=", [_height, 0.75], "p1 let go at about the height"] call skd_fnc_expect;
        [_r get "off", "==", true, "the climb state is OFF in the frame of the let go"] call skd_fnc_expect;
        [_r get "lower", ">=", 0, "p1 falls 5 cm"] call skd_fnc_expect;
        [_r get "lower", "<=", 0.3, "p1 falls 5 cm within 0.3 s"] call skd_fnc_expect;
        [_r get "rest", ">=", 0, "p1 comes to rest"] call skd_fnc_expect;
        [_r get "rest", "<", 0.3, "p1 comes to rest on the ground"] call skd_fnc_expect;
        ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 5, [_a]] call skd_fnc_waitUntil;
    }] call skd_fnc_step;
} forEach [0, 1, 0.1, 0.5, 2];

["p1 retrieves the rope from the top", {
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
