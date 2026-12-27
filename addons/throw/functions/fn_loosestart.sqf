// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [projectile, magazine, maker] call agh_fnc_looseStart, as a machine sees a hook leave the hand or the grapple gun's
// muzzle, thrown or fired alike (ROPE-11, C18). On a machine with a player the projectile is hidden and a local
// object of the bare hook, agh_hook_flying, follows it, pointing along its travel; it is no simple object, as the engine
// moves one at a cost that grows with the ropes drawn near it (PERF-02). The maker, the machine where the thrower is local,
// called once the hook has its speed and, from the grapple gun, its place before the eyes (agh_fnc_thrown), also makes
// the loose rope, the game's own rope with its own physics (agh_fnc_looseRope), of the length of the hook's version,
// its end held just behind the hook, so it starts behind it; the engine puts that rope on every machine. One EachFrame
// handler holds the hook and the rope's end to every hook in flight this machine has (agh_fnc_looseFrame).
#include "..\script_component.hpp"

params ["_projectile", "_magazine", ["_maker", false]];
if (isNull _projectile || { !hasInterface && { !_maker } }) exitWith {};
private _len = [agh_ropeLengthShort, agh_ropeLengthLong] select (getText (configFile >> "CfgMagazines" >> _magazine >> "agh_version") == "long");
private _origin = getPosASLVisual _projectile;
private _hook = objNull;
if (hasInterface) then {
    _projectile hideObject true;
    _hook = "agh_hook_flying" createVehicleLocal [0, 0, 0];
    _hook enableSimulation false;
    // Another machine's hook shows once its rope is drawn here, joined to it, so it never flies without it.
    if (!_maker) then { _hook hideObject true };
};
private _end = objNull;
private _rope = objNull;
private _drawn = [];
// Who threw or fired it, as every machine reads it from its own copy of the hook: the maker marks the rope's end with
// it, so every other machine finds the end of this hook's rope among the ends it has (agh_fnc_looseFrame).
private _by = (getShotParents _projectile) param [0, objNull];
if (_maker) then {
    private _v = velocity _projectile;
    private _back = if (vectorMagnitude _v > 0.5) then { vectorNormalized (_v vectorMultiply -1) } else { [0, 0, 1] };
    _drawn = _origin vectorAdd (_back vectorMultiply AGH_LOOSE_BACK);
    ([_drawn, _len] call agh_fnc_looseRope) params ["_e", "_r"];
    _end = _e;
    _rope = _r;
    _end setVariable ["agh_loose_by", _by, true];
};

agh_loose_next = agh_loose_next + 1;
private _key = agh_loose_next;
private _l = createHashMapFromArray [
    ["key", _key], ["proj", _projectile], ["holder", objNull], ["hook", _hook], ["end", _end], ["rope", _rope],
    ["seg", objNull], ["drawn", _drawn], ["drawnSeen", false], ["shows", objNull], ["anchor", objNull], ["showAt", -1],
    ["far", objNull], ["farSeen", false], ["by", _by],
    ["len", _len], ["origin", _origin], ["eye", _origin], ["state", "flying"], ["landAt", -1], ["restSince", -1],
    ["moving", true]
];
agh_loose set [_key, _l];
_projectile setVariable ["agh_loose_key", _key];
_projectile setVariable ["agh_looseRope", _rope];
["agh_looseStart", [_projectile, _key]] call CBA_fnc_localEvent;
if (agh_loose_eh < 0) then { agh_loose_eh = addMissionEventHandler ["EachFrame", { [] call agh_fnc_looseFrame }] };
[_l] call agh_fnc_looseFrame;
