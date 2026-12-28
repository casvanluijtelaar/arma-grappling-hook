// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [lipASL, outward, floorOk, roundOk, scan] call agh_fnc_edgeJudge: whether a lip, where the edge finder's walk
// came off a surface, is an edge (ROPE-03, parts 1 to 3). outward is horizontal, out over the drop. floorOk is
// whether the hook came there across a level floor the top-depth setting deep before it rose onto a railing,
// parapet or sill. roundOk is whether the walk came down to the lip from a level top that rounds over to it
// (part 1); scan is whether to look back from the lip for such a top, when the walk crossed none. Returns
// [found, reason, host], and where the lip is a step, a level top the top-depth setting deep within the drop
// setting below it, the point on that top below the lip as a fourth element.
#include "..\script_component.hpp"

params ["_l", "_u", "_floorOk", ["_roundOk", false], ["_scan", true]];
// Top: the lip's own top, level and the top-depth setting deep, or the floor the hook came from.
private _b = _l vectorAdd (_u vectorMultiply -agh_edgeTopDepth);
private _top = [_b vectorAdd [0, 0, 0.15], _b vectorAdd [0, 0, -0.15]] call agh_fnc_edgeRay;
if (_top isEqualTo []) then { _top = [_b vectorAdd [0, 0, 0.15], _b vectorAdd [0, 0, -0.15], _u, _l select 2, _top] call agh_fnc_edgeDown };
private _own = _roundOk || { _top isNotEqualTo [] && { ((_top select 1) select 2) >= agh_edgeTopNormal } };
// Or a top that rounds over to the lip: within 1.2 m behind it, a level top the top-depth setting deep, the
// surface rising to it from the lip with no gap and nowhere more than 0.3 m in a 0.1 m step (the walk's fall,
// about 70 degrees), no higher than the catch height above the lip, judged to 0.05 m (ROPE-03).
if (!_own && !_floorOk && _scan) then {
    private _zr = _l select 2;
    for "_k" from 0.1 to 1.201 step 0.1 do {
        private _q = _l vectorAdd (_u vectorMultiply -_k);
        private _ta = [_q select 0, _q select 1, (_l select 2) + agh_edgeCatchHeight + 0.05];
        private _tb = [_q select 0, _q select 1, _zr - 0.05];
        private _t = EDGE_RAY(_ta,_tb);
        if (_t isEqualTo []) then { _t = [_ta, _tb, _u, _zr, _t] call agh_fnc_edgeDown };
        if (_t isEqualTo [] || { ((_t select 1) select 2) <= 0 } || { ((_t select 0) select 2) - _zr > 0.3 }) exitWith {};
        _zr = (_t select 0) select 2;
        if (((_t select 1) select 2) >= agh_edgeTopNormal) then {
            private _q2 = _l vectorAdd (_u vectorMultiply -(_k + agh_edgeTopDepth));
            private _t2 = [[_q2 select 0, _q2 select 1, _zr + 0.1], [_q2 select 0, _q2 select 1, _zr - 0.1]] call agh_fnc_edgeRay;
            if (_t2 isEqualTo []) then { _t2 = [[_q2 select 0, _q2 select 1, _zr + 0.1], [_q2 select 0, _q2 select 1, _zr - 0.1], _u, _zr, _t2] call agh_fnc_edgeDown };
            if (_t2 isNotEqualTo [] && { ((_t2 select 1) select 2) >= agh_edgeTopNormal }) then { _own = true; _top = _t };
        };
        if (_own) exitWith {};
    };
};
if (!_own && !_floorOk) exitWith { [false, "no top of the depth", objNull] };
// Host: the object just behind the lip, else the one under the top.
private _c = _l vectorAdd (_u vectorMultiply -0.03);
private _hl = [_c vectorAdd [0, 0, 0.1], _c vectorAdd [0, 0, -0.3]] call agh_fnc_edgeRay;
private _hit = [_top, _hl] select (_hl isNotEqualTo []);
private _host = if (_hit isEqualTo []) then { objNull } else { [_hit select 3, _hit select 2] select (isNull (_hit select 3)) };
if !([_host] call agh_fnc_isEdgeHost) exitWith { [false, "host", _host] };
// Drop: down the face below the lip, no top within the drop setting below it. A ray goes down from just out
// from the lip; a surface it meets that is steeper than the top-normal setting is the face leaning out, and a
// level ledge narrower than the top-depth setting is part of the face, so the ray goes on down from just out
// from either. A level surface the top-depth setting deep out from the face is a top: the lip is a step.
private _bottom = (_l select 2) - agh_edgeDrop;
private _p = _l vectorAdd (_u vectorMultiply 0.05);
private _drop = false;
private _step = false;
private _stepAt = [];
for "_i" from 1 to 40 do {
    private _pb = [_p select 0, _p select 1, _bottom];
    private _d = EDGE_RAY(_p,_pb);
    if (_d isEqualTo []) exitWith { _drop = true };
    private _dp = _d select 0;
    private _next = _dp vectorAdd (_u vectorMultiply 0.1);
    if (((_d select 1) select 2) >= agh_edgeTopNormal) then {
        private _q = _dp vectorAdd (_u vectorMultiply agh_edgeTopDepth);
        private _t = [_q vectorAdd [0, 0, 0.1], _q vectorAdd [0, 0, -0.1]] call agh_fnc_edgeRay;
        _step = _t isNotEqualTo [] && { ((_t select 1) select 2) >= agh_edgeTopNormal };
        if (_step) then { _stepAt = _dp };
        _next = _q vectorAdd (_u vectorMultiply 0.05);
    };
    if (_step) exitWith {};
    _p = [_next select 0, _next select 1, (_dp select 2) + 0.01];
};
// A step: the hook is dragged down onto the top below it, and the walk goes on from there (ROPE-03).
if (!_drop) exitWith { [false, "drop too short", _host, _stepAt] };
// Open: the rope comes over the lip from its side, so nothing stands in front of it at the hook's height.
private _q = _l vectorAdd [0, 0, 0.12];
if (([_q vectorAdd (_u vectorMultiply 1.0), _q vectorAdd (_u vectorMultiply -0.05)] call agh_fnc_edgeRay) isNotEqualTo []) exitWith {
    [false, "lip closed", _host]
};
[true, "edge", _host]
