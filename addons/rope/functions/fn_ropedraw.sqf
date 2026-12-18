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
// variable agh_ropeDrawn. With the rope's physics live (agh_physLive, SPK-10) it makes sure this machine steps
// and draws the rope with it instead (agh_fnc_simAnchor), and sets it moving.
#include "..\script_component.hpp"

params ["_anchor"];
if (!hasInterface || {isNull _anchor} || {_anchor getVariable ["agh_rope_removed", false]}) exitWith {};
if (agh_physLive) exitWith {
    [_anchor] call agh_fnc_simAnchor;
    [_anchor] call agh_fnc_simWake;
};

private _hip = [_anchor] call agh_fnc_ropeHands;
private _key = netId _anchor;
private _entry = agh_rope_drawn getOrDefault [_key, []];
if (_entry isEqualTo []) then {
    // The coil's objects, each from one coil point to the next, laid once and hidden until the coil reaches.
    private _coilObjs = [];
    if (((([_anchor] call agh_fnc_ropeLine) select 0) select 2) - (_anchor getVariable ["agh_length", 0])
        < ((_anchor getVariable ["agh_bottomASL", [0, 0, 0]]) select 2) + 0.01) then {
        private _coil = [_anchor] call agh_fnc_ropeCoil;
        for "_i" from 0 to (count _coil - 2) do {
            private _o = [_coil select _i] call agh_fnc_ropeObject;
            [_o, _coil select _i, _coil select (_i + 1)] call agh_fnc_ropeSegment;
            _o hideObject true;
            _coilObjs pushBack _o;
        };
    };
    _entry = [_anchor, [], _coilObjs, 0, 0, -1];
    agh_rope_drawn set [_key, _entry];
};
_entry params ["", "_hangObjs", "_coilObjs", "_lastHip", "_lastCoil", "_lastAt"];
if (_lastHip isEqualType [] && {
    (_lastHip isEqualTo [] && {_hip isEqualTo []})
    || {_lastHip isNotEqualTo [] && {_hip isNotEqualTo []} && {(_lastHip distance _hip) < 0.02 || {diag_tickTime - _lastAt < 0.05 && {_hip distance (AGLToASL positionCameraToWorld [0, 0, 0]) > AGH_ROPE_NEAR}}}}
}) exitWith {};

([_anchor, _hip] call agh_fnc_ropeParts) params ["_hang", "_coil"];
private _need = count _hang - 1;
while { count _hangObjs < _need } do { _hangObjs pushBack ([_hang select 0] call agh_fnc_ropeObject) };
while { count _hangObjs > _need } do { deleteVehicle (_hangObjs deleteAt (count _hangObjs - 1)) };
{ [_x, _hang select _forEachIndex, _hang select (_forEachIndex + 1)] call agh_fnc_ropeSegment } forEach _hangObjs;
if (_coil != _lastCoil) then {
    { _x hideObject (_forEachIndex >= _coil) } forEach _coilObjs;
};
agh_rope_drawn set [_key, [_anchor, _hangObjs, _coilObjs, _hip, _coil, diag_tickTime]];
_anchor setVariable ["agh_ropeDrawn", [_hang, _hang + (([_anchor] call agh_fnc_ropeCoil) select [1, _coil])] select (_coil > 0)];
