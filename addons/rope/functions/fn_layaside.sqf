// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [positionASL, ignore] call agh_fnc_layAside, on the server: where a hook at that place goes on falling so that it comes
// to lie on nothing that holds none (THR-03, ROPE-03 part 3): the place itself where the first thing below it is terrain
// or a static object that can hold a hook, or nothing; over a vehicle, a person, an animal, a tree, a bush or a fence, the
// nearest place beside it at the same height, in eight directions up to 4 m out, whose way down is clear of any and that no
// wall stands before; and with none such, just over what lies beneath the thing.
#include "..\script_component.hpp"

params ["_p", "_ign"];
private _far = [0, 0, -1000];
private _up = [0, 0, 0.3];
// at call _holds: whether the first thing below, past ropes and hooks lying there, holds a hook.
private _holds = {
    private _hits = lineIntersectsSurfaces [_this vectorAdd _up, _this vectorAdd _far, _ign, objNull, true, 16, "GEOM", "VIEW"];
    private _i = _hits findIf {
        private _o = _x select 2;
        isNull _o || { !(_o isKindOf "agh_hook_holder") && { !(((getModelInfo _o) select 0) in ["rope.p3d", "hook_bare.p3d", "hook_bare_fly.p3d"]) } }
    };
    if (_i < 0) exitWith { true };
    (_hits select _i) params ["", "", "_o", "_parent"];
    [[_parent, _o] select (isNull _parent)] call agh_fnc_isEdgeHost
};
if (_p call _holds) exitWith { _p };
private _beside = [];
for "_r" from 0.5 to 4 step 0.5 do {
    for "_k" from 0 to 7 do {
        private _d = [sin (45 * _k), cos (45 * _k), 0];
        // A hook is 0.3 m across, so the way down is clear that much further out too.
        private _q = _p vectorAdd (_d vectorMultiply (_r + 0.3));
        if ((_p vectorAdd (_d vectorMultiply _r)) call _holds && { _q call _holds } && { ([_p vectorAdd _up, _q vectorAdd _up, _ign, [], []] call agh_fnc_layPast) isEqualTo [] }) exitWith { _beside = _q };
    };
    if (_beside isNotEqualTo []) exitWith {};
};
if (_beside isNotEqualTo []) exitWith { _beside };
private _under = [_p vectorAdd _up, _p vectorAdd _far, _ign, [], []] call agh_fnc_layPast;
if (_under isEqualTo []) then { _p } else { (_under select 0) vectorAdd [0, 0, 0.1] }
