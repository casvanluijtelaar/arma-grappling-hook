// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_simAnchor, on the server and every machine with a player: the rope this machine steps
// for the anchor (C4), made once from the rope's state alone, so every machine starts it alike (MP-01,
// PLAT-08): points AGH_PHYS_PER_METRE a metre along the posed rope of agh_fnc_ropeParts, from the top down the
// face to the bottom and its spare length in the coil of agh_fnc_ropeCoil, at rest, and the world it collides
// with found once round the anchor (agh_fnc_physCells). It is stepped until it is at rest (agh_fnc_simTick). A
// machine with a player draws it in the same frame and takes the loose rope of the hook that caught off the
// lip, so the two are never both there nor both gone (ROPE-11). Returns the entry of agh_sim, or nil.
#include "..\script_component.hpp"

params ["_anchor"];
if (isNull _anchor || { _anchor isKindOf "agh_line_anchor" }) exitWith { nil };
private _key = netId _anchor;
private _e = agh_sim get _key;
if (!isNil "_e") exitWith { _e };

private _length = _anchor getVariable ["agh_length", 0];
if (_length <= 0) exitWith { nil };
([_anchor, []] call agh_fnc_ropeParts) params ["_hang", "_coil"];
private _line = _hang + (([_anchor] call agh_fnc_ropeCoil) select [1, _coil]);
private _n = (round (_length * AGH_PHYS_PER_METRE)) max 4;
private _sp = _length / _n;
private _pts = [_line select 0];
private _seg = 1;
private _from = _line select 0;
for "_i" from 1 to _n do {
    // The point _sp further along the posed rope, or its end.
    private _left = _sp;
    private _p = _from;
    while { _left > 0 && { _seg < count _line } } do {
        private _to = _line select _seg;
        private _d = _p distance _to;
        if (_d >= _left) then {
            _p = _p vectorAdd ((_to vectorDiff _p) vectorMultiply (_left / _d));
            _left = 0;
        } else {
            _left = _left - _d;
            _p = _to;
            _seg = _seg + 1;
        };
    };
    _pts pushBack _p;
    _from = _p;
};
private _lens = [];
for "_i" from 1 to _n do { _lens pushBack _sp };
private _r = [_pts, _lens, AGH_PHYS_WEIGHT * _sp] call agh_fnc_physMake;
(_r get "winv") set [0, 0];
private _damp = _r get "damp";
{ _damp set [_forEachIndex, AGH_PHYS_DAMPING] } forEach _damp;

_e = createHashMapFromArray [
    ["kind", "anchor"], ["obj", _anchor], ["rope", _r], ["sp", _sp], ["length", _length],
    ["world", [_line select 0, _length + 2] call agh_fnc_physCells],
    ["acc", 0], ["awake", true], ["hip", -1], ["above", 0], ["objs", []],
    ["steps", 0], ["frames", 0], ["ms", 0], ["msMost", 0]
];
agh_sim set [_key, _e];
if (hasInterface) then {
    [_e] call agh_fnc_simDraw;
    // The hook that caught: its loose rope goes in the frame this rope is drawn.
    private _lip = getPosASL _anchor;
    {
        if ((_y get "kind") isEqualTo "loose" && { (typeOf (_y get "obj")) isNotEqualTo "agh_hook_holder" }
            && { ((_y get "last") distance _lip) < 3 }) then { [_x] call agh_fnc_simRemove };
    } forEach +agh_sim;
};
[_anchor] call agh_fnc_simWake;
_e
