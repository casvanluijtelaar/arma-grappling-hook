// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [lipASL, inward, ignore] call agh_fnc_roomCheck, on the server: whether the room above a lip is clear for a
// crouching player (CLB-08, CLB-15): a box the room width wide, from 0.1 m out in front of the lip back the
// room depth, from 0.15 m above the lip up to the room height, inward being the direction from the lip onto
// the top in degrees. Rays across the box at three heights and three places across it, and up through it at
// its front and back. Where that box is not clear, it is tried once more leaning up with the top, as on a pitched roof,
// whose surface a level box runs into: from the lip to the surface at the back of the room, no steeper than a top is
// (ROPE-03, part 1). Both times the box begins 0.15 m above the edge itself at each side: where the edge slopes evenly up
// across the way over, as a staircase's handrail does, no steeper than AGH_ROOM_ACROSS, it is what the climber goes over
// and not in their way. A wall, a post or a step beside them is no even slope. On the geometry LOD with the view geometry where a model has none (ROPE-03); they skip
// ignore, the climber, and any rope, such as the one the climber hangs on, which runs down through the room's
// front at a sill beside or below its anchor (CLB-15, M02-008). Returns [clear, endASL], endASL being where a climber over the lip ends: AGH_OVER_END of
// the room depth back from the lip, on the surface there, down to the catch height and 0.2 m below the lip, so
// that a floor behind a parapet is found. The game's crouch reaches about half as far behind its feet as in
// front of them, its hands and weapon ahead, so the room holds it from its back at the lip to its hands.
#include "..\script_component.hpp"

params ["_lip", "_inward", ["_ignore", objNull]];
agh_edge_ignore = _ignore;
private _u = [sin _inward, cos _inward, 0];
private _s = [cos _inward, -(sin _inward), 0];
private _h = agh_roomHeight;
private _d = agh_roomDepth;
private _w = agh_roomWidth / 2;
// [from, to] call _ray: whether a surface other than a rope is on the line.
private _ray = {
    params ["_a", "_b"];
    ((lineIntersectsSurfaces [_a, _b, agh_edge_ignore, attachedTo agh_edge_ignore, true, 8, "GEOM", "VIEW"])
        findIf { isNull (_x select 2) || { ((getModelInfo (_x select 2)) select 0) isNotEqualTo "rope.p3d" } }) >= 0
};
// How much higher the edge is at each of the three places across the box, 0 where it does not slope evenly up to there.
private _raise = [-_w, 0, _w] apply {
    private _x0 = _x;
    private _most = abs _x * tan AGH_ROOM_ACROSS;
    ([_x / 2, _x] apply {
        private _off = _s vectorMultiply _x;
        private _up = 0;
        {
            private _a = (_lip vectorAdd _off) vectorAdd (_u vectorMultiply _x);
            private _hit = [_a vectorAdd [0, 0, _most + 0.15], _a] call agh_fnc_edgeRay;
            if (_hit isNotEqualTo []) then { _up = _up max (((_hit select 0) select 2) - (_lip select 2)) };
        } forEach [0.02, 0.06, 0.1];
        _up
    }) params ["_half", "_full"];
    [0, _full] select (_x0 != 0 && { _full <= _most } && { abs (_half - _full / 2) < 0.05 })
};
// [rise] call _box: whether the box is clear, its back that much higher than its front.
private _box = {
    params ["_rise"];
    private _clear = true;
    private _back = (_u vectorMultiply _d) vectorAdd [0, 0, _rise];
    {
        private _off = _s vectorMultiply _x;
        private _low = 0.15 + (_raise select _forEachIndex);
        {
            private _a = (_lip vectorAdd _off) vectorAdd [0, 0, _x];
            if (_clear && { [_a vectorAdd (_back vectorMultiply (-0.1 / _d)), _a vectorAdd _back] call _ray }) then { _clear = false };
        } forEach [_low, _low max (_h / 2), _low max _h];
        {
            private _a = (_lip vectorAdd _off) vectorAdd (_back vectorMultiply (_x / _d));
            if (_clear && { [_a vectorAdd [0, 0, _low], _a vectorAdd [0, 0, _low max _h]] call _ray }) then { _clear = false };
        } forEach [0.1, _d];
    } forEach [-_w, 0, _w];
    _clear
};
private _clear = [0] call _box;
if (!_clear) then {
    private _most = _d * tan (acos agh_edgeTopNormal);
    private _at = _lip vectorAdd (_u vectorMultiply _d);
    private _top = [_at vectorAdd [0, 0, _most + 0.15], _at] call agh_fnc_edgeRay;
    private _rise = if (_top isEqualTo []) then { 0 } else { ((_top select 0) select 2) - (_lip select 2) };
    if (_rise > 0 && { _rise <= _most }) then { _clear = [_rise] call _box };
};

private _end = _lip vectorAdd (_u vectorMultiply (_d * AGH_OVER_END));
private _hit = [_end vectorAdd [0, 0, _h], _end vectorAdd [0, 0, -(agh_edgeCatchHeight + 0.2)]] call agh_fnc_edgeRay;
if (_hit isNotEqualTo []) then { _end = _hit select 0 };
agh_edge_ignore = objNull;
[_clear, _end]
