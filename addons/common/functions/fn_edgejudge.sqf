// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [lipASL, outward, floorOk] call agh_fnc_edgeJudge: whether a lip, where the edge finder's walk came off a
// surface, is an edge (ROPE-03, parts 1 to 3). outward is horizontal, out over the drop. floorOk is whether
// the hook came there across a level floor the top-depth setting deep before it rose onto a railing, parapet
// or sill. Returns [found, reason, host].
#include "..\script_component.hpp"

params ["_l", "_u", "_floorOk"];
// Top: the lip's own top, level and the top-depth setting deep, or the floor the hook came from.
private _b = _l vectorAdd (_u vectorMultiply -agh_edgeTopDepth);
private _top = [_b vectorAdd [0, 0, 0.15], _b vectorAdd [0, 0, -0.15]] call agh_fnc_edgeRay;
private _own = _top isNotEqualTo [] && { ((_top select 1) select 2) >= agh_edgeTopNormal };
if (!_own && !_floorOk) exitWith { [false, "no top of the depth", objNull] };
// Host: the object just behind the lip, else the one under the top.
private _c = _l vectorAdd (_u vectorMultiply -0.03);
private _hl = [_c vectorAdd [0, 0, 0.1], _c vectorAdd [0, 0, -0.3]] call agh_fnc_edgeRay;
private _hit = [_top, _hl] select (_hl isNotEqualTo []);
private _host = if (_hit isEqualTo []) then { objNull } else { [_hit select 3, _hit select 2] select (isNull (_hit select 3)) };
if !([_host] call agh_fnc_isEdgeHost) exitWith { [false, "host", _host] };
// Drop: 1 m out from the lip, nothing within the drop setting below it.
private _o = _l vectorAdd (_u vectorMultiply 1.0);
if (([_o vectorAdd [0, 0, -0.05], _o vectorAdd [0, 0, -agh_edgeDrop]] call agh_fnc_edgeRay) isNotEqualTo []) exitWith {
    [false, "drop too short", _host]
};
// Open: the rope comes over the lip from its side, so nothing stands in front of it at the hook's height.
private _q = _l vectorAdd [0, 0, 0.12];
if (([_q vectorAdd (_u vectorMultiply 1.0), _q vectorAdd (_u vectorMultiply -0.05)] call agh_fnc_edgeRay) isNotEqualTo []) exitWith {
    [false, "lip closed", _host]
};
[true, "edge", _host]
