// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [line] call agh_fnc_lineDraw, on a machine with a player: draws the grapple gun's line where agh_fnc_linePose
// puts it, from its hook to the gun in the hands this machine sees, as local simple objects of the game's rope
// segment model, one from each point to the next, each drawn as far as the object view distance, as a rope is
// (agh_fnc_ropeObject; ROPE-05, C4). Drawn again once the hands have moved 2 cm, and every frame of a reel-in,
// at most 20 times a second. Keeps the points it drew in the line's local variable agh_ropeDrawn.
#include "..\script_component.hpp"

params ["_line"];
private _i = agh_line_drawn findIf { (_x select 0) isEqualTo _line };
if (_i < 0) then {
    agh_line_drawn pushBack [_line, [], 0, -1];
    _i = count agh_line_drawn - 1;
};
(agh_line_drawn select _i) params ["", "_objs", "_lastHands", "_lastAt"];
private _hands = [_line] call agh_fnc_lineHands;
private _reeling = !isNil { _line getVariable "agh_reelAt" };
if (_lastAt >= 0 && {
    diag_tickTime - _lastAt < 0.05
    || { !_reeling && { _lastHands isEqualTo _hands || { _lastHands isNotEqualTo [] && { _hands isNotEqualTo [] } && { (_lastHands distance _hands) < 0.02 } } } }
}) exitWith {};

private _points = [_line, _hands] call agh_fnc_linePose;
private _need = count _points - 1;
while { count _objs < _need } do { _objs pushBack ([_points select 0] call agh_fnc_ropeObject) };
while { count _objs > _need } do { deleteVehicle (_objs deleteAt (count _objs - 1)) };
{ [_x, _points select _forEachIndex, _points select (_forEachIndex + 1)] call agh_fnc_ropeSegment } forEach _objs;
agh_line_drawn set [_i, [_line, _objs, _hands, diag_tickTime]];
_line setVariable ["agh_ropeDrawn", _points];
