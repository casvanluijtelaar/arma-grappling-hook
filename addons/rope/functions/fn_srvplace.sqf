// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, itemClass] remoteExecCall ["agh_fnc_srvPlace", 2]: the server places a grappling hook (PR-05), of 15 m or of
// 30 m, chosen for the throw or not, or a hook of release 0.1.0 to place (07-tech-stack.md, section 6.1). It checks the
// unit carries one, finds the edge in front of the unit's feet (PLC-01), takes the hook from the unit, plays the hook's
// cling at the lip (FB-02) and queues the rope from there (agh_fnc_layFromLip). The server takes the hook itself, and a
// throwable leaves the server's own copy of a remote unit's inventory only some frames later, so until it has the unit
// places no other (AUTH-01): each rope is paid for by one hook. Every item is switched on and there is no rope limit until
// M08. Refusal: noEdge.
#include "..\script_component.hpp"

if (!isServer) exitWith {};
if !(["agh_fnc_srvPlace", _this, [objNull, ""]] call agh_fnc_requestOk) exitWith {};
params ["_unit", "_item"];

if !(_item in ["agh_hook_short", "agh_hook_long", "agh_placed_short", "agh_placed_long"]) exitWith {
    diag_log text format ["AGH|refused|agh_fnc_srvPlace|%1", remoteExecutedOwner];
};
private _have = { _x == _item } count itemsWithMagazines _unit;
if (!alive _unit || {_have == 0} || {!isNull (_unit getVariable ["agh_onRope", objNull])}) exitWith {};
// The mark names the unit, as the engine hands a respawned unit the variables of the one that died.
if ((_unit getVariable ["agh_placing", objNull]) isEqualTo _unit) exitWith {};

([_unit] call agh_fnc_findEdgeTop) params ["_found", "_lip", "_facing"];
if (!_found) exitWith { [_unit, "refused", "noEdge"] call agh_fnc_answer };

_unit setVariable ["agh_placing", _unit];
if (isClass (configFile >> "CfgMagazines" >> _item)) then { _unit removeMagazineGlobal _item } else { _unit removeItem _item };
private _done = { (_this select 0) setVariable ["agh_placing", nil] };
[{
    params ["_unit", "_item", "_have"];
    ({ _x == _item } count itemsWithMagazines _unit) < _have
}, _done, [_unit, _item, _have], AGH_PLACE_WAIT, _done] call CBA_fnc_waitUntilAndExecute;

([_item] call agh_fnc_hookItem) params ["_gives", "_length"];
["agh_snd_cling", _lip] call agh_fnc_playSound;
[_unit, _gives, _lip, _facing, _length, "placed"] call agh_fnc_layFromLip;
