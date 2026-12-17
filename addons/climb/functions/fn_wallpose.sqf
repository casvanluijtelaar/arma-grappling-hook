// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [hold, state, frameTime] call agh_fnc_wallPose, on the climber's machine, each frame of a hold on a rope: whether
// the climber has their feet on the wall, which they walk, or hangs with their legs free (CLB-01, CLB-14), kept in
// the hold's "onWall"; and how far out from the face the unit is drawn from where it hangs, "drawOut", so the soles
// of a climber who faces the wall askew rest on it and do not go into it. The feet are on the wall while the face
// is near enough for the legs to reach, or the climber swings back toward it feet first within the wall reach, and
// the climber faces it; each has a wider bound to stop than to start, so the pose does not flicker between the
// two. A climber who holds on while the swing carries them along the face hangs with their legs free, as their feet
// take no steps then. Returns drawOut.
#include "..\script_component.hpp"

params ["_m", "_state", "_dt"];
private _was = _m getOrDefault ["onWall", false];
private _wall = _m get "wall";
private _turn = _m getOrDefault ["turn", 0];
private _far = _wall + AGH_BODY_REACH;
private _into = -((_m get "vel") vectorDotProduct (_m get "out"));
private _along = [0, abs ((_m get "vel") vectorDotProduct [-((_m get "out") select 1), (_m get "out") select 0, 0])] select (_state in ["HOLDING", "AT_END"]);
private _on = _state isEqualTo "PUSHING_OFF" || {
    _wall >= 0
    && { _far <= (AGH_FEET_NEAR select _was) || { _into > 0.3 } }
    && { abs _turn <= (AGH_FEET_TURN select _was) }
    && { _along <= (AGH_FEET_SLIP select _was) }
};
_m set ["onWall", _on];

// How far the soles reach toward the face as the climber is turned: the outer edge of the boot on the side that
// turns into it.
private _want = 0;
if (_on && { _wall >= 0 }) then {
    private _soles = [AGH_SOLES_OUT, AGH_SOLES_OUT_PUSH] select (_state isEqualTo "PUSHING_OFF");
    private _side = [AGH_SOLES_LEFT, AGH_SOLES_RIGHT] select (_turn < 0);
    _want = ((_soles * cos _turn + _side * sin abs _turn) - _far) max 0 min 0.3;
};
private _now = _m getOrDefault ["drawOut", 0];
private _step = 1 * _dt;
_now = _now + (((_want - _now) min _step) max -_step);
_m set ["drawOut", _now];
_now
