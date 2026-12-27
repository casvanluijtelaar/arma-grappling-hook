// @check CLB-15 With an edge drop of 0.5 m a climber at the rope's foot finds a 1 m high top beside them, and at the default drop finds none
// @tags backend backend-m06 backend-climb CLB-15 US-071 M06-011
// @setups sp-cba
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-15, ROPE-03 part 2, finding M06-011. Two 1 m cubes stand on the ground, their near side 0.7 m to the right of
// p1 on the long rope A. The look (agh_fnc_findStepTop) is called with p1's feet at the foot and 0.2, 0.4 and 0.6 m up,
// with a rifle lying at the rope's foot, as a player who fell there leaves one, which is no top and hides none, and
// with agh_edgeDrop at 0.5 m on p1's machine; at 1.5 m, the default, the cubes' tops have no drop and none is found.

call skd_lib_backend_rope;
call skd_lib_backend_swing;
call (bk_rope get "cleanup");
call (bk_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _ground = _scene get "ground";
private _onTop = _scene get "onTopA";
["p1", { bk_drop = agh_edgeDrop; true }] call skd_fnc_on;
[{ if (!isNil "bk_drop") then { agh_edgeDrop = bk_drop; bk_drop = nil } }, [], "p1"] call skd_fnc_cleanup;
[{ if (!isNil "bk_rifle") then { deleteVehicle bk_rifle; bk_rifle = nil } }, [], "server"] call skd_fnc_cleanup;

private _a = ["p1", "agh_placed_long", _onTop, 180] call (bk_rope get "place");
["p1 gets on at the rope's foot, two cubes 0.7 m to its right", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    private _on = ["p1", { params ["_a"]; [player, _a] call (call skd_lib_backend_swing get "getOn") }, [_a], 30] call skd_fnc_on;
    [_on, "==", true, "p1 is on its rope"] call skd_fnc_expect;
    private _feet = ["p1", { getPosASL player }] call skd_fnc_on;
    {
        private _at = [(_feet select 0) + 1.2, (_feet select 1) + _x, _ground];
        private _cube = ["Land_VR_Shape_01_cube_1m_F", _at, 0] call skd_fnc_create;
        _cube enableSimulationGlobal false;
        _cube setPosASL _at;
    } forEach [-0.5, 0.5];
    // Made and filled in one go: the game removes a weapon holder that is empty.
    ["server", {
        params ["_at"];
        bk_rifle = createVehicle ["WeaponHolderSimulated", ASLToAGL _at, [], 0, "CAN_COLLIDE"];
        bk_rifle addWeaponCargoGlobal ["arifle_MX_F", 1];
        bk_rifle enableSimulationGlobal false;
        bk_rifle setPosASL _at;
        true
    }, [[_feet select 0, (_feet select 1) - 0.4, _ground + 0.2]]] call skd_fnc_on;
    ["p1", {
        params ["_feet"];
        private _p = [_feet select 0, (_feet select 1) - 0.3];
        ((lineIntersectsSurfaces [_p + [(_feet select 2) + 1.05], _p + [(_feet select 2) - 0.5], player, objNull, true, 16, "GEOM", "VIEW"])
            findIf { (_x select 2) isKindOf "WeaponHolderSimulated" }) >= 0
    }, "a rifle lies 0.3 m from p1's feet, where a ray down meets it", 10, [_feet]] call skd_fnc_waitUntil;
    ["p1", {
        params ["_feet", "_ground"];
        private _p = [(_feet select 0) + 1.2, (_feet select 1) + 0.3];
        private _h = lineIntersectsSurfaces [_p + [_ground + 3], _p + [_ground - 1], player, objNull, true, 1, "GEOM", "VIEW"];
        _h isNotEqualTo [] && { abs ((((_h select 0) select 0) select 2) - _ground - 1) < 0.1 }
    }, "p1 has the cubes, 1 m high", 20, [_feet, _ground]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["the look finds the cubes' top from the foot up at a drop of 0.5 m, and not at 1.5 m", {
    {
        private _r = ["p1", {
            params ["_up"];
            if (_up > 0) then { [player, (agh_climb_hold get "lenMax") - _up] call (call skd_lib_backend_swing get "toLen") };
            private _out = [];
            isNil {
                {
                    agh_edgeDrop = _x;
                    _out pushBack ([player] call agh_fnc_findStepTop);
                } forEach [0.5, 1.5];
                agh_edgeDrop = bk_drop;
            };
            [(getPosASL player) select 2, _out]
        }, [_x], 40] call skd_fnc_on;
        _r params ["_z", "_looks"];
        [format ["%1 m up: the feet above the ground, the looks at 0.5 m and 1.5 m", _x], [_z - _ground, _looks]] call skd_fnc_evidence;
        [abs (_z - _ground - _x), "<", 0.15, format ["p1's feet are %1 m up", _x]] call skd_fnc_expect;
        [(_looks select 0) select 0, "==", true, format ["%1 m up, a drop of 0.5 m has the cube's top found", _x]] call skd_fnc_expect;
        private _lip = (_looks select 0) select 1;
        [_lip isNotEqualTo [] && { abs ((_lip select 2) - _ground - 1) < 0.1 }, "==", true, format ["%1 m up, the lip is the cube's top", _x]] call skd_fnc_expect;
        [(_looks select 1) select 0, "==", false, format ["%1 m up, a drop of 1.5 m has none found", _x]] call skd_fnc_expect;
    } forEach [0, 0.2, 0.4, 0.6];
}] call skd_fnc_step;

["p1 lets go", {
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
}] call skd_fnc_step;
