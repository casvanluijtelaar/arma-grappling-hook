// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [entry] call agh_fnc_simStep: one step of 1/AGH_PHYS_RATE s of a rope or loose rope this machine steps (C4,
// C18). Returns "awake" while it moves, "asleep" once at rest (ROPE-09, PERF-01) and "gone" when it is to go.
//   A rope: while someone holds it, the rope runs through their hip as this machine sees it (agh_fnc_ropeHands),
//   pinned there, with the length of rope above the hip their machine has (their hold) or the server shares
//   (agh_rope_above); above the hip it is one straight length from the top (ROPE-01, until M14), and only the
//   rope below the hip is stepped. Nobody on it, it is stepped until it is at rest.
//   A loose rope: its first point is held to the hook this machine draws, in flight, then the missed hook that
//   lies where it touched, found within 3 m of where the hook went; it goes when that is picked up. A hook as far
//   from where it left as its rope is long loses its speed there on the thrower's machine and falls straight
//   down (ROPE-11).
#include "..\script_component.hpp"

params ["_e"];
private _dt = 1 / AGH_PHYS_RATE;
private _r = _e get "rope";
private _o = _e get "obj";
private _pos = _r get "pos";

if ((_e get "kind") isEqualTo "anchor") exitWith {
    if (isNull _o) exitWith { "gone" };
    private _sp = _e get "sp";
    private _n = count _pos;
    private _hip = [_o] call agh_fnc_ropeHands;
    private _h = _e get "hip";
    if (_hip isNotEqualTo []) then {
        private _holder = _o getVariable ["agh_holder", objNull];
        private _hold = missionNamespace getVariable ["agh_climb_hold", createHashMap];
        private _above = if (local _holder && { (_hold getOrDefault ["anchor", objNull]) isEqualTo _o }) then {
            _hold getOrDefault ["len", _e get "length"]
        } else {
            _o getVariable ["agh_rope_above", _e get "length"]
        };
        _above = (_above max _sp) min ((_e get "length") - _sp);
        if (_h < 0) then {
            // Taking hold: the hip is the point of the rope at that length from the top.
            private _len = _r get "len";
            { _len set [_forEachIndex, _sp] } forEach _len;
            _h = ((floor (_above / _sp)) max 1) min (_n - 2);
            private _over = (_above - _h * _sp) min (0.99 * _sp);
            _len set [_h - 1, _sp + _over];
            _len set [_h, _sp - _over];
            _e set ["above", _above];
            _e set ["hipWas", _hip];
            [_r] call agh_fnc_physRest;
        } else {
            private _ds = _above - (_e get "above");
            while { abs _ds > 0.0001 } do {
                private _d = (_ds max (-0.4 * _sp)) min (0.4 * _sp);
                _h = [_r, _h, _d, _sp] call agh_fnc_physFeed;
                _ds = _ds - _d;
            };
            _e set ["above", _above];
        };
        _e set ["hip", _h];
        (_r get "winv") set [_h, 0];
        // The hip's velocity from where the last step had it: a frame between steps may have moved the point.
        private _was = _e getOrDefault ["hipWas", _hip];
        _e set ["hipWas", _hip];
        _pos set [_h, _hip];
        (_r get "vel") set [_h, (_hip vectorDiff _was) vectorMultiply (1 / _dt)];
        [_r, _e get "world", _dt, AGH_PHYS_PASSES, AGH_PHYS_STRETCH, _h - 1] call agh_fnc_physStep;
        "awake"
    } else {
        if (_h >= 0) then {
            (_r get "winv") set [_h, 1 / (_r get "pointMass")];
            _e set ["hip", -1];
            [_r] call agh_fnc_physRest;
        };
        [_r, _e get "world", _dt, AGH_PHYS_PASSES, AGH_PHYS_STRETCH, 0] call agh_fnc_physStep;
        ["awake", "asleep"] select ([_r, _dt] call agh_fnc_physRest)
    }
};

// A loose rope.
if (isNull _o) then {
    if (_e get "held") exitWith { _o = "picked" };
    if ((_e get "lostAt") < 0) then { _e set ["lostAt", time] };
    private _near = (nearestObjects [ASLToAGL (_e get "last"), ["agh_hook_holder"], 3]) select {
        private _h = _x;
        (values agh_sim) findIf { (_x get "obj") isEqualTo _h } < 0
    };
    if (_near isNotEqualTo []) then {
        _o = _near select 0;
        _e set ["obj", _o];
        _e set ["held", true];
        // Picked up, the holder goes, and the rope with it, at rest or not.
        _o addEventHandler ["Deleted", {
            params ["_h"];
            { if ((_y get "obj") isEqualTo _h) then { [_x] call agh_fnc_simRemove } } forEach +agh_sim;
        }];
    };
};
if (_o isEqualTo "picked") exitWith { "gone" };
private _flying = !isNull _o && { (typeOf _o) isEqualTo "agh_ammo_hook" };
if (!_flying && { !(_e get "landed") }) then {
    _e set ["landed", true];
    private _damp = _r get "damp";
    for "_i" from 1 to (count _damp - 1) do { _damp set [_i, AGH_PHYS_DAMPING] };
    [_r] call agh_fnc_physRest;
};
private _at = _e get "last";
private _v = [0, 0, 0];
if (!isNull _o) then {
    _at = getPosASLVisual _o;
    _v = velocity _o;
    if (_flying && { local _o } && { !(_e get "ranOut") } && { (_at distance (_e get "origin")) >= (_e get "length") }) then {
        _o setVelocity [0, 0, 0];
        _v = [0, 0, 0];
        _e set ["ranOut", true];
    };
};
_e set ["last", _at];
_pos set [0, _at];
(_r get "vel") set [0, _v];
[_r, _e get "world", _dt, AGH_PHYS_PASSES, AGH_PHYS_STRETCH, 0] call agh_fnc_physStep;
if (!isNull _o) then { _o setVariable ["agh_looseRope", +_pos] };
if (_flying) exitWith { "awake" };
// A hook not yet found where it went keeps its rope awake for up to 10 s.
if (isNull _o && { time - (_e get "lostAt") < 10 }) exitWith { "awake" };
["awake", "asleep"] select ([_r, _dt] call agh_fnc_physRest)
