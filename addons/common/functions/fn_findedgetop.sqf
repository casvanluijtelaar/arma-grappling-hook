// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, state, units] call agh_fnc_findEdgeTop: the placement scan of a placed hook (PR-05 step 3, PLC-01):
// an edge whose lip is within the placing reach of the unit's feet: 1.5 m horizontally, from 0.5 m below them
// to 0.5 m or the catch height above them, whichever is higher, so the lip may be the top of a railing, parapet
// or sill the unit stands behind (spec/04-functional-requirements.md, section 1). It looks the way the unit
// faces and 30 and 60 degrees to each side, and walks from the top under the feet as a dragged hook goes
// (agh_fnc_edgeWalk). Returns [found, lipASL, facing], facing being the direction out over the drop in
// degrees.
// The server scans in one go, with the unit alone. The player's own machine scans a part a frame (agh_fnc_placeLook): it
// gives state, an array that is [] at the start, and units, as agh_fnc_edgeWalk takes them, and calls again while the
// scan returns []. The scan is of where the unit stood and faced at its start.
#include "..\script_component.hpp"

params ["_unit", ["_state", []], ["_units", 1e6]];
agh_edge_ignore = _unit;
if (_state isEqualTo []) then {
    private _f = getPosASL _unit;
    private _h = [_f vectorAdd [0, 0, 0.2], _f vectorAdd [0, 0, -0.5]] call agh_fnc_edgeRay;
    // The top under the feet is where the hook lies, so its host holds as a landing's does (ROPE-03, part 3).
    private _ok = _h isNotEqualTo [] && { [[_h select 3, _h select 2] select (isNull (_h select 3))] call agh_fnc_isEdgeHost };
    // The directions still to walk, and the state of the walk under way.
    _state append [_f, getDir _unit, _h, [[], [0, -30, 30, -60, 60]] select _ok, []];
};
_state params ["_f", "_facing", "_h", "_turns", "_walk"];
private _best = [false, [], 0];
// Heights against the catch height are judged to 0.05 m (ROPE-03).
private _above = 0.5 max (agh_edgeCatchHeight + 0.05);
while { _turns isNotEqualTo [] } do {
    if (_units <= 0) exitWith { _best = [] };
    private _d = _facing + (_turns select 0);
    private _r = [_h select 0, [sin _d, cos _d, 0], 1.5, ((_h select 1) select 2) >= agh_edgeTopNormal, _walk, _units] call agh_fnc_edgeWalk;
    if (_r isEqualTo []) exitWith { _best = [] };
    _turns deleteAt 0;
    _walk resize 0;
    // A scan in parts ends its part with a walk.
    if (_units < 1e6) then { _units = 0 };
    private _dz = if (_r select 0) then { ((_r select 2) select 2) - (_f select 2) } else { 0 };
    if ((_r select 0) && { _dz >= -0.5 } && { _dz <= _above }) exitWith { _best = [true, _r select 2, (_d + 360) mod 360] };
};
agh_edge_ignore = objNull;
_best
