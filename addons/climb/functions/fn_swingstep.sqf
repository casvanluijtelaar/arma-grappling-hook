// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [hold, frameTime] call agh_fnc_swingStep, on the climber's machine: one step of the climber's swing
// (CLB-14). The climber is one point, the hip they hang by, with a velocity. They swing about what the rope above them
// lies over last, the top of their part or a bend below it, with the rope from there to their hip (agh_fnc_ropeOver); and on
// a part that leans out as it goes down the face it lies on holds the hip out where the part has it (agh_fnc_ropePart). The length of rope above the hip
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

private _part = _m get "part";
private _hang = _m get "hang";
private _v = _m get "vel";
private _len = _m get "len";
private _lenNew = ((_len + (_m get "lenRate") * _dt) max (_m get "lenTop")) min (_m get "lenMax");
// A climb never carries the body into a solid object on the rope's way, such as a balcony the posed rope runs through
// (CLB-14): climbing up stops with the head AGH_HEAD_CLEAR below a surface over the hip, and climbing down or sliding
// with the feet on a surface under it, where agh_fnc_feetGround takes the climber off the rope onto ground to stand on
// (CLB-16). One ray straight up or down from the hip, only in a frame the length changes that way; the ground at the
// rope's foot, where the climb ends (CLB-07), is left to the hold.
if (_lenNew != _len) then {
    private _unit = _m get "unit";
    private _up = _lenNew < _len;
    private _reach = [AGH_HIP_UP, AGH_HEAD_UP + AGH_HEAD_CLEAR] select _up;
    private _to = _hang vectorAdd [0, 0, ([-1, 1] select _up) * (_reach + abs (_len - _lenNew) + 0.05)];
    private _foot = _m get "bottomZ";
    private _leaning = _m get "leans";
    private _hit = (lineIntersectsSurfaces [_hang, _to, _unit, objNull, true, 4, "GEOM", "VIEW"]) select {
        private _o = _x select 2;
        (isNull _o || { !(_o isKindOf "Man") && { !(_o isKindOf "agh_hook_holder") } && { !(((getModelInfo _o) select 0) in ["rope.p3d", "hook_bare.p3d", "hook_bare_fly.p3d"]) } })
            && { _up || { !(_m get "ground") } || { abs (((_x select 0) select 2) - _foot) >= 0.3 } }
            // The slope a part lies down is no surface to stop at.
            && { _up || { !_leaning } || { (_x select 1) select 2 >= agh_edgeTopNormal } }
    };
    if (_hit isNotEqualTo []) then {
        private _room = ((((_hit select 0) select 0) distance _hang) - _reach) max 0;
        _lenNew = [_lenNew min (_len + _room), _lenNew max (_len - _room)] select _up;
    };
};
private _lenRate = (_lenNew - _len) / _dt;

// What they swing about, and the length of rope from there. Where that changes while they hang off to a side of it, the
// rope takes up what it is then too long by, AGH_TAKE_UP a second, and never pulls them there in a frame.
([_part, _hang, _lenNew] call agh_fnc_ropeOver) params ["_top", "_long"];
_long = _long max ((_hang distance _top) - (abs _lenRate + AGH_TAKE_UP) * _dt);

// Gravity and the damping, in proportion to the speed. On a taut rope the rope takes the part of gravity
// that pulls the climber away from the top, so only the part along the swing's path acts; the wall-walk push
// below then sees all of what gravity takes from the speed along the face, and keeps the walk at the sideways
// speed (CLB-11, M02-005). A rope that is slack, or paying out, leaves gravity whole.
private _g = [0, 0, -AGH_GRAVITY];
private _rh = _hang vectorDiff _top;
private _dh = vectorMagnitude _rh;
if (_dh > 0.001 && { _dh >= _long - 0.001 }) then {
    private _rn = _rh vectorMultiply (1 / _dh);
    private _gr = _g vectorDotProduct _rn;
    if (_gr > 0) then { _g = _g vectorDiff (_rn vectorMultiply _gr) };
};
private _acc = _g vectorAdd (_v vectorMultiply -AGH_DAMPING);

