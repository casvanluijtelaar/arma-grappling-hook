// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_ropeDraw, on a machine with a player: draws the rope where agh_fnc_ropePose puts
// it, through its holder's hip, as local simple objects of the game's rope segment model, one from each
// point to the next, each the model at its own size at every distance (agh_fnc_ropeObject; ROPE-01, ROPE-05,
// C4). The coil's objects are laid once and shown as far as the coil reaches; the hanging part is drawn again
// once the hip has moved 2 cm: in any frame within AGH_ROPE_NEAR of the player's view, where a rope beside the hip
// of a swinging climber would show, and at most 20 times a second further off. Keeps the points it drew in the anchor's local
// variable agh_ropeDrawn. Every rope shows the bare hook on its lip (ROPE-05).
#include "..\script_component.hpp"

params ["_anchor"];
if (!hasInterface || {isNull _anchor} || {_anchor getVariable ["agh_rope_removed", false]}) exitWith {};

private _hip = [_anchor] call agh_fnc_ropeHands;
private _key = netId _anchor;
private _entry = agh_rope_drawn getOrDefault [_key, []];
if (_entry isEqualTo []) then {
    // The bare hook on the lip, its prongs over the edge and its shank hanging down the face, the way the rope goes
    // (ROPE-05, the user's decision of 2026-12-18): laid once. Its crown, AGH_HOOK_CROWN down its shank from the
    // model's origin, rests on the lip.
    private _facing = _anchor getVariable ["agh_facing", 0];
    private _out = [sin _facing, cos _facing, 0];
    private _up = vectorNormalized ((_out vectorMultiply 0.2) vectorAdd [0, 0, -1]);
    private _crown = (getPosASL _anchor) vectorAdd (_out vectorMultiply 0.06) vectorAdd [0, 0, 0.02];
    private _hook = createSimpleObject [AGH_BARE_HOOK_DRAWN, _crown, true];
    _hook setVectorDirAndUp [[_out select 1, -(_out select 0), 0], _up];
    _hook setPosASL (_crown vectorAdd (_up vectorMultiply AGH_HOOK_CROWN));
    _entry = [_anchor, [], [], 0, 0, -1, [0, 0, 0], _hook];
    agh_rope_drawn set [_key, _entry];
};
_entry params ["", "_hangObjs", "_coilObjs", "_lastHip", "_lastCoil", "_lastAt", "_lastOff", "_hook"];
if (_lastHip isEqualType [] && {
    (_lastHip isEqualTo [] && {_hip isEqualTo []})
    || {_lastHip isNotEqualTo [] && {_hip isNotEqualTo []} && {(_lastHip distance _hip) < 0.02 || {diag_tickTime - _lastAt < 0.05 && {_hip distance (AGLToASL positionCameraToWorld [0, 0, 0]) > AGH_ROPE_NEAR}}}}
}) exitWith {};

([_anchor, _hip] call agh_fnc_ropeParts) params ["_hang", "_coil", "_off"];
private _need = count _hang - 1;
while { count _hangObjs < _need } do { _hangObjs pushBack ([_hang select 0] call agh_fnc_ropeObject) };
while { count _hangObjs > _need } do { deleteVehicle (_hangObjs deleteAt (count _hangObjs - 1)) };
{ [_x, _hang select _forEachIndex, _hang select (_forEachIndex + 1)] call agh_fnc_ropeSegment } forEach _hangObjs;
// The coil's objects, each from one coil point to the next, laid the first time a coil shows and hidden beyond
// where it reaches. A holder on foot has it at their feet: it is laid there again once they have moved 0.5 m from
// where it lies, so it follows them at no per-frame cost (GUN-02).
private _coilPts = [_anchor] call agh_fnc_ropeCoil;
if (_coil > 0 && { _coilObjs isEqualTo [] }) then {
    for "_i" from 0 to (count _coilPts - 2) do {
        private _o = [_coilPts select _i] call agh_fnc_ropeObject;
        _o hideObject true;
        _coilObjs pushBack _o;
    };
    _lastOff = [1e9, 0, 0];
    _lastCoil = -1;
};
if (_coilObjs isNotEqualTo [] && { (_off distance _lastOff) > [0.001, 0.5] select (_off isNotEqualTo [0, 0, 0]) }) then {
    { [_x, (_coilPts select _forEachIndex) vectorAdd _off, (_coilPts select (_forEachIndex + 1)) vectorAdd _off] call agh_fnc_ropeSegment } forEach _coilObjs;
    _lastOff = _off;
};
if (_coil != _lastCoil) then {
    { _x hideObject (_forEachIndex >= _coil) } forEach _coilObjs;
};
agh_rope_drawn set [_key, [_anchor, _hangObjs, _coilObjs, _hip, _coil, diag_tickTime, _lastOff, _hook]];
_anchor setVariable ["agh_ropeDrawn", [_hang, _hang + ((_coilPts select [1, _coil]) apply { _x vectorAdd _lastOff })] select (_coil > 0)];
