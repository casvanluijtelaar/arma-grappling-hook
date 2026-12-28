// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_ropeDraw, on a machine with a player: draws the rope where agh_fnc_ropePose puts it, as local
// objects of the game's rope segment model, one from each point to the next, each the model at its own size at every
// distance (agh_fnc_ropeObject; ROPE-01, ROPE-05, C4), and the bare hook. The whole rope is laid once, as simple objects
// that are never moved (PERF-01, PERF-02, PERF-05). While it is held, those of the part its holder is on are hidden and
// objects made to move stand in for them, drawn again once the hip has moved 2 cm: in any frame within AGH_ROPE_NEAR of
// the player's view, where a rope beside the hip of a swinging climber would show, and at most 20 times a second further
// off. Keeps the points it drew in the anchor's local variable agh_ropeDrawn.
#include "..\script_component.hpp"

params ["_anchor"];
if (!hasInterface || {isNull _anchor} || {_anchor getVariable ["agh_rope_removed", false]}) exitWith {};

private _key = netId _anchor;
if !(_key in agh_rope_drawn) then {
    ([_anchor] call agh_fnc_layPose) params ["_pts", "_coil", "_hookAt"];
    private _all = _pts + _coil;
    private _objs = [];
    for "_i" from 1 to (count _all - 1) do {
        private _o = [_all select (_i - 1)] call agh_fnc_ropeObject;
        [_o, _all select (_i - 1), _all select _i] call agh_fnc_ropeSegment;
        _objs pushBack _o;
    };
    _hookAt params ["_pos", "_dir", "_up"];
    private _hook = createSimpleObject [AGH_BARE_HOOK_DRAWN, _pos, true];
    _hook setVectorDirAndUp [_dir, _up];
    _hook setPosASL _pos;
    agh_rope_drawn set [_key, createHashMapFromArray [
        ["anchor", _anchor], ["laid", _objs], ["hook", _hook], ["moving", []], ["part", -1], ["hip", []], ["at", -1]
    ]];
    _anchor setVariable ["agh_ropeDrawn", _all];
};
private _entry = agh_rope_drawn get _key;
private _hip = [_anchor] call agh_fnc_ropeHands;
private _part = if (_hip isEqualTo []) then { -1 } else { _anchor getVariable "agh_holderPart" };
private _was = _entry get "part";
if (_part == _was && { _part < 0 || { private _last = _entry get "hip"; _last distance _hip < 0.02 || { diag_tickTime - (_entry get "at") < 0.05 && { _hip distance (AGLToASL positionCameraToWorld [0, 0, 0]) > AGH_ROPE_NEAR } } } }) exitWith {};

private _ends = ([_anchor] call agh_fnc_layPose) select 3;
private _laid = _entry get "laid";
private _moving = _entry get "moving";
if (_part != _was) then {
    if (_was >= 0) then {
        (_ends select _was) params ["_from", "_to"];
        { _x hideObject false } forEach (_laid select [_from, _to - _from]);
    };
    if (_part >= 0) then {
        (_ends select _part) params ["_from", "_to"];
        { _x hideObject true } forEach (_laid select [_from, _to - _from]);
    };
    _entry set ["part", _part];
};
if (_part < 0) exitWith {
    deleteVehicle _moving;
    _entry set ["moving", []];
    _anchor setVariable ["agh_ropeDrawn", [_anchor, []] call agh_fnc_ropePose];
};
([_anchor, _hip] call agh_fnc_ropeHeld) params ["_from", "_to", "_held"];
private _need = count _held - 1;
while { count _moving < _need } do { _moving pushBack ([_held select 0, true] call agh_fnc_ropeObject) };
while { count _moving > _need } do { deleteVehicle (_moving deleteAt (count _moving - 1)) };
{ [_x, _held select _forEachIndex, _held select (_forEachIndex + 1)] call agh_fnc_ropeSegment } forEach _moving;
_entry set ["hip", _hip];
_entry set ["at", diag_tickTime];
([_anchor] call agh_fnc_layPose) params ["_pts", "_coil"];
_anchor setVariable ["agh_ropeDrawn", (_pts select [0, _from]) + _held + (_pts select [_to + 1]) + _coil];
