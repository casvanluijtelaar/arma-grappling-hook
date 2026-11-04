// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_ropeDraw, on a machine with a player: draws the rope where agh_fnc_ropePose puts
// it, through its holder's hands, as local simple objects of the game's rope segment model, one from each
// point to the next, each drawn as far as the object view distance (agh_fnc_ropeObject; ROPE-01, ROPE-05,
// C4). The coil's objects are laid once and shown as far as the coil reaches; the hanging part is drawn again once the hands have moved 2 cm, at most 20 times a second.
// Keeps the points it drew in the anchor's local variable agh_ropeDrawn.
#include "..\script_component.hpp"

params ["_anchor"];
if (!hasInterface || {isNull _anchor} || {_anchor getVariable ["agh_rope_removed", false]}) exitWith {};

private _hands = [_anchor] call agh_fnc_ropeHands;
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
_entry params ["", "_hangObjs", "_coilObjs", "_lastHands", "_lastCoil", "_lastAt"];
if (_lastHands isEqualType [] && {
    (_lastHands isEqualTo [] && {_hands isEqualTo []})
    || {_lastHands isNotEqualTo [] && {_hands isNotEqualTo []} && {(_lastHands distance _hands) < 0.02 || {diag_tickTime - _lastAt < 0.05}}}
}) exitWith {};

([_anchor, _hands] call agh_fnc_ropeParts) params ["_hang", "_coil"];
private _need = count _hang - 1;
while { count _hangObjs < _need } do { _hangObjs pushBack ([_hang select 0] call agh_fnc_ropeObject) };
while { count _hangObjs > _need } do { deleteVehicle (_hangObjs deleteAt (count _hangObjs - 1)) };
{ [_x, _hang select _forEachIndex, _hang select (_forEachIndex + 1)] call agh_fnc_ropeSegment } forEach _hangObjs;
if (_coil != _lastCoil) then {
    for "_i" from (_coil min _lastCoil) to ((_coil max _lastCoil) - 1) do { (_coilObjs select _i) hideObject (_i >= _coil) };
};
agh_rope_drawn set [_key, [_anchor, _hangObjs, _coilObjs, _hands, _coil, diag_tickTime]];
_anchor setVariable ["agh_ropeDrawn", [_hang, _hang + (([_anchor] call agh_fnc_ropeCoil) select [1, _coil])] select (_coil > 0)];
