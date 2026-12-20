// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// One frame of the hooks in flight this machine draws and the loose ropes it made (ROPE-11, C18), or of the one given.
// A hook in flight: the rope's end, on the machine that made it, is held AGH_LOOSE_BACK behind where the hook is, with
// its velocity, so the engine trails the rope behind it and the hook never meets it; the bare hook follows,
// pointing along its travel, drawn at the rope's end where this machine made the rope and at the hook elsewhere. A
// hook that touched waits for what the server decides: a rope that goes up takes the loose rope's place (agh_ropeUp,
// in xeh_postinit), a missed hook the server makes there takes the hook's (the ground holder, drawn as the bare hook),
// the rope's end tied to it, and with neither within AGH_LOOSE_WAIT both go. Once the missed hook lies at rest where
// the server laid it, the rope is the engine's alone and this handler holds it no more, at no per-frame script
// (PERF-01); the handler ends when nothing needs it.
#include "..\script_component.hpp"

private _list = if (_this isEqualType [] && { _this isNotEqualTo [] }) then { [_this select 0] } else { values agh_loose };
private _now = time;
{
    private _l = _x;
    if (_l get "moving") then {
        private _end = _l get "end";
        private _hook = _l get "hook";
        if ((_l get "state") isEqualTo "flying") then {
            private _p = _l get "proj";
            if (isNull _p) then {
                _l set ["state", "landed"];
                _l set ["landAt", _now];
            } else {
                private _eye = getPosASLVisual _p;
                private _v = velocity _p;
                // A fired hook can read no velocity while it flies (the grapple gun's, in the frames after the shot); then
                // its travel since the last frame is its velocity.
                if (vectorMagnitude _v < 0.5 && { diag_deltaTime > 0 } && { (_eye distance (_l get "eye")) > 0.01 }) then { _v = (_eye vectorDiff (_l get "eye")) vectorMultiply (1 / diag_deltaTime) };
                private _back = if (vectorMagnitude _v > 0.5) then { vectorNormalized (_v vectorMultiply -1) } else { [0, 0, 1] };
                private _tie = _eye;
                if (!isNull _end) then {
                    // Never ahead of the hook: a shell ends on the first thing it touches, its own rope too, and a guess
                    // of the next frame's time puts the end ahead of it in a short frame after a long one.
                    _end setPosASL (_eye vectorAdd (_back vectorMultiply AGH_LOOSE_BACK));
                    _end setVelocity _v;
                    _tie = AGLToASL ((ropeEndPosition (_l get "rope")) select 0);
                };
                if (!isNull _hook) then {
                    // Crown first, the rope tied at its eye behind it.
                    private _side = [[0, 0, 1], [1, 0, 0]] select (abs (_back select 2) > 0.9);
                    _hook setVectorDirAndUp [vectorNormalized (_back vectorCrossProduct _side), _back];
                    _hook setPosASL (_tie vectorAdd (_back vectorMultiply -AGH_HOOK_EYE));
                };
                _l set ["eye", _eye];
            };
        };
        if ((_l get "state") isEqualTo "landed") then {
            // Held where the hook touched until the server's missed hook is there to tie it to.
            if (!isNull _end) then {
                _end setPosASL (_l get "eye");
                _end setVelocity [0, 0, 0];
            };
            private _h = (nearestObjects [ASLToAGL (_l get "eye"), ["agh_hook_holder"], 4]) select { isNil { _x getVariable "agh_loose_key" } };
            if (_h isNotEqualTo []) then {
                if (isNull _end) exitWith { [_l get "key"] call agh_fnc_looseRemove };
                [_l, _h select 0] call agh_fnc_looseTie;
                if (!isNull _hook) then { deleteVehicle _hook };
                _l set ["state", "lying"];
            } else {
                if (_now - (_l get "landAt") > AGH_LOOSE_WAIT) then { [_l get "key"] call agh_fnc_looseRemove };
            };
        };
        if ((_l get "state") isEqualTo "lying") then {
            private _holder = _l get "holder";
            if (isNull _holder) exitWith { [_l get "key"] call agh_fnc_looseRemove };
            _l set ["eye", getPosASL _end];
            if (vectorMagnitude velocity _holder < AGH_HOOK_REST) then {
                if ((_l get "restSince") < 0) then { _l set ["restSince", _now] };
            } else { _l set ["restSince", -1] };
            if ((_l get "restSince") >= 0 && { _now - (_l get "restSince") >= AGH_HOOK_REST_TIME } && { !isNil { _holder getVariable "agh_hook_laid" } }) then {
                _l set ["moving", false];
                ["agh_looseRest", [_holder, _l get "key"]] call CBA_fnc_localEvent;
            };
        };
    };
} forEach _list;
if (agh_loose_eh >= 0 && { (values agh_loose) findIf { _x get "moving" } < 0 }) then {
    removeMissionEventHandler ["EachFrame", agh_loose_eh];
    agh_loose_eh = -1;
};
