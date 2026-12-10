// @check PR-07 A climber who reaches the ground in one long frame stands on it, not in the air
// @tags backend backend-m00 backend-climb PR-07 US-009 CLB-02
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The hold moves the climber by the speed times the frame's time, and a frame counts at most AGH_MAX_STEP,
// 0.05 s (US-074). A frame that lasts long, as when the game stalls for a moment, so carries the climb at
// most 0.25 m at 5 m/s or 0.75 m at 15 m/s, and the frames after it carry the climber on down the rope
// until the ground below the feet ends the hold. p1 climbs down to 3 m above the ground at 5 m/s, one frame
// then stalls, and the climb goes on at the stall's speed: in the frame the hold ends p1 stands on the
// ground, unhurt, and never falls from where a frame left it (US-009, CLB-02: no fall the player did not
// choose). In singleplayer the stall lasts 0.5 s or 1.5 s at 5 m/s. On a dedicated server the hold runs on
// p1, the climber's own machine, and the server frees the rope; there the stall lasts 0.5 s at 5 m/s or at
// 15 m/s, since a game client runs at about 19 frames a second while its window is not shown and a frame of
// 1.5 s takes its rate over 5 s under the health watch's floor of 10 (run r-20261208-221759-3).

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

private _dedicated = (call skd_fnc_setup) get "mode" == "dedicated";
{
    _x params ["_stall", "_stallSpeed"];
    [format ["one frame of %1 s at %2 m/s, 3 m above the ground, ends the hold on the ground", _stall, _stallSpeed], {
        // The way down to 3 m runs at 5 m/s, so a frame of the machine's own over 0.1 s carries it more
        // than 0.5 m past 3 m before the forced frame. Such a try is made again from the top, at most three
        // times, and the forced frame is still held to 3 m. Every try is kept as evidence.
        private _tries = [];
        private _r = createHashMap;
        for "_try" from 1 to 3 do {
        ["p1", _scene get "onTopA", 180] call skd_fnc_place;
        _r = ["p1", {
            params ["_u", "_a", "_ground", "_stall", "_stallSpeed"];
            private _lib = call skd_lib_backend_rope;
            private _out = createHashMap;
            [_u, _a] call agh_fnc_getOn;
            private _t = diag_tickTime;
            waitUntil { (_u getVariable ["agh_climbState", "OFF"]) isEqualTo "AT_TOP" || { diag_tickTime - _t > 10 } };
            if !((_u getVariable ["agh_climbState", "OFF"]) isEqualTo "AT_TOP") exitWith {
                _out set ["error", "not on the rope"];
                _out
            };
            private _speed = agh_speedDown;
            agh_speedDown = 5;
            bk_downLongest = 0;
            private _downEh = addMissionEventHandler ["EachFrame", { bk_downLongest = bk_downLongest max diag_deltaTime }];
            [_u, "down", (((getPosASL _u) select 2) - _ground) - 3, 10] call (_lib get "climb");
            removeMissionEventHandler ["EachFrame", _downEh];
            _out set ["before", (((getPosASL _u) select 2) - _ground) call (_lib get "r")];
            _out set ["downLongest", bk_downLongest call (_lib get "r")];
            // The first frame lasts the stall; each frame after it, until the hold ends, keeps the height,
            // and the frame the climb state reads OFF keeps the height the hold left p1 at.
            bk_stall = [_u, _stall, _ground, false, -1, []];
            bk_stallEh = addMissionEventHandler ["EachFrame", {
                bk_stall params ["_u", "_stall", "_ground", "_done"];
                if (!_done) exitWith {
                    bk_stall set [3, true];
                    private _t = diag_tickTime;
                    for "_i" from 1 to 1e9 do { if (diag_tickTime - _t >= _stall) exitWith {} };
                };
                private _h = ((getPosASL _u) select 2) - _ground;
                (bk_stall select 5) pushBack _h;
                if ((_u getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF") then {
                    bk_stall set [4, _h];
                    removeMissionEventHandler ["EachFrame", _thisEventHandler];
                };
            }];
            agh_speedDown = _stallSpeed;
            [_u, "down"] call agh_fnc_setClimbInput;
            _t = diag_tickTime;
            waitUntil { (bk_stall select 4) >= 0 || { diag_tickTime - _t > 10 } };
            removeMissionEventHandler ["EachFrame", bk_stallEh];
            [_u, "none"] call agh_fnc_setClimbInput;
            agh_speedDown = _speed;
            _out set ["state", _u getVariable ["agh_climbState", ""]];
            _out set ["end", (bk_stall select 4) call (_lib get "r")];
            _out set ["heights", (bk_stall select 5) apply { _x call (_lib get "r") }];
            _t = diag_tickTime;
            waitUntil { [_u] call (_lib get "landed") || { diag_tickTime - _t > 15 } };
            _out set ["rest", [(((getPosASL _u) select 2) - _ground) call (_lib get "r"), -1] select !([_u] call (_lib get "landed"))];
            _out set ["damage", (damage _u) call (_lib get "r")];
            [_u] call (_lib get "heal");
            _out
        }, [_p1, _a, _scene get "ground", _stall, _stallSpeed], 40] call skd_fnc_on;
        _tries pushBack _r;
        if !((_r getOrDefault ["error", ""]) isEqualTo "" && { abs ((_r get "before") - 3) > 0.5 } && { (_r get "downLongest") > 0.1 }) exitWith {};
        ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 5, [_a]] call skd_fnc_waitUntil;
        };
        ["the hold's end", _tries] call skd_fnc_evidence;
        [_r getOrDefault ["error", ""], "==", "", "p1 got on the rope"] call skd_fnc_expect;
        [_r get "before", "~=", [3, 0.5], "p1 climbed down to about 3 m"] call skd_fnc_expect;
        [_r get "state", "==", "OFF", "the hold ends"] call skd_fnc_expect;
        [_r get "end", ">=", 0, "the frame the hold ends is seen"] call skd_fnc_expect;
        [_r get "end", "<", 0.3, "p1 stands on the ground in the frame the hold ends"] call skd_fnc_expect;
        [_r get "rest", "<", 0.3, "p1 comes to rest on the ground"] call skd_fnc_expect;
        [_r get "damage", "==", 0, "p1 is unhurt"] call skd_fnc_expect;
        ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 5, [_a]] call skd_fnc_waitUntil;
    }] call skd_fnc_step;
} forEach ([[[0.5, 5], [1.5, 5]], [[0.5, 5], [0.5, 15]]] select _dedicated);

["p1 retrieves the rope from the top", {
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
