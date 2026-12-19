// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] call agh_fnc_addActions, on a machine with a player: adds the interaction-menu actions to the
// player's unit (CTL-02): "Place hook" while the unit carries a placed hook, and "Get on rope" and
// "Retrieve rope" while a rope is in reach, free or held: the server refuses a held one with taken, so the
// player sees "Someone is on this rope." (US-019, US-026), and a free one in reach is chosen first. Run for each new player unit and once a second (C6). The
// mark on the unit, agh_rope_actions, is [unit, action ids]: it names the unit itself, because the engine
// hands a respawned unit the variables of the unit that died, and the new unit has none of its actions;
// and it lists the ids, so actions a mission removed (CTL-03, US-052) are found missing and added again,
// the ones left removed first so none shows twice.
#include "..\script_component.hpp"

params ["_unit"];
(_unit getVariable ["agh_rope_actions", []]) params [["_owner", objNull], ["_ids", []]];
if (_owner isEqualTo _unit && {_ids isNotEqualTo []} && {private _have = actionIDs _unit; (_ids findIf { !(_x in _have) }) < 0}) exitWith {};
if (_owner isEqualTo _unit) then { { _unit removeAction _x } forEach _ids };

private _off = "_this isEqualTo _target && {(_target getVariable ['agh_climbState', 'OFF']) isEqualTo 'OFF'}";
_ids = [];
{
    _x params ["_item", "_title"];
    _ids pushBack (_unit addAction [localize _title, {
        params ["_target", "", "", "_item"];
        [_target, _item] call agh_fnc_placeHook;
    }, _item, 1.4, false, true, "", format ["%1 && {'%2' in items _target}", _off, _item]]);
} forEach [["agh_placed_short", "STR_agh_rope_actionPlaceShort"], ["agh_placed_long", "STR_agh_rope_actionPlaceLong"]];

// A holder on foot gets on the rope they hold, wherever PR-06 allows it (GUN-02, CLB-16).
_ids pushBack (_unit addAction [localize "STR_agh_rope_actionGetOn", {
    params ["_target"];
    if (!isNil "agh_foot_hold" && { (agh_foot_hold get "unit") isEqualTo _target }) exitWith { [_target, agh_foot_hold get "anchor"] call agh_fnc_getOn };
    private _anchor = [_target, true] call agh_fnc_ropeInReach;
    if (isNull _anchor) then { _anchor = [_target, false] call agh_fnc_ropeInReach };
    if (!isNull _anchor) then { [_target, _anchor] call agh_fnc_getOn };
}, nil, 1.5, true, true, "", format ["(%1 && {!isNull ([_target, false] call agh_fnc_ropeInReach)}) || {%2 && {([_target, agh_foot_hold get 'anchor'] call agh_fnc_ropeReach) isNotEqualTo ''}}", _off, AGH_FOOT_COND]]);

_ids pushBack (_unit addAction [localize "STR_agh_rope_actionRetrieve", {
    params ["_target"];
    private _anchor = [_target, true] call agh_fnc_ropeInReach;
    if (isNull _anchor) then { _anchor = [_target, false] call agh_fnc_ropeInReach };
    if (!isNull _anchor) then { [_target, _anchor] call agh_fnc_retrieve };
}, nil, 1.3, false, true, "", _off + " && {!isNull ([_target, false] call agh_fnc_ropeInReach)}"]);

_unit setVariable ["agh_rope_actions", [_unit, _ids]];
