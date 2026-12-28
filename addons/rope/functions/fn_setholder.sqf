// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor, unit, part] call agh_fnc_setHolder, on the server: writes the holder of a rope (objNull frees it), the part of
// it they are on (agh_holderPart, -1 with nobody on it)
// and the unit's agh_onRope, clears the rope state kept for later joiners of a holder who leaves
// (agh_fnc_srvAnim), and raises agh_holderChanged on every machine with a player. While the rope is held, the server
// checks the holder twice a second and frees the rope once the holder is gone, dead, down or in a vehicle (PR-09 step 4,
// C7, MP-02). It never looks at where the holder is, which lag makes late (CLB-10).
#include "..\script_component.hpp"

params ["_anchor", "_unit", ["_part", -1]];

private _old = _anchor getVariable ["agh_holder", objNull];
if (!isNull _old && {(_old getVariable ["agh_onRope", objNull]) isEqualTo _anchor}) then {
    _old setVariable ["agh_onRope", objNull, true];
    // The hold is over, by the leave move or not: the rope state kept for later joiners goes (agh_fnc_srvAnim).
    remoteExecCall ["", netId _old];
};
_anchor setVariable ["agh_holderPart", _part, true];
_anchor setVariable ["agh_holder", _unit, true];
// When the hold began and whether its holder's machine has been heard from since (agh_fnc_srvGetOn, agh_fnc_srvHeight).
_anchor setVariable ["agh_rope_heldAt", time];
_anchor setVariable ["agh_rope_heard", false];
if (!isNull _unit) then { _unit setVariable ["agh_onRope", _anchor, true] };
["agh_rope_holder", [_anchor, _unit]] call CBA_fnc_globalEvent;

private _watch = _anchor getVariable ["agh_rope_watch", -1];
if (_watch >= 0) then {
    [_watch] call CBA_fnc_removePerFrameHandler;
    _anchor setVariable ["agh_rope_watch", -1];
};
if (!isNull _unit) then {
    _watch = [{
        (_this select 0) params ["_anchor", "_unit"];
        if (isNull _anchor || {(_anchor getVariable ["agh_holder", objNull]) isNotEqualTo _unit}) exitWith {
            [_this select 1] call CBA_fnc_removePerFrameHandler;
        };
        if (isNull _unit || {!alive _unit} || {!(lifeState _unit in ["HEALTHY", "INJURED"])} || {!isNull objectParent _unit}) exitWith {
            [_anchor, objNull] call agh_fnc_setHolder;
        };
    }, 0.5, [_anchor, _unit]] call CBA_fnc_addPerFrameHandler;
    _anchor setVariable ["agh_rope_watch", _watch];
};
