// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
//
// The backend's let go at a height (US-009 1, CLB-02; finding M00-002), for the checks
// backend/climb/US-009-1-let-go-falls-h<height>. Compiled on every machine as skd_lib_backend_letgo.
//
// [unit, anchor, height, wait, ground] call skd_lib_backend_letgo, where the unit is local and stands on
// the top at the rope: gets on from the top, climbs down to the height above the ground, fast and the last
// 1.5 m at the set speed so the stop is a player's, holds still for the wait (0 lets go in the frame the
// input stops, 1 the next frame, else seconds), and lets go. Returns a HashMap: state (the climb state
// before the let go), height, off (OFF in the frame of the let go), lower (seconds until 5 cm lower, or
// -1), rest (height above the ground once landed, or -1), real and game (the seconds of the 5 cm wait on
// the real and the game clock), fps (the frame rate the let go ran at), longest (the longest frame, in
// seconds, of the way down, up to the stop), fast and last (each part of the
// way down: [state, seconds, metres, state after]), hold (the hold as it last stood before the let go or
// its end: state, input, z, bottomZ, topZ, ground, life state, alive, frame; and the frame of the reading),
// or error.

params ["_u", "_a", "_height", "_wait", "_ground"];
private _lib = call skd_lib_backend_rope;
private _r = _lib get "r";
private _out = createHashMap;
[_u, _a] call agh_fnc_getOn;
private _t = diag_tickTime;
waitUntil { (_u getVariable ["agh_climbState", "OFF"]) isEqualTo "AT_TOP" || { diag_tickTime - _t > 10 } };
if !((_u getVariable ["agh_climbState", "OFF"]) isEqualTo "AT_TOP") exitWith {
    _out set ["error", format ["not on the rope: %1", _u getVariable ["agh_climbState", "OFF"]]];
    _out
};
// Each frame until the let go, the hold as it last stood, so a hold that ends early says how it stood.
bk_holdSeen = [];
bk_longest = -1;
bk_holdEh = addMissionEventHandler ["EachFrame", {
    if (bk_longest >= 0) then { bk_longest = bk_longest max diag_deltaTime };
    if (!isNil "agh_climb_hold") then {
        private _m = agh_climb_hold;
        bk_holdSeen = [_m get "state", _m get "input", _m get "z", _m get "bottomZ", _m get "topZ", _m get "ground",
            lifeState (_m get "unit"), alive (_m get "unit"), diag_frameNo];
    };
}];
private _speed = agh_speedDown;
agh_speedDown = 5;
bk_longest = 0;
private _fast = [_u, "down", (((getPosASL _u) select 2) - _ground) - _height - 1.5, 10] call (_lib get "climb");
agh_speedDown = _speed;
_out set ["fast", _fast + [_u getVariable ["agh_climbState", "OFF"]]];
// The let go, in the frame it is called in: the state and height before it, the clocks, and OFF after it.
bk_letGoAt = createHashMap;
private _letGo = {
    bk_letGoAt set ["state", _this getVariable ["agh_climbState", "OFF"]];
    bk_letGoAt set ["z", (getPosASL _this) select 2];
    bk_letGoAt set ["t", diag_tickTime];
    bk_letGoAt set ["g", time];
    if ((bk_letGoAt get "state") isNotEqualTo "OFF") then { [_this] call agh_fnc_letGo };
    bk_letGoAt set ["off", (_this getVariable ["agh_climbState", ""]) isEqualTo "OFF"];
};
private _last = [_u, "down", (((getPosASL _u) select 2) - _ground) - _height, 10, [{}, _letGo] select (_wait == 0)] call (_lib get "climb");
_out set ["longest", bk_longest call _r];
bk_longest = -1;
_out set ["fps", diag_fps call _r];
_out set ["last", _last + [_u getVariable ["agh_climbState", "OFF"]]];
if (_wait != 0) then {
    if (_wait == 1) then {
        private _f = diag_frameNo;
        waitUntil { diag_frameNo > _f };
    } else {
        private _s = diag_tickTime;
        waitUntil { diag_tickTime - _s >= _wait };
    };
    _u call _letGo;
};
removeMissionEventHandler ["EachFrame", bk_holdEh];
_out set ["hold", bk_holdSeen + [diag_frameNo]];
if !("z" in bk_letGoAt) exitWith {
    _out set ["error", "the let go did not run"];
    _out
};
if ((bk_letGoAt get "state") isEqualTo "OFF") exitWith {
    _out set ["error", format ["off the rope before the let go, %1 m up", ((bk_letGoAt get "z") - _ground) call _r]];
    _out
};
_out set ["state", bk_letGoAt get "state"];
private _z0 = bk_letGoAt get "z";
_out set ["height", (_z0 - _ground) call _r];
private _t0 = bk_letGoAt get "t";
private _g0 = bk_letGoAt get "g";
_out set ["off", bk_letGoAt get "off"];
waitUntil { (_z0 - ((getPosASL _u) select 2)) >= 0.05 || { diag_tickTime - _t0 > 2 } };
_out set ["lower", [(diag_tickTime - _t0) call _r, -1] select ((_z0 - ((getPosASL _u) select 2)) < 0.05)];
_out set ["real", (diag_tickTime - _t0) call _r];
_out set ["game", (time - _g0) call _r];
_t = diag_tickTime;
waitUntil { [_u] call (_lib get "landed") || { diag_tickTime - _t > 15 } };
_out set ["rest", [(((getPosASL _u) select 2) - _ground) call _r, -1] select !([_u] call (_lib get "landed"))];
[_u] call (_lib get "heal");
_out
