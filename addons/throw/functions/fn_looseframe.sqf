// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// One frame of the hooks in flight this machine draws and the loose ropes it made (ROPE-11, C18), or of the one given.
// A hook in flight: the rope's end, on the machine that made it, is held AGH_LOOSE_BACK behind where the hook is, with
// its velocity, so the engine trails the rope behind it and the hook never meets it; the bare hook follows,
// pointing along its travel, on every machine where the engine draws the rope to start, some 0.1 s of its travel behind
// the rope's simulated end (agh_fnc_looseDrawn), so a player sees the two joined: the rope this machine made, and
// elsewhere the maker's, shown only once that rope is drawn here. A
// hook that touched waits for what the server decides: a rope that goes up takes the loose rope's place (agh_ropeUp,
// in xeh_postinit), a missed hook the server makes there takes the hook's (the ground holder, drawn as the bare hook),
// the rope's end tied to it, and with neither within AGH_LOOSE_WAIT both go. What takes the hook's place is hidden
// here until the drawn hook, which flies on with its rope as drawn, is there (agh_fnc_looseShow). Once the missed hook lies at rest where
// the server laid it, the rope is the engine's alone and this handler holds it no more, at no per-frame script
// (PERF-01); the handler ends when nothing needs it.
#include "..\script_component.hpp"

