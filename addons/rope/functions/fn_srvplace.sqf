// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, itemClass] remoteExecCall ["agh_fnc_srvPlace", 2]: the server places a hook (PR-05). It checks the
// item is a placed hook the unit carries, and finds the edge in front of the unit's feet (PLC-01), puts the rope
// up and plays the catch sound at the anchor (PR-05 step 4, FB-02), or, with agh_lay_live on, plays the hook's cling at
// the lip and queues its laid rope (agh_fnc_layFromLip). Every item
// is switched on and there is no rope limit until M08. Refusal: noEdge.
#include "..\script_component.hpp"

if (!isServer) exitWith {};
if !(["agh_fnc_srvPlace", _this, [objNull, ""]] call agh_fnc_requestOk) exitWith {};
params ["_unit", "_item"];

if !(_item in ["agh_placed_short", "agh_placed_long"]) exitWith {
    diag_log text format ["AGH|refused|agh_fnc_srvPlace|%1", remoteExecutedOwner];
};
if (!alive _unit || {!(_item in items _unit)} || {!isNull (_unit getVariable ["agh_onRope", objNull])}) exitWith {};

([_unit] call agh_fnc_findEdgeTop) params ["_found", "_lip", "_facing"];
if (!_found) exitWith { [_unit, "refused", "noEdge"] call agh_fnc_answer };

private _version = getText (configFile >> "CfgWeapons" >> _item >> "agh_version");
private _length = [agh_ropeLengthShort, agh_ropeLengthLong] select (_version == "long");
[_unit, "placed", _item] call agh_fnc_answer;
if (agh_lay_live) exitWith {
    ["agh_snd_cling", _lip] call agh_fnc_playSound;
    [_unit, _item, _lip, _facing, _length, "placed"] call agh_fnc_layFromLip;
};
private _anchor = [_lip, _facing, _length, _item, "placed"] call agh_fnc_ropeCreate;
["agh_snd_catch", getPosASL _anchor] call agh_fnc_playSound;
