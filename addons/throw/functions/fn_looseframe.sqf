// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// One frame of the loose ropes this machine draws (ROPE-11, C18), or of the one given. A hook in flight: its bare
// hook follows it, pointing along its travel, and a station is recorded each AGH_LOOSE_STEP of its path. A hook that
// touched waits for what the server decides: a rope that goes up takes the loose rope's place (agh_ropeUp, in
// xeh_postinit), a missed hook the server makes there takes the hook's (the ground holder, drawn as the bare hook),
// and with neither within AGH_LOOSE_WAIT the loose rope goes. A missed hook's rope follows it as it falls. Each
// frame the rope is posed and drawn (agh_fnc_loosePose); once every part lies on what is below it and the missed
// hook is at rest, the rope is laid and drawn no more, at no per-frame cost (PERF-01), and the handler ends when no
// loose rope moves.
#include "..\script_component.hpp"

private _list = if (_this isEqualType [] && { _this isNotEqualTo [] }) then { [_this select 0] } else { values agh_loose };
private _now = time;
{
    private _l = _x;
    if (_l get "moving") then {
        private _state = _l get "state";
        if (_state isEqualTo "flying") then {
            private _p = _l get "proj";
            if (isNull _p) then {
                _l set ["state", "landed"];
                _l set ["landAt", _now];
            } else {
                // Where the projectile is simulated, not where the frame shows it: the frame's position runs ahead of
                // it between simulation steps, and a rope drawn there stands where the projectile flies next.
                private _eye = getPosASL _p;
                private _v = velocity _p;
                // The bare hook points along its travel, its crown first and the rope tied at its eye behind it.
                private _back = if (vectorMagnitude _v > 0.5) then { vectorNormalized (_v vectorMultiply -1) } else { [0, 0, 1] };
                private _side = [[0, 0, 1], [1, 0, 0]] select (abs (_back select 2) > 0.9);
                private _hook = _l get "hook";
                _hook setVectorDirAndUp [vectorNormalized (_back vectorCrossProduct _side), _back];
                _hook setPosASL (_eye vectorAdd (_back vectorMultiply -AGH_HOOK_EYE));
                // A station each AGH_LOOSE_STEP along the path from the last one.
                private _st = _l get "st";
                private _last = (_st select -1) select 0;
                private _d = _eye distance _last;
                if (_d >= AGH_LOOSE_STEP) then {
                    private _dir = (_eye vectorDiff _last) vectorMultiply (1 / _d);
                    for "_k" from 1 to floor (_d / AGH_LOOSE_STEP) do {
                        private _s = _last vectorAdd (_dir vectorMultiply (_k * AGH_LOOSE_STEP));
                        _st pushBack [_s, _now, [_s] call agh_fnc_looseFloor];
                    };
                };
                _l set ["eye", _eye];
            };
        };
        if ((_l get "state") isEqualTo "landed") then {
            private _eye = _l get "eye";
            private _h = (nearestObjects [ASLToAGL _eye, ["agh_hook_holder"], 4]) select { isNil { _x getVariable "agh_loose_key" } };
            if (_h isNotEqualTo []) then {
                private _holder = _h select 0;
                _holder setVariable ["agh_loose_key", _l get "key"];
                _l set ["holder", _holder];
                _l set ["state", "lying"];
                deleteVehicle (_l get "hook");
                _holder addEventHandler ["Deleted", { [(_this select 0) getVariable ["agh_loose_key", -1]] call agh_fnc_looseRemove }];
            } else {
                if (_now - (_l get "landAt") > AGH_LOOSE_WAIT) then { [_l get "key"] call agh_fnc_looseRemove };
            };
        };
        if ((_l get "state") isEqualTo "lying") then {
            private _holder = _l get "holder";
            if (isNull _holder) exitWith { [_l get "key"] call agh_fnc_looseRemove };
            _l set ["eye", (getPosASLVisual _holder) vectorAdd ((vectorUpVisual _holder) vectorMultiply AGH_HOOK_EYE)];
            if (vectorMagnitude velocity _holder < AGH_HOOK_REST) then {
                if ((_l get "restSince") < 0) then { _l set ["restSince", _now] };
            } else { _l set ["restSince", -1] };
        };
        if ((_l get "key") in agh_loose) then {
            private _settled = [_l] call agh_fnc_loosePose;
            if (_settled && { (_l get "state") isEqualTo "lying" } && { (_l get "restSince") >= 0 } && { _now - (_l get "restSince") >= AGH_HOOK_REST_TIME }
                && { !isNil { (_l get "holder") getVariable "agh_hook_laid" } }) then {
                // At rest: laid once more where the hook lies, and drawn no more.
                _l set ["eye", (getPosASL (_l get "holder")) vectorAdd ((vectorUp (_l get "holder")) vectorMultiply AGH_HOOK_EYE)];
                [_l] call agh_fnc_loosePose;
                _l set ["moving", false];
                ["agh_looseRest", [_l get "holder", _l get "key"]] call CBA_fnc_localEvent;
            };
        };
    };
} forEach _list;
if (agh_loose_eh >= 0 && { (values agh_loose) findIf { _x get "moving" } < 0 }) then {
    removeMissionEventHandler ["EachFrame", agh_loose_eh];
    agh_loose_eh = -1;
};
