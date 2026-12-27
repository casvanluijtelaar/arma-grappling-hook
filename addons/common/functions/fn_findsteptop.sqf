// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, from] call agh_fnc_findStepTop, on any machine: a top beside or below a climber on a rope that they can
// step off onto (CLB-15): an edge whose lip is within the reach to step off of the unit's feet, 1.0 m across
// the ground, from 0.5 m below them to 1.0 m above (spec/04-functional-requirements.md, section 1), found the
// way a placement finds one (PLC-01). It looks the way the unit faces and 30, 60 and 90 degrees to each side:
// down rays 0.15 m apart find the first top within those heights, and from 0.15 m in on that top the
// walk back toward the climber decides the lip with the top, the drop and the host of the edge check
// (agh_fnc_edgeWalk, ROPE-03 parts 1 to 3).
// Each ray among many ropes costs the engine a look at every object they are drawn with, and a walk casts some 30
// (docs/climbing.md, "Climbing over and stepping off"), so the look casts the fewest it can. The down rays
// reach the edge drop below the lowest top in reach, so they also tell where nothing drops away: a top from which every
// surface back to the climber and past them lies less than the drop below, a floor or a kerb on it, has no lip, and the
// look goes on across it to the next top that rises.
// from is the way, 0 to 6, a look with a budget starts at, as the climber's machine looks twice a second
// (agh_fnc_holdFrame): it stops before the rays or the walk that would take it over the budget (PERF-02), and the
// next look goes on from there. Beside a few ropes the budget holds every way, among 20 one walk. Without it the look takes in every way, as a press of climb over and the server do.
// Returns [found, lipASL, inward, next], inward being the direction from the lip onto the top in degrees, and next the
// way the next look starts at: the one that found a top, the one this look stopped at, or the first.
#include "..\script_component.hpp"

