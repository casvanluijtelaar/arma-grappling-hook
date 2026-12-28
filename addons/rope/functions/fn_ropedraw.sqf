// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_ropeDraw, on a machine with a player: draws the rope where agh_fnc_ropePose puts
// it, through its holder's hip, as local objects of the game's rope segment model, one from each
// point to the next, each the model at its own size at every distance (agh_fnc_ropeObject; ROPE-01, ROPE-05,
// C4). The hanging part of a rope nobody is on is laid once, and hidden while the rope is held, when objects made to
// move stand in for it, so no simple object of a rope is ever moved (PERF-02, PERF-05). The coil's objects are laid the
// first time the coil reaches them and shown as far as it reaches; the hanging part of a held rope is drawn again
// once the hip has moved 2 cm: in any frame within AGH_ROPE_NEAR of the player's view, where a rope beside the hip
// of a swinging climber would show, and at most 20 times a second further off. Keeps the points it drew in the anchor's local
// variable agh_ropeDrawn. Every rope shows the bare hook on its lip (ROPE-05).
// A laid rope is drawn by agh_fnc_layDraw.
#include "..\script_component.hpp"

params ["_anchor"];
if (!hasInterface || {isNull _anchor} || {_anchor getVariable ["agh_rope_removed", false]}) exitWith {};
if (!isNil { _anchor getVariable "agh_corners" }) exitWith { [_anchor] call agh_fnc_layDraw };

private _hip = [_anchor] call agh_fnc_ropeHands;
private _key = netId _anchor;
private _entry = agh_rope_drawn getOrDefault [_key, []];
if (_entry isEqualTo []) then {
    // The bare hook on the lip, its prongs over the edge and its shank hanging down the face, the way the rope goes
    // (ROPE-05, the user's decision of 2026-12-18): laid once. Its crown, AGH_HOOK_CROWN down its shank from the
    // model's origin, rests on the lip (agh_fnc_lipHook), and the rope leaves it at its eye (agh_fnc_ropeParts).
    private _facing = _anchor getVariable ["agh_facing", 0];
    private _out = [sin _facing, cos _facing, 0];
    ([_anchor] call agh_fnc_lipHook) params ["_crown", "_up"];
    private _hook = createSimpleObject [AGH_BARE_HOOK_DRAWN, _crown, true];
    _hook setVectorDirAndUp [[_out select 1, -(_out select 0), 0], _up];
    _hook setPosASL (_crown vectorAdd (_up vectorMultiply AGH_HOOK_CROWN));
    _entry = [_anchor, [], [], 0, 0, -1, _hook, []];
    agh_rope_drawn set [_key, _entry];
};
_entry params ["", "_hangObjs", "_coilObjs", "_lastHip", "_lastCoil", "_lastAt", "_hook", "_restObjs"];
if (_lastHip isEqualType [] && {
    (_lastHip isEqualTo [] && {_hip isEqualTo []})
    || {_lastHip isNotEqualTo [] && {_hip isNotEqualTo []} && {(_lastHip distance _hip) < 0.02 || {diag_tickTime - _lastAt < 0.05 && {_hip distance (AGLToASL positionCameraToWorld [0, 0, 0]) > AGH_ROPE_NEAR}}}}
}) exitWith {};

([_anchor, _hip] call agh_fnc_ropeParts) params ["_hang", "_coil"];
private _held = _hip isNotEqualTo [];
// _hangObjs is what shows the hanging part now: _restObjs of a rope nobody is on, else the objects made to move.
if (_held isNotEqualTo (_lastHip isEqualType [] && { _lastHip isNotEqualTo [] })) then {
    { _x hideObject _held } forEach _restObjs;
    if (!_held) then { deleteVehicle _hangObjs };
    _hangObjs = [_restObjs, []] select _held;
};
if (_held || { _restObjs isEqualTo [] }) then {
    private _need = count _hang - 1;
    while { count _hangObjs < _need } do { _hangObjs pushBack ([_hang select 0, _held] call agh_fnc_ropeObject) };
    while { count _hangObjs > _need } do { deleteVehicle (_hangObjs deleteAt (count _hangObjs - 1)) };
    { [_x, _hang select _forEachIndex, _hang select (_forEachIndex + 1)] call agh_fnc_ropeSegment } forEach _hangObjs;
    if (!_held) then { _restObjs = _hangObjs };
};
// The coil's objects, each from one coil point to the next, laid the first time the coil reaches them, so none is made
// that never shows, and hidden beyond where it reaches.
private _coilPts = [_anchor] call agh_fnc_ropeCoil;
for "_i" from (count _coilObjs) to (_coil - 1) do {
    private _o = [_coilPts select _i] call agh_fnc_ropeObject;
    [_o, _coilPts select _i, _coilPts select (_i + 1)] call agh_fnc_ropeSegment;
    _coilObjs pushBack _o;
};
if (_coil != _lastCoil) then {
    { _x hideObject (_forEachIndex >= _coil) } forEach _coilObjs;
};
agh_rope_drawn set [_key, [_anchor, _hangObjs, _coilObjs, _hip, _coil, diag_tickTime, _hook, _restObjs]];
_anchor setVariable ["agh_ropeDrawn", [_hang, _hang + (_coilPts select [1, _coil])] select (_coil > 0)];
