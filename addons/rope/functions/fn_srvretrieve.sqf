// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, anchor] remoteExecCall ["agh_fnc_srvRetrieve", 2]: the server takes a free rope down and gives the
// unit the item it came from (PR-10, RET-01): a placed hook, or the thrown hook a throw or the grapple gun put up,
// which is a magazine (US-078). Refusals: outOfReach, taken (RET-02). An item that does not fit lies at the unit's
// feet.
#include "..\script_component.hpp"

if (!isServer) exitWith {};
if !(["agh_fnc_srvRetrieve", _this, [objNull, objNull]] call agh_fnc_requestOk) exitWith {};
params ["_unit", "_anchor"];

if (isNull _anchor || {!(_anchor isKindOf "agh_anchor")} || {_anchor getVariable ["agh_rope_removed", false]}) exitWith {
    diag_log text format ["AGH|refused|agh_fnc_srvRetrieve|%1", remoteExecutedOwner];
};
if (!alive _unit) exitWith {};
if (([_unit, _anchor, true] call agh_fnc_ropeReach) isEqualTo "") exitWith { [_unit, "refused", "outOfReach"] call agh_fnc_answer };
if !([_anchor] call agh_fnc_ropeIsFree) exitWith { [_unit, "refused", "taken"] call agh_fnc_answer };

private _item = _anchor getVariable ["agh_item", ""];
[_anchor, "retrieved"] call agh_fnc_ropeRemove;
if (_item isEqualTo "") exitWith {};
if (_unit canAdd _item) then {
    [_unit, "retrieved", _item] call agh_fnc_answer;
} else {
    // A laid rope's hook lies as a missed hook does.
    if (!isNil { _anchor getVariable "agh_corners" }) exitWith { [_item, getPosASL _unit, [0, 0, 1]] call agh_fnc_missedHook };
    private _holder = createVehicle ["GroundWeaponHolder", [0, 0, 0], [], 0, "CAN_COLLIDE"];
    _holder setPosASL getPosASL _unit;
    if (isClass (configFile >> "CfgMagazines" >> _item)) then { _holder addMagazineCargoGlobal [_item, 1] } else { _holder addItemCargoGlobal [_item, 1] };
};
