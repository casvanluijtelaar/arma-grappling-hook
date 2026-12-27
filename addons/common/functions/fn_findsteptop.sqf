// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] call agh_fnc_findStepTop, on any machine: a top beside or below a climber on a rope that they can
// step off onto (CLB-15): an edge whose lip is within the reach to step off of the unit's feet, 1.0 m across
// the ground, from 0.5 m below them to 1.0 m above (spec/04-functional-requirements.md, section 1), found the
// way a placement finds one (PLC-01). It looks the way the unit faces and 30, 60 and 90 degrees to each side:
// down rays every 0.15 m out find the first top within those heights, and from 0.15 m in on that top the
// walk back toward the climber decides the lip with the top, the drop and the host of the edge check
// (agh_fnc_edgeWalk, ROPE-03 parts 1 to 3). Over a floor that runs on level around the
// climber's feet, at the rope's foot say, there is no lip beside them, and a look out goes on across the floor to the
// first top that rises from it. Where the edge drop is more than the highest lip in reach stands above that floor, as
// at the default drop, no top there has its drop, and the climber is offered nothing at once.
// Each ray among many ropes costs the engine a look at every object they are drawn with (docs/climbing.md,
// "Climbing over and stepping off"), so the look casts the fewest it can and does little else for each. Returns
// [found, lipASL, inward], inward being the direction from the lip onto the top in degrees.
#include "..\script_component.hpp"

