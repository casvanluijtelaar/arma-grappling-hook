// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [shooter, lipASL, facing, shotPosASL] call agh_fnc_lineCreate, on the server: puts the grapple gun's line up
// on a catch (PR-03 step 6, C1). Creates the line's anchor, agh_line_anchor, on the lip and writes the line's
// state on it as public variables (07-tech-stack.md, section 6.4): agh_facing; agh_bottomASL, where the
// shooter's hands held the gun when they fired, at the feet the server had then (shotPosASL); agh_length, the
// line out from the hook to there; agh_item "agh_gun_hook"; agh_source "gun"; agh_shooter; and the shooter as
// agh_holder (agh_fnc_setHolder). The line is not counted (CFG-03). Queues its one join-in-progress entry,
// tied to its anchor (C5, PLAT-08). Returns the line's anchor.
#include "..\script_component.hpp"

params ["_unit", "_lip", "_facing", "_at"];

private _line = createVehicle ["agh_line_anchor", [0, 0, 0], [], 0, "CAN_COLLIDE"];
_line setDir _facing;
_line setPosASL _lip;
private _out = [sin _facing, cos _facing, 0];
private _bottom = (_at vectorAdd (_out vectorMultiply -AGH_ROPE_HANDS_OUT)) vectorAdd [0, 0, AGH_ROPE_HANDS_UP];
private _hook = _lip vectorAdd (_out vectorMultiply AGH_LINE_OUT);

_line setVariable ["agh_facing", _facing, true];
_line setVariable ["agh_bottomASL", _bottom, true];
_line setVariable ["agh_length", _hook distance _bottom, true];
_line setVariable ["agh_item", "agh_gun_hook", true];
_line setVariable ["agh_source", "gun", true];
_line setVariable ["agh_shooter", _unit, true];
[_line, _unit] call agh_fnc_setHolder;

[_line] remoteExecCall ["agh_fnc_clRopeAppeared", 0, _line];
_line
