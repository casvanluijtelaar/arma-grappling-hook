// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [line] call agh_fnc_lineGeom: the grapple gun line's shape from its state, on every machine that has it:
// [hook, handsTop, handsBottom, out, facing], ASL. The hook lies AGH_LINE_OUT out over the drop from the line's
// anchor on the lip, where a rope's line starts. The rider's hands move straight along the line from
// handsBottom, where they held the gun when they fired, agh_bottomASL, to handsTop, where a climber's hands hang
// at a rope's top: AGH_LINE_TOP_OUT out from the lip and AGH_TOP_DROP less AGH_LINE_HANDS_UP below it (GUN-02).
#include "..\script_component.hpp"

params ["_line"];
private _facing = _line getVariable ["agh_facing", 0];
private _out = [sin _facing, cos _facing, 0];
private _lip = getPosASL _line;
private _hook = _lip vectorAdd (_out vectorMultiply AGH_LINE_OUT);
private _top = (_lip vectorAdd (_out vectorMultiply AGH_LINE_TOP_OUT)) vectorAdd [0, 0, -(AGH_TOP_DROP - AGH_LINE_HANDS_UP)];
[_hook, _top, _line getVariable ["agh_bottomASL", _top], _out, _facing]
