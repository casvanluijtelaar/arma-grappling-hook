// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [holder] call agh_fnc_looseLay, on a machine with a player that did not see the hook fly, a player who joined
// later among them: lays the loose rope of a missed hook at rest once (ROPE-11, C18), from the hook's eye toward the
// origin the server keeps on it, agh_origin, each part on the surface found below it, the rest coiled where it ends
// if the rope is longer than the way back. No per-frame cost.
#include "..\script_component.hpp"

params ["_holder"];
if (!hasInterface || { isNull _holder } || { !isNil { _holder getVariable "agh_loose_key" } }) exitWith {};
private _origin = _holder getVariable ["agh_origin", []];
if !(_origin isEqualTypeArray [0, 0, 0]) exitWith {};
private _mag = (magazineCargo _holder) param [0, ""];
if (_mag isEqualTo "") exitWith {};
private _len = [agh_ropeLengthShort, agh_ropeLengthLong] select (getText (configFile >> "CfgMagazines" >> _mag >> "agh_version") == "long");
private _eye = (getPosASL _holder) vectorAdd ((vectorUp _holder) vectorMultiply AGH_HOOK_EYE);
private _across = [(_origin select 0) - (_eye select 0), (_origin select 1) - (_eye select 1), 0];
private _way = (vectorMagnitude _across) min _len;
private _dir = if (vectorMagnitude _across > 0.01) then { vectorNormalized _across } else { [0, 1, 0] };
// Stations from the far end toward the hook, as a hook that flew from there records them, all at rest.
private _st = [];
private _count = floor (_way / AGH_LOOSE_STEP);
for "_i" from _count to 1 step -1 do {
    private _p = _eye vectorAdd (_dir vectorMultiply (_i * AGH_LOOSE_STEP));
    _p set [2, (_eye select 2) + 0.5];
    private _f = [_p] call agh_fnc_looseFloor;
    _st pushBack [[_p select 0, _p select 1, _f], -1e6, _f];
};
if (_st isEqualTo []) then { _st pushBack [_eye, -1e6, [_eye] call agh_fnc_looseFloor] };
private _end = (_st select 0) select 0;
private _coil = [_end];
private _p = _end;
private _phi = 0;
private _arc = 0;
while { (count _coil - 1) * AGH_ROPE_SEG < (_len - _way) + AGH_ROPE_SEG } do {
    _phi = _phi + 0.05;
    private _r = 0.15 + 0.0072 * _phi;
    private _q = _end vectorAdd [_r * cos deg _phi - 0.15, _r * sin deg _phi, 0];
    _arc = _arc + (_q distance _p);
    _p = _q;
    if (_arc >= AGH_ROPE_SEG) then { _coil pushBack _q; _arc = 0 };
};
private _coilObjs = [];
for "_i" from 0 to (count _coil - 2) do {
    private _o = [_coil select _i] call agh_fnc_ropeObject;
    [_o, _coil select _i, _coil select (_i + 1)] call agh_fnc_ropeSegment;
    _coilObjs pushBack _o;
};
agh_loose_next = agh_loose_next + 1;
private _key = agh_loose_next;
private _l = createHashMapFromArray [
    ["key", _key], ["proj", objNull], ["holder", _holder], ["hook", objNull], ["len", _len], ["origin", _origin],
    ["st", _st], ["eye", _eye], ["state", "lying"], ["landAt", -1],
    ["coil", _coil], ["coilZ", (_coil select 0) select 2], ["coilObjs", _coilObjs], ["coilShown", count _coilObjs], ["pool", createHashMap],
    ["restSince", -1], ["moving", false]
];
agh_loose set [_key, _l];
_holder setVariable ["agh_loose_key", _key];
_holder addEventHandler ["Deleted", { [(_this select 0) getVariable ["agh_loose_key", -1]] call agh_fnc_looseRemove }];
[_l] call agh_fnc_loosePose;
["agh_looseRest", [_holder, _key]] call CBA_fnc_localEvent;
