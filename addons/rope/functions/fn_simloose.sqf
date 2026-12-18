// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [hook, itemClass, originASL] call agh_fnc_simLoose, on a machine with a player that sees a thrown or fired hook
// leave the hand or the muzzle: the loose rope this machine steps at it (ROPE-11, C18). As long as the item's
// rope, AGH_PHYS_PER_METRE points a metre, its first point held to the hook this machine draws and the rest
// loose, laid in a coil of 0.15 m round the point the hook left from, so its loose end starts there; slowed by
// the air alone while the hook flies. It follows the hook, then the missed hook the server puts down where it
// touched (agh_fnc_simStep), lies with it, and goes when the hook is picked up or the rope of a catch takes its
// place (agh_fnc_simAnchor). Nothing is told to any other machine.
#include "..\script_component.hpp"

params ["_hook", "_item", "_origin"];
if (!hasInterface || { isNull _hook }) exitWith {};
private _length = [agh_ropeLengthShort, agh_ropeLengthLong] select (getText (configFile >> "CfgMagazines" >> _item >> "agh_version") == "long");
private _n = (round (_length * AGH_PHYS_PER_METRE)) max 4;
private _sp = _length / _n;
private _at = getPosASLVisual _hook;
private _pts = [_at];
for "_i" from 1 to _n do {
    private _a = deg (_i * 0.9);
    _pts pushBack (_at vectorAdd [0.15 * sin _a, 0.15 * cos _a, -0.008 * _i]);
};
private _lens = [];
for "_i" from 1 to _n do { _lens pushBack _sp };
private _r = [_pts, _lens, AGH_PHYS_WEIGHT * _sp] call agh_fnc_physMake;
(_r get "winv") set [0, 0];
(_r get "rad") set [0, AGH_PHYS_HOOK_RADIUS];
private _damp = _r get "damp";
{ _damp set [_forEachIndex, AGH_PHYS_AIR_DAMPING] } forEach _damp;

agh_sim_count = agh_sim_count + 1;
private _key = format ["loose:%1", agh_sim_count];
private _e = createHashMapFromArray [
    ["kind", "loose"], ["obj", _hook], ["rope", _r], ["sp", _sp], ["length", _length], ["origin", _origin],
    ["world", [_origin, _length + 5] call agh_fnc_physCells],
    ["acc", 0], ["awake", true], ["objs", []], ["last", _at], ["lostAt", -1], ["landed", false], ["held", false],
    ["ranOut", false], ["steps", 0], ["frames", 0], ["ms", 0], ["msMost", 0]
];
agh_sim set [_key, _e];
_hook setVariable ["agh_looseRope", +_pts];
[_e] call agh_fnc_simDraw;
[objNull] call agh_fnc_simWake;
_key
