// @check US-066 Released after a wall walk each way, the climber swings back and comes to rest straight below the rope's top
// @tags backend backend-m04 backend-climb US-066 CLB-11 CLB-14 M02-009
// @setups sp-cba sp-cba-ace
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-066 3, finding M02-009 (docs/climbing.md, "The swing"). p1 hangs at rest on the long rope A with 6 m of
// rope above its hands, walks the wall right until gravity holds it, about 3 m out, holds the key 5 s more
// and releases it; then the same to the left, where the scene stops the walk about 1.1 m out. Each time its
// hands slow to under 0.05 m/s within 15 s and stay so for 1 s, and it is then within 0.1 m across the face
// of straight below the rope's top. Each frame's hands are recorded, and the frames where anything but
// gravity and the damping slowed the swing along the face are counted as evidence.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 gets on from the foot of the face and hangs at rest with 6 m of rope above its hands", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _len = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { -1 };
        [_u, 6] call (_s get "toLen")
    }, [_p1, _a], 60] call skd_fnc_on;
    [_len, "~=", [6, 0.1], "p1 hangs with 6 m of rope above its hands"] call skd_fnc_expect;
}] call skd_fnc_step;

{
    private _way = _x;
    [format ["walked %1 and released, p1 comes to rest straight below the top", _way], {
        private _r = ["p1", {
            params ["_u", "_way"];
            _u setStamina 60;
            agh_climb_hold set ["stamina", 60];
            private _out = agh_climb_hold get "out";
            private _across = [-(_out select 1), _out select 0, 0];
            private _top = agh_climb_hold get "top";
            [_u, _way] call agh_fnc_setSideInput;
            private _t = time;
            waitUntil { (time - _t > 4 && { abs ((agh_climb_hold get "vel") vectorDotProduct _across) < 0.02 }) || { time - _t > 25 } };
            private _t2 = time;
            waitUntil { time - _t2 >= 5 };
            private _side0 = ((agh_climb_hold get "hands") vectorDiff _top) vectorDotProduct _across;
            [_u, "none"] call agh_fnc_setSideInput;
            bk_restLog = [];
            bk_restEh = addMissionEventHandler ["EachFrame", { bk_restLog pushBack [time, agh_climb_hold get "hands", agh_climb_hold get "vel"] }];
            private _t3 = time;
            private _slow = -1;
            waitUntil {
                private _v = vectorMagnitude (agh_climb_hold get "vel");
                if (_v < 0.05) then { if (_slow < 0) then { _slow = time } } else { _slow = -1 };
                (_slow >= 0 && { time - _slow >= 1 }) || { time - _t3 > 20 }
            };
            removeMissionEventHandler ["EachFrame", bk_restEh];
            private _side = ((agh_climb_hold get "hands") vectorDiff _top) vectorDotProduct _across;
            // Frames where the speed across the face fell by more than gravity and the damping can take.
            private _odd = 0;
            for "_i" from 1 to (count bk_restLog - 1) do {
                (bk_restLog select (_i - 1)) params ["_ta", "", "_va"];
                (bk_restLog select _i) params ["_tb", "_hb", "_vb"];
                private _dt = (_tb - _ta) max 0.001;
                private _ga = 9.81 * abs ((((_hb vectorDiff _top) vectorDotProduct _across)) / (6 max 0.1));
                if ((abs (_va vectorDotProduct _across)) - (abs (_vb vectorDotProduct _across)) > (_ga + 0.6 * vectorMagnitude _va) * _dt + 0.01) then { _odd = _odd + 1 };
            };
            [_side0, _side, [time - _t3, _slow - _t3] select (_slow >= 0), count bk_restLog, _odd]
        }, [_p1, _way], 90] call skd_fnc_on;
        ["across the face from below the top when released and at rest, s until it stays slow, frames, frames slowed by more than gravity and the damping", _r] call skd_fnc_evidence;
        [abs (_r select 0), ">", 1, "p1 was walked more than 1 m to the side"] call skd_fnc_expect;
        [_r select 2, "<=", 15, "within 15 s p1 slows to under 0.05 m/s and stays so"] call skd_fnc_expect;
        [abs (_r select 1), "<=", 0.1, "p1 comes to rest within 0.1 m of straight below the top"] call skd_fnc_expect;
    }] call skd_fnc_step;
} forEach ["right", "left"];

["p1 lets go and retrieves the rope", {
    ["p1", { _this call (call skd_lib_backend_rope get "keepAlive"); [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 10] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
