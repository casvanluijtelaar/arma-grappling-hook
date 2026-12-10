// @check US-072 A climber slides down and climbs back up through a ledge the rope runs through, and stays on the rope
// @tags backend backend-m03 backend-climb US-072 CLB-14 CLB-10 M02-003
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-072 5, CLB-14 and CLB-10, finding M02-003. A 1 m cube sticks out of the stack's face from 10 m to 11 m
// above the ground, below the long rope A, whose line runs through it. p1 gets on at the top and slides to
// 3 m above the ground: it passes the cube as the rope does and stays on the rope all the way, each frame
// logged on its own machine. It then climbs back up through the cube to 13 m above the ground, still on.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _ground = _scene get "ground";
private _onTop = _scene get "onTopA";
// The face is the stack's south side; the cube's north half is in the stack, its south half sticks out.
private _cube = ["Land_VR_Shape_01_cube_1m_F", [_onTop select 0, (_onTop select 1) - 0.6, _ground + 10.5], 0] call skd_fnc_create;
_cube enableSimulationGlobal false;
_cube setPosASL [_onTop select 0, (_onTop select 1) - 0.6, _ground + 10.5];
private _bb = [_cube modelToWorldWorld ((boundingBoxReal _cube) select 0), _cube modelToWorldWorld ((boundingBoxReal _cube) select 1)];
["the cube's corners", _bb] call skd_fnc_evidence;
private _a = ["p1", "agh_placed_long", _onTop, 180] call (bk_rope get "place");
[{ if (!isNil "bk_ledgeEh") then { removeMissionEventHandler ["EachFrame", bk_ledgeEh]; bk_ledgeEh = nil } }, [], "p1"] call skd_fnc_cleanup;

["the rope's line runs through the cube", {
    private _line = [_a] call agh_fnc_ropeLine;
    private _top = _line select 0;
    private _y = _top select 1;
    ["the rope's top", _top] call skd_fnc_evidence;
    [(_y > ((_bb select 0) select 1) min ((_bb select 1) select 1)) && { _y < ((_bb select 0) select 1) max ((_bb select 1) select 1) }, "==", true, "the rope's line runs through the cube"] call skd_fnc_expect;
}] call skd_fnc_step;

private _ride = {
    params ["_what", "_input", "_toZ"];
    private _r = ["p1", {
        params ["_u", "_a", "_input", "_toZ"];
        private _s = call skd_lib_backend_swing;
        if (isNil "agh_climb_hold") then { [_u, _a] call (_s get "getOn") };
        if (isNil "agh_climb_hold") exitWith { [false, [], 0] };
        bk_ledgeLog = [];
        bk_ledgeEh = addMissionEventHandler ["EachFrame", {
            bk_ledgeLog pushBack [[agh_climb_hold get "state", "gone"] select (isNil "agh_climb_hold"), (getPosASL player) apply { round (_x * 100) / 100 }];
        }];
        private _up = agh_speedUp;
        agh_speedUp = 1;
        [_u, _input] call agh_fnc_setClimbInput;
        private _t = diag_tickTime;
        waitUntil {
            isNil "agh_climb_hold"
            || { [((getPosASL _u) select 2) <= _toZ, ((getPosASL _u) select 2) >= _toZ] select (_input isEqualTo "up") }
            || { diag_tickTime - _t > 60 }
        };
        agh_speedUp = _up;
        if (!isNil "agh_climb_hold") then { [_u, "none"] call agh_fnc_setClimbInput };
        removeMissionEventHandler ["EachFrame", bk_ledgeEh];
        bk_ledgeEh = nil;
        private _off = bk_ledgeLog findIf { (_x select 0) in ["gone", "OFF"] };
        [!isNil "agh_climb_hold", bk_ledgeLog select [(_off - 4) max 0, 8], (getPosASL _u) select 2]
    }, [_p1, _a, _input, _toZ], 90] call skd_fnc_on;
    [format ["%1: on the rope, the frames around any leaving, feet height", _what], _r] call skd_fnc_evidence;
    [_r select 0, "==", true, format ["%1, p1 stays on the rope", _what]] call skd_fnc_expect;
    [abs ((_r select 2) - _toZ), "<", 0.5, format ["%1, p1 gets where it was going", _what]] call skd_fnc_expect;
};

["p1 gets on at the top and slides through the cube to 3 m above the ground", {
    ["sliding down", "slide", _ground + 3] call _ride;
}] call skd_fnc_step;

["p1 climbs back up through the cube to 13 m above the ground", {
    ["climbing up", "up", _ground + 13] call _ride;
}] call skd_fnc_step;

["p1 climbs down, lets go and retrieves the rope", {
    ["p1", {
        private _s = call skd_lib_backend_swing;
        [player, (agh_climb_hold get "lenMax") - 1] call (_s get "toLen");
        _this call (call skd_lib_backend_rope get "keepAlive");
        [player] call agh_fnc_letGo;
        true
    }, [_p1], 60] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _onTop, 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
