// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_layPose: how a rope nobody is on is drawn (ROPE-01, ROPE-05, ROPE-10), as [points, coil points,
// hook, parts, line, coil's way]:
// the points, ASL, of the rope from the hook's eye to its end, the next ones of the coil that what is left over lies in,
// the bare hook as [position, dir, up], and for each part that can be climbed the indexes of its two ends among the points,
// the hook's first, its corners as drawn, from the top down, the hook's eye for one the hook covers,
// and the indexes of its two ends among the points of the line; the line, the rope's corners as drawn; and the dir and up of a
// ready-made piece of the coil (tools/model_ropes.py), which stands on its head for the spiral to turn as it does here. Worked out once on
// each machine from the state the server shares, so every machine gets the same (MP-01), and kept on the anchor. The rope runs through its corners AGH_LAY_OFF m off what it
// lies on or hangs against. On a lip the hook sits over the edge as agh_fnc_lipHook has it; else it lies flat on the
// surface with its shank the way the rope goes. The points of a straight are AGH_ROPE_SEG apart, the last one that far before
// the corner.
#include "..\script_component.hpp"

params ["_anchor"];
private _pose = _anchor getVariable "agh_rope_laid";
if (!isNil "_pose") exitWith { _pose };
private _corners = _anchor getVariable "agh_corners";
(_anchor getVariable "agh_rope_from") params ["", "", "", "_hookUp", "_endUp"];
private _facing = _anchor getVariable ["agh_facing", 0];
private _first = _corners select 0;
// The way along the ground the rope goes, away from the hook.
private _way = (_corners select -1) vectorDiff _first;
_way set [2, 0];
_way = if (vectorMagnitude _way < 0.05) then { [sin _facing, cos _facing, 0] } else { vectorNormalized _way };
// Off a face the way its climber's back looks, or, for a drop too short to climb, on the side of the drop; off anything
// flatter upward.
private _parts = (_anchor getVariable ["agh_parts", []]) apply {
    _x params ["_top", "_bottom", "_out"];
    private _i = _corners find _top;
    private _j = _corners find _bottom;
    [_i min _j, _i max _j, _out]
};
private _offs = [];
for "_i" from 1 to (count _corners - 1) do {
    private _d = (_corners select _i) vectorDiff (_corners select (_i - 1));
    private _rise = _d select 2;
    if (abs _rise <= 1.2 * vectorMagnitude [_d select 0, _d select 1, 0]) then { _offs pushBack [0, 0, AGH_LAY_OFF]; continue };
    private _part = _parts findIf { _i > (_x select 0) && { _i <= (_x select 1) } };
    _offs pushBack (if (_part >= 0) then {
        private _out = (_parts select _part) select 2;
        [AGH_LAY_OFF * sin _out, AGH_LAY_OFF * cos _out, 0]
    } else { _way vectorMultiply ([AGH_LAY_OFF, -AGH_LAY_OFF] select (_rise > 0)) });
};
private _line = [];
{
    private _a = _offs param [_forEachIndex - 1, _offs param [0, [0, 0, AGH_LAY_OFF]]];
    private _b = _offs param [_forEachIndex, _a];
    if (_forEachIndex == 0) then { _a = _b };
    _line pushBack (_x vectorAdd (if (_a isEqualTo _b) then { _a } else { if (_a vectorDotProduct _b < 0) then { [0, 0, AGH_LAY_OFF] } else { _a vectorAdd _b } }));
} forEach _corners;
// The rope's way off the hook: to the first corner further from it than its shank is long.
private _k = _corners findIf { _x distance _first > AGH_HOOK_CROWN + AGH_HOOK_EYE };
private _to = if (_k < 0) then { _way } else { vectorNormalized ((_corners select _k) vectorDiff _first) };
private _hook = [];
private _eye = [];
if ((_anchor getVariable ["agh_caught", false]) && { (_to select 2) < -0.7 }) then {
    ([_anchor] call agh_fnc_lipHook) params ["_crown", "_up", "_at"];
    _hook = [_crown vectorAdd (_up vectorMultiply AGH_HOOK_CROWN), [cos _facing, -sin _facing, 0], _up];
    _eye = _at;
} else {
    private _up = _to vectorDiff (_hookUp vectorMultiply (_to vectorDotProduct _hookUp));
    if (vectorMagnitude _up < 0.1) then { _up = _way vectorDiff (_hookUp vectorMultiply (_way vectorDotProduct _hookUp)) };
    _up = vectorNormalized _up;
    _eye = _first vectorAdd (_hookUp vectorMultiply 0.045);
    _hook = [_eye vectorDiff (_up vectorMultiply AGH_HOOK_EYE), _hookUp, _up];
    _k = 1;
};
private _through = [_eye];
// Where among those each corner is, the eye for those the hook covers.
private _at = _corners apply { 0 };
if (_k > 0) then {
    {
        if (_x distance (_through select -1) >= 0.05) then { _through pushBack _x };
        _at set [_forEachIndex + _k, count _through - 1];
    } forEach (_line select [_k]);
};
private _pts = [];
private _starts = [0];
for "_i" from 1 to (count _through - 1) do {
    if (_i > 1) then { _starts pushBack count _pts };
    private _a = _through select (_i - 1);
    private _d = _a distance (_through select _i);
    private _u = ((_through select _i) vectorDiff _a) vectorMultiply (1 / _d);
    private _n = 1 max ceil (_d / AGH_ROPE_SEG - 0.001);
    for "_q" from 0 to (_n - 2) do { _pts pushBack (_a vectorAdd (_u vectorMultiply (_q * AGH_ROPE_SEG))) };
    _pts pushBack (_a vectorAdd (_u vectorMultiply (0 max (_d - AGH_ROPE_SEG))));
};
if (count _through > 1) then { _starts pushBack count _pts };
_pts pushBack (_through select -1);
// The coil: a flat spiral on what the end lies on, 4.5 cm further out each turn.
private _coil = [];
private _on = vectorNormalized (_way vectorDiff (_endUp vectorMultiply (_way vectorDotProduct _endUp)));
private _side = _endUp vectorCrossProduct _on;
private _end = _through select -1;
private _r = 0.25;
private _phi = 0;
for "_i" from 1 to floor ((_anchor getVariable ["agh_spare", 0]) / AGH_ROPE_SEG) do {
    _phi = _phi + AGH_ROPE_SEG / _r;
    _r = 0.25 + 0.00716 * _phi;
    _coil pushBack (_end vectorAdd (_side vectorMultiply (_r * sin deg _phi)) vectorAdd (_on vectorMultiply (0.25 - _r * cos deg _phi)));
};
private _ends = (_anchor getVariable ["agh_parts", []]) apply {
    private _i = _corners find (_x select 0);
    private _j = _corners find (_x select 1);
    private _drawn = [];
    for "_c" from (_i min _j) to (_i max _j) do { _drawn pushBack (_through select (_at select _c)) };
    if (_i > _j) then { reverse _drawn };
    [_starts select (_at select (_i min _j)), _starts select (_at select (_i max _j)), _drawn, _at select (_i min _j), _at select (_i max _j)]
};
_pose = [_pts, _coil, _hook, _ends, _through, [_on, _endUp vectorMultiply -1]];
_anchor setVariable ["agh_rope_laid", _pose];
_pose
