// @check PR-07 A climber who reaches the ground in one long frame stands on it, not in the air
// @tags backend backend-m00 backend-climb PR-07 US-009 CLB-02
// @setups sp-cba sp-cba-ace
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The hold moves the climber by the speed times the frame's time. A frame that lasts long, as when the game
// stalls for a moment, can carry the climber past the bottom of a rope that reaches the ground, which ends
// the hold on the ground. p1 climbs down to 3 m above the ground at 5 m/s, and one frame then lasts 0.5 s or
// 1.5 s, which carries the climb 2.5 m or 7.5 m: in the frame the hold ends p1 stands on the ground, unhurt,
// and never falls from where the last short frame left it (US-009, CLB-02: no fall the player did not choose).

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

{
    private _stall = _x;
    [format ["one frame of %1 s, 3 m above the ground, ends the hold on the ground", _stall], {
        ["p1", _scene get "onTopA", 180] call skd_fnc_place;
        private _r = ["p1", {
            params ["_u", "_a", "_ground", "_stall"];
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
            [_u, "down", (((getPosASL _u) select 2) - _ground) - 3, 10] call (_lib get "climb");
            _out set ["before", (((getPosASL _u) select 2) - _ground) call (_lib get "r")];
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
        }, [_p1, _a, _scene get "ground", _stall], 40] call skd_fnc_on;
        ["the hold's end", _r] call skd_fnc_evidence;
        [_r getOrDefault ["error", ""], "==", "", "p1 got on the rope"] call skd_fnc_expect;
        [_r get "before", "~=", [3, 0.5], "p1 climbed down to about 3 m"] call skd_fnc_expect;
        [_r get "state", "==", "OFF", "the hold ends"] call skd_fnc_expect;
        [_r get "end", ">=", 0, "the frame the hold ends is seen"] call skd_fnc_expect;
        [_r get "end", "<", 0.3, "p1 stands on the ground in the frame the hold ends"] call skd_fnc_expect;
        [_r get "rest", "<", 0.3, "p1 comes to rest on the ground"] call skd_fnc_expect;
        [_r get "damage", "==", 0, "p1 is unhurt"] call skd_fnc_expect;
        ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 5, [_a]] call skd_fnc_waitUntil;
    }] call skd_fnc_step;
} forEach [0.5, 1.5];

["p1 retrieves the rope from the top", {
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