private _list = if (_this isEqualType [] && { _this isNotEqualTo [] }) then { [_this select 0] } else { values agh_loose };
private _now = time;
// [loose, nearASL] call _farFind, on a machine that did not make the hook's rope: the end of its rope, the maker's
// agh_loose_end, once it is on this machine, or objNull. It is the nearest end within AGH_LOOSE_FIND of the hook that
// no other hook here has, not tied to a missed hook, marked with the hook's thrower, or not yet marked.
private _farFind = {
    params ["_l", "_near"];
    private _far = _l get "far";
    if (!isNull _far || { _l get "farSeen" }) exitWith { _far };
    private _taken = (values agh_loose) apply { _x get "far" };
    private _free = (nearestObjects [ASLToAGL _near, ["agh_loose_end"], AGH_LOOSE_FIND]) select { !(_x in _taken) && { isNull attachedTo _x } };
    private _by = _l get "by";
    _far = (_free select { (_x getVariable ["agh_loose_by", objNull]) isEqualTo _by }) param [0, (_free select { isNil { _x getVariable "agh_loose_by" } }) param [0, objNull]];
    if (!isNull _far) then {
        _l set ["far", _far];
        _l set ["farSeen", true];
    };
    _far
};
// [end] call _farAt: the end of the rope at that end object as this machine has it, ASL.
private _farAt = {
    params ["_far"];
    private _r = (ropes _far) param [0, objNull];
    if (isNull _r) then { getPosASLVisual _far } else { AGLToASL ((ropeEndPosition _r) select 0) }
};
// [loose, rope, endASL] call _tieHook: puts the drawn bare hook, as it is turned, with its eye where the rope is drawn
// to start, and shows it once the rope is drawn. An object's world position is the middle of its model's box, which lies
// off the model's origin by the model's bounding centre.
private _tieHook = {
    params ["_l", "_rope", "_endAt"];
    private _hook = _l get "hook";
    private _tie = [_l, _rope, _endAt] call agh_fnc_looseDrawn;
    if (isNull _hook || { _tie isEqualTo [] }) exitWith {};
    _hook setPosWorld (_tie vectorAdd ((vectorUp _hook) vectorMultiply (((boundingCenter _hook) select 2) - AGH_HOOK_EYE)));
    if (isObjectHidden _hook) then { _hook hideObject false };
};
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
                private _rope = _l get "rope";
                private _tie = _eye;
                if (!isNull _end) then {
                    // Never ahead of the hook: a shell ends on the first thing it touches, its own rope too, and a guess
                    // of the next frame's time puts the end ahead of it in a short frame after a long one.
                    _end setPosASL (_eye vectorAdd (_back vectorMultiply AGH_LOOSE_BACK));
                    _end setVelocity _v;
                    _tie = AGLToASL ((ropeEndPosition _rope) select 0);
                } else {
                    // Another machine's hook: its rope's end is the maker's, which reaches this machine with the engine's
                    // updates of it, metres behind this machine's own copy of the hook, so the bare hook is drawn on that
                    // rope, tied to it in every frame (ROPE-11); until the rope is drawn here it is not shown.
                    private _far = [_l, _eye] call _farFind;
                    if (!isNull _far) then {
                        _rope = (ropes _far) param [0, objNull];
                        _tie = [_far] call _farAt;
                    };
                };
                if (!isNull _hook) then {
                    // Crown first, the rope tied at its eye behind it.
                    private _side = [[0, 0, 1], [1, 0, 0]] select (abs (_back select 2) > 0.9);
                    _hook setVectorDirAndUp [vectorNormalized (_back vectorCrossProduct _side), _back];
                    [_l, _rope, _tie] call _tieHook;
                };
                _l set ["eye", _eye];
            };
        };
        if ((_l get "state") in ["landed", "joining"] && { isNull _end }) then {
            // Another machine's hook that touched: its bare hook stays with the maker's rope, whose end the maker
            // holds where the hook touched, until the missed hook or a rope takes its place.
            private _far = _l get "far";
            if (!isNull _far) then {
                private _at = [_far] call _farAt;
                _l set ["eye", _at];
                // Crown first as it flew, the rope tied at its eye.
                [_l, (ropes _far) param [0, objNull], _at] call _tieHook;
                private _on = attachedTo _far;
                if ((_l get "state") isEqualTo "landed" && { !isNull _on }) then {
                    [_l, _on] call agh_fnc_looseShow;
                    if ((_l get "state") isEqualTo "landed") then { [_l get "key"] call agh_fnc_looseRemove };
                };
            } else {
                // The maker took its rope down: a rope went up in its place, or nothing did.
                if (_l get "farSeen") exitWith { [_l get "key"] call agh_fnc_looseRemove };
            };
        };
        if ((_l get "state") isEqualTo "landed") then {
            // Held where the hook touched until the server's missed hook is there to tie it to.
            if (!isNull _end) then {
                _end setPosASL (_l get "eye");
                _end setVelocity [0, 0, 0];
                [_l, _l get "rope", _l get "eye"] call _tieHook;
            };
            private _h = (nearestObjects [ASLToAGL (_l get "eye"), ["agh_hook_holder"], 4]) select { isNil { _x getVariable "agh_loose_key" } };
            if (_h isNotEqualTo []) then {
                [_l, _h select 0] call agh_fnc_looseShow;
                if (isNull _end) exitWith {
                    if ((_l get "state") isEqualTo "landed") then { [_l get "key"] call agh_fnc_looseRemove };
                };
                [_l, _h select 0] call agh_fnc_looseTie;
                _l set ["state", "lying"];
            } else {
                if (_now - (_l get "landAt") > AGH_LOOSE_WAIT) then { [_l get "key"] call agh_fnc_looseRemove };
            };
        };
        if ((_l get "state") isEqualTo "lying") then {
            private _holder = _l get "holder";
            if (isNull _holder) exitWith { [_l get "key"] call agh_fnc_looseRemove };
            _l set ["eye", getPosASL _end];
            if (!isNull _hook) then { [_l, _l get "rope", _l get "eye"] call _tieHook };
            if (vectorMagnitude velocity _holder < AGH_HOOK_REST) then {
                if ((_l get "restSince") < 0) then { _l set ["restSince", _now] };
            } else { _l set ["restSince", -1] };
            if ((_l get "restSince") >= 0 && { _now - (_l get "restSince") >= AGH_HOOK_REST_TIME } && { !isNil { _holder getVariable "agh_hook_laid" } }) then {
                _l set ["moving", false];
                ["agh_looseRest", [_holder, _l get "key"]] call CBA_fnc_localEvent;
            };
        };
        if ((_l get "state") isEqualTo "joining" && { !isNull _end }) then {
            // A rope went up where this hook caught: its end stays where the hook touched until the drawn hook is there.
            _end setPosASL (_l get "eye");
            _end setVelocity [0, 0, 0];
            [_l, _l get "rope", _l get "eye"] call _tieHook;
        };
        // The drawn hook has come to where its rope ends: what took its place shows, and it goes. A loose rope and the rope
        // that takes its place are never both there for more than 0.1 s (ROPE-11), so a caught one goes before that.
        private _showAt = _l get "showAt";
        private _late = _now + diag_deltaTime - _showAt > ([AGH_LOOSE_JOIN_WAIT, AGH_LOOSE_OVERLAP] select ((_l get "state") isEqualTo "joining"));
        if (_showAt >= 0 && { _late || { ((_l get "drawn") distance (_l get "eye")) < AGH_LOOSE_JOINED } }) then {
            if ((_l get "state") isEqualTo "joining") exitWith { [_l get "key"] call agh_fnc_looseRemove };
            [_l] call agh_fnc_looseShown;
        };
    };
} forEach _list;
if (agh_loose_eh >= 0 && { (values agh_loose) findIf { _x get "moving" } < 0 }) then {
    removeMissionEventHandler ["EachFrame", agh_loose_eh];
    agh_loose_eh = -1;
};
