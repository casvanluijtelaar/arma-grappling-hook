// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [] call agh_fnc_ropeStride, on a machine with a player, four times a second: sets for each rope it lists
// the stride its drawn segments span, from how far the camera is from the nearest of the rope's drawn points,
// and draws a rope again whose stride changes (ROPE-05). The game stops drawing an object by how small it
// shows, about 20 m away for a segment of the rope as it is, whatever its feature type; within AGH_ROPE_NEAR
// the stride is 1 and the rope is drawn as it is, and beyond it each doubling of the distance doubles the
// stride, so the segments show about as large as a near one does and the rope shows as a thin line as far as
// the wall it hangs on. A rope that comes nearer keeps its stride until 10 % inside the next one, so a camera
// at a bound does not draw it again and again.
#include "..\script_component.hpp"

if (!hasInterface) exitWith {};
private _cam = AGLToASL (positionCameraToWorld [0, 0, 0]);
{
    private _a = _x;
    private _pts = _a getVariable ["agh_ropeDrawn", []];
    if (isNull _a || { _pts isEqualTo [] }) then { continue };
    private _d = 1e9;
    for "_i" from 0 to (count _pts - 1) step 4 do { _d = _d min (_cam distance (_pts select _i)) };
    _d = _d min (_cam distance (_pts select -1));
    private _k = 1;
    while { _d >= AGH_ROPE_NEAR * _k && { _k < AGH_ROPE_STRIDE_MAX } } do { _k = _k * 2 };
    private _was = _a getVariable ["agh_ropeStride", 1];
    if (_k < _was && { _d > AGH_ROPE_NEAR * _k * 0.9 }) then { _k = _was };
    if (_k != _was) then {
        [_a] call agh_fnc_ropeUndraw;
        _a setVariable ["agh_ropeStride", _k];
        [_a] call agh_fnc_ropeDraw;
    };
} forEach agh_rope_list;
