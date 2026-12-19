// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [projectile, magazine] call agh_fnc_looseStart, on a machine with a player, as it sees a hook leave the hand or the
// grapple gun's muzzle: draws the hook as the bare hook pointing along its travel, and its loose rope (ROPE-11,
// C18). The projectile itself is hidden on this machine; a local simple object of the bare hook follows it. The
// rope is tied to the hook's eye and trails along the path this machine sees the hook fly, recorded as stations
// AGH_LOOSE_STEP apart from where it left, each with the time the hook passed it and the surface below it, found
// once (agh_fnc_looseFloor); the length not yet pulled out is coiled where it left, and falls from there onto the
// surface below. One EachFrame handler draws
// every loose rope this machine has while any moves (agh_fnc_looseFrame). Tells nobody of it.
#include "..\script_component.hpp"

params ["_projectile", "_magazine"];
if (!hasInterface || { isNull _projectile }) exitWith {};
private _len = [agh_ropeLengthShort, agh_ropeLengthLong] select (getText (configFile >> "CfgMagazines" >> _magazine >> "agh_version") == "long");
private _origin = getPosASLVisual _projectile;
_projectile hideObject true;
private _hook = createSimpleObject [AGH_BARE_HOOK_DRAWN, _origin, true];

// The coil where the hook left: a flat spiral, from the rope's loose end outward, laid out once on the surface below
// and drawn at the height the hook left from, from which it falls (agh_fnc_loosePose), shown as far as the length not
// yet pulled out reaches.
private _floor = [_origin] call agh_fnc_looseFloor;
private _coil = [];
private _centre = [_origin select 0, _origin select 1, _floor];
private _p = _centre vectorAdd [0.15, 0, 0];
_coil pushBack _p;
private _phi = 0;
private _arc = 0;
while { (count _coil - 1) * AGH_ROPE_SEG < _len } do {
    _phi = _phi + 0.05;
    private _r = 0.15 + 0.0072 * _phi;
    private _q = _centre vectorAdd [_r * cos deg _phi, _r * sin deg _phi, 0];
    _arc = _arc + (_q distance _p);
    _p = _q;
    if (_arc >= AGH_ROPE_SEG) then { _coil pushBack _q; _arc = 0 };
};
private _coilObjs = [];
for "_i" from 0 to (count _coil - 2) do {
    private _o = [_coil select _i] call agh_fnc_ropeObject;
    [_o, _coil select _i, _coil select (_i + 1)] call agh_fnc_ropeSegment;
    _o setPosWorld [(_coil select _i) select 0, (_coil select _i) select 1, (_origin select 2) max _floor];
    _coilObjs pushBack _o;
};

agh_loose_next = agh_loose_next + 1;
private _key = agh_loose_next;
private _l = createHashMapFromArray [
    ["key", _key], ["proj", _projectile], ["holder", objNull], ["hook", _hook], ["len", _len], ["origin", _origin],
    ["st", [[_origin, time, _floor]]], ["eye", _origin], ["state", "flying"], ["landAt", -1],
    ["coil", _coil], ["coilZ", (_origin select 2) max _floor], ["coilObjs", _coilObjs], ["coilShown", count _coilObjs], ["pool", createHashMap],
    ["restSince", -1], ["moving", true]
];
agh_loose set [_key, _l];
_projectile setVariable ["agh_loose_key", _key];
["agh_looseStart", [_projectile, _key]] call CBA_fnc_localEvent;
if (agh_loose_eh < 0) then { agh_loose_eh = addMissionEventHandler ["EachFrame", { [] call agh_fnc_looseFrame }] };
[_l] call agh_fnc_looseFrame;
