// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [hold, frameTime] call agh_fnc_swingStep, on the climber's machine: one step of the climber's swing
// (CLB-14). The climber is one point, the hip they hang by, with a velocity. The length of rope above the hip
// changes by the hold's lenRate; gravity, along the swing's path on a taut rope, the damping and the
// wall-walk push (CLB-11) change the velocity;
// the keep-out stops the body at surfaces it moves toward across the ground (agh_fnc_keepOut); the rope
// holds the hip no further from its top than the length above them, and takes away the part of the
// velocity that would take them further, so it neither stretches nor bounces. A frame longer than
// AGH_MAX_STEP counts as AGH_MAX_STEP (US-074). Writes the hold's hang, vel and len; moves nothing.
#include "..\script_component.hpp"

params ["_m", "_dt"];
_dt = (_dt min AGH_MAX_STEP) max 0;
if (_dt <= 0) exitWith {};

private _top = _m get "top";
private _hang = _m get "hang";
private _v = _m get "vel";
private _len = _m get "len";
private _lenNew = ((_len + (_m get "lenRate") * _dt) max (_m get "lenTop")) min (_m get "lenMax");
private _lenRate = (_lenNew - _len) / _dt;

// Gravity and the damping, in proportion to the speed. On a taut rope the rope takes the part of gravity
// that pulls the climber away from the top, so only the part along the swing's path acts; the wall-walk push
// below then sees all of what gravity takes from the speed along the face, and keeps the walk at the sideways
// speed (CLB-11, M02-005). A rope that is slack, or paying out, leaves gravity whole.
private _g = [0, 0, -AGH_GRAVITY];
private _rh = _hang vectorDiff _top;
private _dh = vectorMagnitude _rh;
if (_dh > 0.001 && { _dh >= _lenNew - 0.001 }) then {
    private _rn = _rh vectorMultiply (1 / _dh);
    private _gr = _g vectorDotProduct _rn;
    if (_gr > 0) then { _g = _g vectorDiff (_rn vectorMultiply _gr) };
};
private _acc = _g vectorAdd (_v vectorMultiply -AGH_DAMPING);

_v = _v vectorAdd (_acc vectorMultiply _dt);

// The wall-walk push, along the swing's path that way, while slower than the sideways speed that way. It
// adds at most what brings the speed that way up to the sideways speed in this step, so a step never
// carries the climber past it, whatever the frame's length (CLB-11, CLB-04).
private _side = _m get "sideDir";
private _sideMax = _m get "sideMax";
if (_side isNotEqualTo [0, 0, 0] && { (_v vectorDotProduct _side) < _sideMax }) then {
    private _r = _hang vectorDiff _top;
    private _tan = _side;
    if (vectorMagnitude _r > 0.01) then {
        private _rn = vectorNormalized _r;
        _tan = _side vectorDiff (_rn vectorMultiply (_side vectorDotProduct _rn));
    };
    if (vectorMagnitude _tan > 0.01) then {
        _tan = vectorNormalized _tan;
        private _along = _tan vectorDotProduct _side;
        if (_along > 0.01) then {
            private _dv = (AGH_WALL_PUSH * _dt) min ((_sideMax - (_v vectorDotProduct _side)) / _along);
            _v = _v vectorAdd (_tan vectorMultiply _dv);
        };
    };
};
private _step = _v vectorMultiply _dt;
([_m, _hang, _step, _v] call agh_fnc_keepOut) params ["_stepK", "_vK"];
_step = _stepK;
_v = _vK;
private _new = _hang vectorAdd _step;

// The rope: never further from the top than the length above the hip, and never above the top.
private _r = _new vectorDiff _top;
private _d = vectorMagnitude _r;
if (_d > _lenNew && { _d > 0.001 }) then {
    private _rn = _r vectorMultiply (1 / _d);
    _new = _top vectorAdd (_rn vectorMultiply _lenNew);
    private _vr = _v vectorDotProduct _rn;
    if (_vr > _lenRate) then { _v = _v vectorDiff (_rn vectorMultiply (_vr - _lenRate)) };
} else {
    // A climber on a taut rope holds it: their hands take them toward the top only as fast as the length shortens,
    // so once a climb up stops, by hand or by the motor, they hold where they stopped and are not carried on up the
    // slack rope by the speed they climbed at (M17-011).
    if (_dh >= _len - 0.001 && { _d > 0.001 }) then {
        private _rn = _r vectorMultiply (1 / _d);
        private _vr = _v vectorDotProduct _rn;
        if (_vr < _lenRate) then {
            _v = _v vectorDiff (_rn vectorMultiply (_vr - _lenRate));
            _new = _top vectorAdd (_rn vectorMultiply _lenNew);
        };
    };
};
private _maxZ = (_top select 2) - (_m get "lenTop");
if ((_new select 2) > _maxZ) then {
    _new set [2, _maxZ];
    if ((_v select 2) > 0) then { _v set [2, 0] };
};

_m set ["hang", _new];
_m set ["vel", _v];
_m set ["len", _lenNew];
