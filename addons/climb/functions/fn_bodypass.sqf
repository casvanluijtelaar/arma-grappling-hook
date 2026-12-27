// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [hold, feetASL] call agh_fnc_bodyPass, on the climber's machine, each frame of a hold: the static objects the
// climber's body is in, which the rope runs over or through, such as a sill or a step in the face the feet walk past,
// are passed through, as the rope does (US-072 criterion 5, CLB-14). A surface over the head or under the feet is not:
// it stops the climb (agh_fnc_swingStep), and one to stand on takes the climber off the rope (CLB-16). The hold puts the unit where the swing has it, and
// the game's own collision pushes a soldier's body out of an object it overlaps, down and to the side, holding it
// there against the hold for as long as the overlap lasts (M17-006). So collision between the unit and each object
// its body is in is turned off for the hold, and turned on again as the hold ends (agh_fnc_holdEnd). The body
// is taken as the soldier's standing height above the feet, AGH_STAND_HEIGHT, on its axis and AGH_BODY_HALF to
// each side along the face and out from it, the soldier's own half width, so a face the body only comes near is not
// one it is in, each line cast up and down, since a ray that begins inside an object
// does not meet it there.
// Among many ropes each ray costs the engine a look at every object they are drawn with, whatever its length
// (docs/climbing.md, "What a climb costs in a frame"), so the lines are cast AGH_PASS_AHEAD past the body both ways, and the
// surfaces they meet are kept: in each frame a surface that has come between the feet and the head is one the body is in.
// They are cast again once the body has gone that far up or down, AGH_PASS_ACROSS across, or AGH_PASS_EVERY has passed.
#include "..\script_component.hpp"

params ["_m", "_feet"];
private _z = _feet select 2;
(_m getOrDefault ["passLook", [[0, 0, -1e9], -1e9, []]]) params ["_at", "_when", "_ahead"];
if (abs (_z - (_at select 2)) > AGH_PASS_AHEAD || { _at distance2D _feet > AGH_PASS_ACROSS } || { time - _when > AGH_PASS_EVERY }) then {
    private _unit = _m get "unit";
    private _out = _m get "out";
    private _side = [-(_out select 1), _out select 0, 0];
    _ahead = [];
    {
        private _a = (_feet vectorAdd _x) vectorAdd [0, 0, -AGH_PASS_AHEAD];
        private _b = (_feet vectorAdd _x) vectorAdd [0, 0, AGH_STAND_HEIGHT + AGH_PASS_AHEAD];
        {
            {
                _x params ["_pos", "", "_o", "_parent"];
                if (!isNull _parent) then { _o = _parent };
                if (!isNull _o && { !(_o isKindOf "AllVehicles") }
                    && { !(((getModelInfo _o) select 0) in ["rope.p3d", "hook_bare.p3d", "hook_bare_fly.p3d"]) }) then {
                    _ahead pushBack [_pos select 2, _o];
                };
            } forEach (lineIntersectsSurfaces [_x select 0, _x select 1, _unit, objNull, true, -1, "GEOM", "NONE", false]);
        } forEach [[_a, _b], [_b, _a]];
    } forEach [[0, 0, 0], _out vectorMultiply AGH_BODY_HALF, _out vectorMultiply -AGH_BODY_HALF, _side vectorMultiply AGH_BODY_HALF, _side vectorMultiply -AGH_BODY_HALF];
    _m set ["passLook", [_feet, time, _ahead]];
};
if (_ahead isEqualTo []) exitWith {};
private _low = _z + 0.05;
private _high = _z + AGH_STAND_HEIGHT;
private _passed = _m getOrDefault ["passed", []];
private _in = _ahead select { (_x select 0) >= _low && { (_x select 0) <= _high } && { !((_x select 1) in _passed) } };
if (_in isEqualTo []) exitWith {};
{
    private _o = _x select 1;
    if !(_o in _passed) then {
        (_m get "unit") disableCollisionWith _o;
        _passed pushBack _o;
    };
} forEach _in;
_m set ["passed", _passed];