_v = _v vectorAdd (_acc vectorMultiply _dt);

// The feet's brake on the face (CLB-11, section 1 of spec/04-functional-requirements.md): while a face is within the wall
// reach and the climber neither walks the wall nor pushes off, their feet on it take the speed along the face down by
// AGH_WALL_BRAKE a second, so a climber who lets go of the walk at its far side swings back under the top with at most
// a little swing past it and holds still, and the walk's reach is that of the push alone.
private _side = _m get "sideDir";
if (_side isEqualTo [0, 0, 0] && { !(_m get "pushing") } && { (_m get "wall") >= 0 }) then {
    private _out = _m get "out";
    private _right = vectorNormalized [-(_out select 1), _out select 0, 0];
    _v = _v vectorDiff (_right vectorMultiply ((_v vectorDotProduct _right) * (1 - exp (-AGH_WALL_BRAKE * _dt))));
};

// The wall-walk push, along the swing's path that way, while slower than the sideways speed that way. It
// adds at most what brings the speed that way up to the sideways speed in this step, so a step never
// carries the climber past it, whatever the frame's length (CLB-11, CLB-04).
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
if (_d > _long && { _d > 0.001 }) then {
    private _rn = _r vectorMultiply (1 / _d);
    _new = _top vectorAdd (_rn vectorMultiply _long);
    private _vr = _v vectorDotProduct _rn;
    if (_vr > _lenRate) then { _v = _v vectorDiff (_rn vectorMultiply (_vr - _lenRate)) };
} else {
    // A climber on a taut rope holds it: their hands take them toward the top only as fast as the length shortens,
    // so once a climb up stops, by hand or by the motor, they hold where they stopped and are not carried on up the
    // slack rope by the speed they climbed at (M17-011).
    if (_dh >= _long - (_lenNew - _len) - 0.001 && { _d > 0.001 }) then {
        private _rn = _r vectorMultiply (1 / _d);
        private _vr = _v vectorDotProduct _rn;
        if (_vr < _lenRate) then {
            _v = _v vectorDiff (_rn vectorMultiply (_vr - _lenRate));
            _new = _top vectorAdd (_rn vectorMultiply _long);
        };
    };
};
// On a part that leans, the face holds the hip out where the part has it at that height.
private _leans = false;
if (_part get "bent") then {
    private _way = _part get "way";
    private _outs = _part get "outs";
    private _z = _new select 2;
    private _k = _way findIf { _x select 2 <= _z };
    private _w = if (_k < 0) then { _outs select -1 } else {
        if (_k == 0) exitWith { 0 };
        private _a = (_way select (_k - 1)) select 2;
        (_outs select (_k - 1)) + ((_outs select _k) - (_outs select (_k - 1))) * (_a - _z) / (0.001 max (_a - ((_way select _k) select 2)))
    };
    private _out = _m get "out";
    _leans = _w > ((_top vectorDiff (_way select 0)) vectorDotProduct _out) + 0.03;
    private _in = _w - ((_new vectorDiff (_way select 0)) vectorDotProduct _out);
    if (_leans && { _in > 0 }) then {
        _new = _new vectorAdd (_out vectorMultiply _in);
        private _vIn = _v vectorDotProduct _out;
        if (_vIn < 0) then { _v = _v vectorDiff (_out vectorMultiply _vIn) };
    };
};
_m set ["leans", _leans];
private _maxZ = (_m get "topHang") select 2;
if ((_new select 2) > _maxZ) then {
    _new set [2, _maxZ];
    if ((_v select 2) > 0) then { _v set [2, 0] };
};

_m set ["hang", _new];
_m set ["vel", _v];
_m set ["len", _lenNew];