params ["_unit"];
agh_edge_ignore = _unit;
private _f = getPosASL _unit;
private _face = getDir _unit;
private _best = [false, [], 0];
private _on = attachedTo _unit;
// The top of each down ray, and the way from it to its foot.
private _chest = _f vectorAdd [0, 0, 1.05];
private _down = [0, 0, -1.6];
// The floor around the feet: a level surface under them, and within 0.15 m of its height, the walk's level step, 0.3 m
// out on every side, as far as a walk from the first ray of a look out goes. A person or a weapon lying there is no
// surface to step on (ROPE-03 part 3) and is looked past.
private _floorAt = {
    ((lineIntersectsSurfaces [_this, _this vectorAdd _down, _unit, _on, true, 16, "GEOM", "VIEW"])
        select { ((_x select 1) select 2) >= 0 && { !(IS_DRAWN(_x)) } && { !(IS_LOOSE(_x)) } }) param [0, []]
};
private _under = _chest call _floorAt;
private _floorZ = (_under param [0, [0, 0, -1e9]]) select 2;
private _onFloor = _under isNotEqualTo [] && { ((_under select 1) select 2) >= agh_edgeTopNormal } && {
    [0, 45, 90, 135, 180, 225, 270, 315] findIf {
        private _h = (_chest vectorAdd [0.3 * sin _x, 0.3 * cos _x, 0]) call _floorAt;
        _h isEqualTo [] || { ((_h select 1) select 2) < agh_edgeTopNormal } || { abs (((_h select 0) select 2) - _floorZ) > 0.15 }
    } == -1
};
// The highest lip in reach is 1.0 m above the feet.
if (_onFloor && { (_f select 2) + 1.0 - _floorZ < agh_edgeDrop }) exitWith {
    agh_edge_ignore = objNull;
    _best
};
{
    private _d = _face + _x;
    private _u = [sin _d, cos _d, 0];
    private _out = _u vectorMultiply 0.15;
    private _p = _chest;
    private _h = [];
    private _found = false;
    // The height the floor around the feet has got to on the way out, or far below where there is none.
    private _level = [-1e9, _floorZ] select _onFloor;
    for "_r" from 0.15 to 1.35 step 0.15 do {
        _p = _p vectorAdd _out;
        // A surface that faces down, the underside of an overhang the ray starts in, is passed by: the top
        // under a low overhang is found, and the room check, not the look, refuses it (CLB-08).
        _h = lineIntersectsSurfaces [_p, _p vectorAdd _down, _unit, _on, true, 16, "GEOM", "VIEW"];
        if (_h isNotEqualTo [] && {
            _h = (_h select { ((_x select 1) select 2) >= 0 && { !(IS_DRAWN(_x)) } && { !(IS_LOOSE(_x)) } }) param [0, []];
            _h isNotEqualTo [] && { ((_h select 1) select 2) >= agh_edgeTopNormal } && {
                private _z = (_h select 0) select 2;
                private _goesOn = abs (_z - _level) <= 0.15;
                if (_goesOn) then { _level = _z };
                !_goesOn
            }
        }) exitWith {
            private _in = (_h select 0) vectorAdd (_u vectorMultiply 0.15);
            private _h2 = [_in vectorAdd [0, 0, 0.3], _in vectorAdd [0, 0, -0.3]] call agh_fnc_edgeRay;
            private _start = [_h select 0, _h2 select 0] select (_h2 isNotEqualTo []);
            private _w = [_start, _u vectorMultiply -1, _r + 0.3, true] call agh_fnc_edgeWalk;
            // The walk's probes start the catch height above the top; under an overhang lower than that they
            // start in it and the walk finds no lip. Then a walk close over the top, its probes 0.25 m above
            // it, takes the lip where the top ends in the drop, so that the room check decides the
            // overhang (CLB-08).
            if !(_w select 0) then {
                private _back = _u vectorMultiply -1;
                private _z = _start select 2;
                for "_s" from 0.05 to (_r + 0.3) step 0.05 do {
                    private _q = _start vectorAdd (_back vectorMultiply _s);
                    private _hq = [[_q select 0, _q select 1, _z + 0.25], [_q select 0, _q select 1, _z - 0.3]] call agh_fnc_edgeRay;
                    if (_hq isEqualTo []) exitWith {
                        private _l = _start vectorAdd (_back vectorMultiply (_s - 0.05));
                        // A top as deep as the top-depth setting within the drop setting below makes the lip a step
                        // and no edge here too (ROPE-03 part 2).
                        private _o = _l vectorAdd (_back vectorMultiply (agh_edgeTopDepth + 0.05));
                        private _ho = [[_o select 0, _o select 1, _z + 0.25], [_o select 0, _o select 1, _z - agh_edgeDrop]] call agh_fnc_edgeRay;
                        if (_ho isEqualTo [] || { ((_ho select 1) select 2) < agh_edgeTopNormal }) then {
                            _w = [true, "", [_l select 0, _l select 1, _z], objNull];
                        };
                    };
                    if (((_hq select 1) select 2) < agh_edgeTopNormal || { abs (((_hq select 0) select 2) - _z) > 0.1 }) exitWith {};
                    _z = (_hq select 0) select 2;
                };
            };
            if (_w select 0) then {
                private _lip = _w select 2;
                private _dz = (_lip select 2) - (_f select 2);
                // The climber reaches the lip only if nothing lies between their chest and the air above it: a
                // down ray that starts inside a hollow object, a container beside the rope, finds its floor
                // through its wall, and the wall is in the way.
                private _seen = ((lineIntersectsSurfaces [_f vectorAdd [0, 0, 1.05], _lip vectorAdd [0, 0, 0.25], _unit, attachedTo _unit, true, 2, "GEOM", "VIEW"])
                    select { isNull (_x select 2) || { ((getModelInfo (_x select 2)) select 0) isNotEqualTo "rope.p3d" } }) isEqualTo [];
                if (_seen && { ([_lip select 0, _lip select 1] distance2D _f) <= 1.0 } && { _dz >= -0.5 } && { _dz <= 1.0 }) then {
                    // Inward is the way onto the top square to its edge: against the face below the lip where a
                    // ray just under it meets one, so that a lip found looking askew, beside a corner, gets
                    // its room checked across the top and not into the corner's other wall; else the look's way.
                    private _fo = _lip vectorAdd [0, 0, -0.1];
                    private _hf = ((lineIntersectsSurfaces [_fo vectorAdd (_u vectorMultiply -0.4), _fo vectorAdd (_u vectorMultiply 0.3), _unit, attachedTo _unit, true, 2, "GEOM", "VIEW"])
                        select { isNull (_x select 2) || { ((getModelInfo (_x select 2)) select 0) isNotEqualTo "rope.p3d" } }) param [0, []];
                    private _inward = _d;
                    if (_hf isNotEqualTo [] && { abs (((_hf select 1) select 2)) < 0.5 }) then {
                        private _n = _hf select 1;
                        _inward = (-(_n select 0)) atan2 (-(_n select 1));
                    };
                    _best = [true, _lip, (_inward + 360) mod 360];
                    _found = true;
                };
            };
        };
    };
    if (_found) exitWith {};
} forEach [0, -30, 30, -60, 60, -90, 90];
agh_edge_ignore = objNull;
_best
