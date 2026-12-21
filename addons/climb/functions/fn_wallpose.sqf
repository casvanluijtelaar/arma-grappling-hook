// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [hold, state, frameTime] call agh_fnc_wallPose, on the climber's machine, each frame of a hold on a rope: whether
// the climber has their feet on the wall, which they walk, or hangs with their legs free (CLB-01, CLB-14), kept in
// the hold's "onWall"; how far to each side they turn there, "turnMax"; and how far out from the face the unit is
// drawn from where it hangs, "drawOut", so the soles of a climber turned a little past the turn their pose is for
// rest on the wall and do not go into it, nor as their legs come up to it or leave it. The feet are on the wall while the face is near enough for the legs to
// reach, or the climber swings back toward it within the wall reach, at every turn the climber can make there
// (CLB-03); the reach has a wider bound to stop than to start, so the pose does not flicker between the two. A
// climber who holds on while the swing carries them along the face hangs with their legs free, as their feet take no
// steps then. Off the wall the climber turns all the way round. One who comes to the wall turned past AGH_TURN_MAX
// comes round to it over a moment, the way a body comes round to get its feet on a wall, and their feet go onto it
// then. Returns drawOut.
#include "..\script_component.hpp"

params ["_m", "_state", "_dt"];
private _was = _m getOrDefault ["onWall", false];
private _wall = _m get "wall";
private _turn = _m getOrDefault ["turn", 0];
private _far = _wall + AGH_BODY_REACH;
private _into = -((_m get "vel") vectorDotProduct (_m get "out"));
private _along = [0, abs ((_m get "vel") vectorDotProduct [-((_m get "out") select 1), (_m get "out") select 0, 0])] select (_state in ["HOLDING", "AT_END"]);
private _stand = _state isNotEqualTo "PUSHING_OFF"
    && { _wall >= 0 }
    && { _far <= (AGH_FEET_NEAR select _was) || { _into > 0.3 } }
    && { _along <= (AGH_FEET_SLIP select _was) };
_m set ["turnMax", [180, AGH_TURN_MAX] select _stand];
private _over = abs _turn - AGH_TURN_MAX;
if (_stand && { _over > 0 }) then {
    private _back = (((_over * AGH_TURN_BACK) max AGH_TURN_BACK_MIN min AGH_TURN_BACK_MAX) * _dt) min _over;
    _turn = _turn - _back * ([1, -1] select (_turn < 0));
    _m set ["turn", _turn];
    _over = _over - _back;
};
// A push off leaves the wall feet first and keeps the legs out at it at a turn they reach it from.
private _on = (_stand || { _state isEqualTo "PUSHING_OFF" }) && { _over <= 0.01 };
_m set ["onWall", _on];

// How far the soles reach toward the face as the climber is turned from the turn their pose is for (agh_fnc_turnPose):
// the outer edge of the boot on the side that turns into it.
_turn = _turn - (_m getOrDefault ["poseTurn", 0]);
if (abs _turn > AGH_TURN_ROW) then { _turn = 0 };
private _want = 0;
// The legs on their way to the wall or off it, or from one move on it to another.
private _stood = _on && _stand;
private _moved = _stood isNotEqualTo (_m getOrDefault ["stood", true]);
if (_moved || { _stood && { _state isNotEqualTo (_m getOrDefault ["stoodIn", _state]) } && { time >= (_m getOrDefault ["landTill", 0]) } }) then {
    _m set ["landTill", time + AGH_LAND_TIME];
    _m set ["landOut", [AGH_LAND_STEP, AGH_LAND_OUT] select _moved];
};
_m set ["stood", _stood];
_m set ["stoodIn", _state];
private _landing = time < (_m getOrDefault ["landTill", 0]);
// The keep-out holds the hip AGH_BODY_REACH + AGH_KEEP_OUT off every face it moves toward, so a face nearer than
// that is one the body is already in, such as a ledge the posed rope runs through: the climber passes it as the
// rope does and is not drawn out of it (CLB-14, US-072, M02-014).
// A slide and a climb by the motor hold the legs round the rope below the hip, off the face (GUN-07, CLB-01): the unit
// is not drawn out for soles that are not on it.
private _offFace = _state isEqualTo "SLIDING" || { (_m getOrDefault ["motor", false]) && { _state in ["CLIMBING_UP", "CLIMBING_DOWN"] } };
if ((_on || _landing) && { !_offFace } && { _wall >= 0 } && { _far >= AGH_BODY_REACH + AGH_KEEP_OUT - AGH_IN_FACE }) then {
    private _soles = [AGH_SOLES_OUT, AGH_SOLES_OUT_PUSH] select (_state isEqualTo "PUSHING_OFF");
    private _side = [AGH_SOLES_LEFT, AGH_SOLES_RIGHT] select (_turn < 0);
    if (_landing) then { _soles = _soles + (_m get "landOut") };
    _want = ((_soles * cos _turn + _side * sin abs _turn) - _far) max 0 min 0.3;
};
private _now = _m getOrDefault ["drawOut", 0];
private _step = 1 * _dt;
_now = _now + (((_want - _now) min _step) max -_step);
_m set ["drawOut", _now];
_now
