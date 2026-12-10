// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [lipASL, inward, ignore] call agh_fnc_roomCheck, on the server: whether the room above a lip is clear for a
// crouching player (CLB-08, CLB-15): a box the room width wide, from 0.1 m out in front of the lip back the
// room depth, from 0.15 m above the lip up to the room height, inward being the direction from the lip onto
// the top in degrees. Rays across the box at three heights and three places across it, and up through it at
// its front and back, on the geometry LOD with the view geometry where a model has none (ROPE-03); they skip
// ignore, the climber. Returns [clear, endASL], endASL being where a climber over the lip ends: half the room
// depth back from the lip, on the surface there, down to the catch height and 0.2 m below the lip, so that a
// floor behind a parapet is found.
#include "..\script_component.hpp"

params ["_lip", "_inward", ["_ignore", objNull]];
agh_edge_ignore = _ignore;
private _u = [sin _inward, cos _inward, 0];
private _s = [cos _inward, -(sin _inward), 0];
private _h = agh_roomHeight;
private _d = agh_roomDepth;
private _w = agh_roomWidth / 2;
private _clear = true;
{
    private _off = _s vectorMultiply _x;
    {
        private _a = (_lip vectorAdd _off) vectorAdd [0, 0, _x];
        if (_clear && { ([_a vectorAdd (_u vectorMultiply -0.1), _a vectorAdd (_u vectorMultiply _d)] call agh_fnc_edgeRay) isNotEqualTo [] }) then { _clear = false };
    } forEach [0.15, _h / 2, _h];
    {
        private _a = (_lip vectorAdd _off) vectorAdd (_u vectorMultiply _x);
        if (_clear && { ([_a vectorAdd [0, 0, 0.15], _a vectorAdd [0, 0, _h]] call agh_fnc_edgeRay) isNotEqualTo [] }) then { _clear = false };
    } forEach [0.1, _d];
} forEach [-_w, 0, _w];

private _end = _lip vectorAdd (_u vectorMultiply (_d / 2));
private _hit = [_end vectorAdd [0, 0, _h], _end vectorAdd [0, 0, -(agh_edgeCatchHeight + 0.2)]] call agh_fnc_edgeRay;
if (_hit isNotEqualTo []) then { _end = _hit select 0 };
agh_edge_ignore = objNull;
[_clear, _end]