params ["_unit", ["_from", -1]];
private _f = getPosASL _unit;
private _face = getDir _unit;
private _best = [false, [], 0, 0];
private _on = attachedTo _unit;
private _chest = _f vectorAdd [0, 0, 1.05];
private _down = [0, 0, -1.6 - agh_edgeDrop];
private _lowest = (_f select 2) - 0.55;
// The first surface of a down ray that faces up, or []. A surface that faces down, the underside of an overhang the ray
// starts in, is passed by: the top under a low overhang is found, and the room check, not the look, refuses it (CLB-08).
// A person or a weapon lying there is no surface to step on (ROPE-03 part 3) and is looked past.
private _surface = {
    (_this select { ((_x select 1) select 2) >= 0 && { !(IS_DRAWN(_x)) } && { !(IS_LOOSE(_x)) } }) param [0, []]
};
// Every surface on the ray: the one straight down runs along the held rope, whose pieces would fill any fewer.
private _ray = { [_this, _this vectorAdd _down, _unit, _on, true, -1, "GEOM", "VIEW"] };
// The rays cast so far, and the budget.
private _cast = 4;
private _budget = if (_from < 0) then { 1e9 } else { AGH_LOOK_RAYS({ _x distance2D _unit < 10 } count agh_rope_list) };
// The floor at the rope's foot. Where the highest lip in reach, 1.0 m above the feet, stands less than the drop above
// it, as at the default drop, and it runs on level 0.3 m out on every side, no top there has its drop.
private _under = (lineIntersectsSurfaces (_chest call _ray)) call _surface;
if (_under isNotEqualTo [] && { ((_under select 1) select 2) >= agh_edgeTopNormal } && {
    private _floorZ = (_under select 0) select 2;
    (_f select 2) + 1.0 - _floorZ < agh_edgeDrop && {
        _cast = _cast + 8;
        ((lineIntersectsSurfaces [[0, 45, 90, 135, 180, 225, 270, 315] apply { (_chest vectorAdd [0.3 * sin _x, 0.3 * cos _x, 0]) call _ray }]) findIf {
            private _h = _x call _surface;
            _h isEqualTo [] || { ((_h select 1) select 2) < agh_edgeTopNormal } || { abs (((_h select 0) select 2) - _floorZ) > 0.15 }
        }) == -1
    }
}) exitWith { _best };
agh_edge_ignore = _unit;
// The ways out, and how far out the down rays of each are. A lip is no more than 1.0 m out and
// its top at least 0.15 m deep, so the ray 1.05 m out is the last that meets one. Close in, where the ways out
// lie less than 0.15 m apart, a ray on every second or third of them is enough.
private _ways = [
    [0, [0.15, 0.3, 0.45, 0.6, 0.75, 0.9, 1.05]],
    [-30, [0.45, 0.6, 0.75, 0.9, 1.05]],
    [30, [0.45, 0.6, 0.75, 0.9, 1.05]],
    [-60, [0.3, 0.45, 0.6, 0.75, 0.9, 1.05]],
    [60, [0.3, 0.45, 0.6, 0.75, 0.9, 1.05]],
    [-90, [0.15, 0.45, 0.6, 0.75, 0.9, 1.05]],
    [90, [0.15, 0.45, 0.6, 0.75, 0.9, 1.05]]
] select [_from max 0, 7];
// The surface under the climber and three behind them, the lowest and the highest, where all of them are level.
private _behind = [_under];
{ _behind pushBack (_x call _surface) } forEach (lineIntersectsSurfaces [[120, 180, 240] apply { (_chest vectorAdd [0.3 * sin (_face + _x), 0.3 * cos (_face + _x), 0]) call _ray }]);
private _backLevel = (_behind findIf { _x isEqualTo [] || { ((_x select 1) select 2) < agh_edgeTopNormal } }) == -1;
private _backZ = if (_backLevel) then { _behind apply { (_x select 0) select 2 } } else { [] };
private _backLow = if (_backLevel) then { selectMin _backZ } else { 0 };
private _backHigh = if (_backLevel) then { selectMax _backZ } else { 0 };
private _full = false;
{
    _x params ["_w", "_outs"];
    private _way = _forEachIndex;
    private _d = _face + _w;
    private _u = [sin _d, cos _d, 0];
    if (_way > 0 && { _cast + count _outs > _budget }) exitWith { _best set [3, _from + _way] };
    private _met = lineIntersectsSurfaces [_outs apply { (_chest vectorAdd (_u vectorMultiply _x)) call _ray }];
    _cast = _cast + count _outs;
    private _found = false;
    // What lies between the climber and the ray: whether there is a surface all the way, the lowest and the highest level
    // one, and the lowest steep one, such as a rounded rim.
    private _level = _backLevel;
    private _low = _backLow;
    private _high = _backHigh;
    private _steep = 1e9;
    // How far out each ray so far is, and the height of the surface it meets, of any slope.
    private _inner = [[0, if (_under isEqualTo []) then { -1e9 } else { (_under select 0) select 2 }]];
    // The height of the floor or kerb the look goes on across, or far below where there is none.
    private _across = if (_backLevel) then { (_under select 0) select 2 } else { -1e9 };
    {
        private _r = _x;
        private _h = (_met select _forEachIndex) call _surface;
        private _isLevel = _h isNotEqualTo [] && { ((_h select 1) select 2) >= agh_edgeTopNormal };
        private _hz = if (_isLevel) then { (_h select 0) select 2 } else { -1e9 };
        if (_isLevel) then { _low = _low min _hz; _high = _high max _hz } else {
            if (_h isEqualTo []) then { _level = false } else { _steep = _steep min ((_h select 0) select 2) };
        };
        private _top = _isLevel && { _hz >= _lowest };
        if (_top && { _level } && { _high - _low < agh_edgeDrop } && { _steep >= _high - 0.3 }) then {
            // No surface drops away between here and the climber: a walk takes a fall of 0.3 m and less in its stride. Only the top of a railing thinner than the rays are
            // apart could be a lip there, and it stands the drop above the floor: one ray at that height finds it.
            if (abs (_hz - _across) > 0.15) then {
                private _a = [(_f select 0) + _r * (_u select 0), (_f select 1) + _r * (_u select 1), (_hz + 0.1) max (_low + agh_edgeDrop - 0.05)];
                private _b = _a vectorAdd (_u vectorMultiply (-0.3 - _r));
                _top = EDGE_RAY(_a,_b) isNotEqualTo [];
                _cast = _cast + 1;
            } else { _top = false };
            if !(_top) then { _across = _hz };
        };
        if (_top) exitWith {
            // The first way of a look always gets its walk, so that no look stops where it started.
            if (_way > 0 && { _cast + AGH_WALK_RAYS > _budget }) exitWith { _full = true };
            _cast = _cast + AGH_WALK_RAYS;
            // The lip lies before the nearest ray on the way back that finds the drop, so the walk goes no further.
            private _reach = _r + 0.3;
            {
                if ((_x select 1) <= _hz - agh_edgeDrop) then { _reach = _r - (_x select 0) + 0.2 };
            } forEach _inner;
            private _in = (_h select 0) vectorAdd (_u vectorMultiply 0.15);
            private _h2 = [_in vectorAdd [0, 0, 0.3], _in vectorAdd [0, 0, -0.3]] call agh_fnc_edgeRay;
            private _start = [_h select 0, _h2 select 0] select (_h2 isNotEqualTo []);
            private _w = [_start, _u vectorMultiply -1, _reach, true] call agh_fnc_edgeWalk;
            // The walk's probes start the catch height above the top; under an overhang lower than that they
            // start in it and the walk finds no lip. Then a walk close over the top, its probes 0.25 m above
            // it, takes the lip where the top ends in the drop, so that the room check decides the
            // overhang (CLB-08).
            if !(_w select 0) then {
                private _back = _u vectorMultiply -1;
                private _z = _start select 2;
                for "_s" from 0.05 to _reach step 0.05 do {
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
                    _best = [true, _lip, (_inward + 360) mod 360, (_from max 0) + _way];
                    _found = true;
                };
            };
        };
        _inner pushBack [_r, if (_h isEqualTo []) then { -1e9 } else { (_h select 0) select 2 }];
    } forEach _outs;
    if (_full) exitWith { _best set [3, _from + _way] };
    if (_found) exitWith {};
} forEach _ways;
agh_edge_ignore = objNull;
_best
