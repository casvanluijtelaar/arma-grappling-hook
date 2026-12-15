// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_ropeDraw, on a machine with a player: draws the rope where agh_fnc_ropePose puts
// it, through its holder's hands, as local simple objects of the game's rope segment model, one from each
// point to the next, each a feature drawn as far as the object view distance (agh_fnc_ropeObject; ROPE-01,
// ROPE-05, C4). Far from the camera one object spans the rope's stride of points, scaled to span them, so
// it shows as far as the wall the rope hangs on (agh_fnc_ropeStride). The coil's objects are laid once and
// shown as far as the coil reaches; the hanging part is drawn again once the hands have moved 2 cm, at most
// 20 times a second. Keeps the points it drew, every one of them, in the anchor's local variable agh_ropeDrawn.
#include "..\script_component.hpp"

params ["_anchor"];
if (!hasInterface || {isNull _anchor} || {_anchor getVariable ["agh_rope_removed", false]}) exitWith {};

private _hands = [_anchor] call agh_fnc_ropeHands;
private _key = netId _anchor;
private _stride = _anchor getVariable ["agh_ropeStride", 1];
// [points] call _thin: the points a segment of the stride starts and ends on, the last point kept.
private _thin = {
    params ["_pts"];
    if (_stride <= 1 || {count _pts < 3}) exitWith { _pts };
    private _out = [];
    for "_i" from 0 to (count _pts - 1) step _stride do { _out pushBack (_pts select _i) };
    if ((_out select -1) isNotEqualTo (_pts select -1)) then { _out pushBack (_pts select -1) };
    _out
};
private _entry = agh_rope_drawn getOrDefault [_key, []];
if (_entry isEqualTo []) then {
    // The coil's objects, each from one coil point to the next, laid once and hidden until the coil reaches.
    private _coilObjs = [];
    if (((([_anchor] call agh_fnc_ropeLine) select 0) select 2) - (_anchor getVariable ["agh_length", 0])
        < ((_anchor getVariable ["agh_bottomASL", [0, 0, 0]]) select 2) + 0.01) then {
        private _coil = [[_anchor] call agh_fnc_ropeCoil] call _thin;
        for "_i" from 0 to (count _coil - 2) do {
            private _o = [_coil select _i] call agh_fnc_ropeObject;
            [_o, _coil select _i, _coil select (_i + 1), _stride > 1] call agh_fnc_ropeSegment;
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
private _hangDrawn = [_hang] call _thin;
private _need = count _hangDrawn - 1;
while { count _hangObjs < _need } do { _hangObjs pushBack ([_hangDrawn select 0] call agh_fnc_ropeObject) };
while { count _hangObjs > _need } do { deleteVehicle (_hangObjs deleteAt (count _hangObjs - 1)) };
{ [_x, _hangDrawn select _forEachIndex, _hangDrawn select (_forEachIndex + 1), _stride > 1] call agh_fnc_ropeSegment } forEach _hangObjs;
// A coil object of the stride shows once the coil reaches the point it starts on.
if (_coil != _lastCoil) then {
    { _x hideObject ((_forEachIndex * _stride) >= _coil) } forEach _coilObjs;
};
agh_rope_drawn set [_key, [_anchor, _hangObjs, _coilObjs, _hands, _coil, diag_tickTime]];
_anchor setVariable ["agh_ropeDrawn", [_hang, _hang + (([_anchor] call agh_fnc_ropeCoil) select [1, _coil])] select (_coil > 0)];
