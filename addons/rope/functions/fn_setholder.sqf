// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor, unit, onFoot] call agh_fnc_setHolder, on the server: writes the holder of a rope (objNull frees it)
// and the unit's agh_onRope, clears the rope state kept for later joiners of a holder who leaves
// (agh_fnc_srvAnim), and raises agh_holderChanged on every machine with a player. With onFoot, a length, the
// holder is on foot, tied at that length (GUN-02, CLB-16, C19): agh_onFoot on the anchor is true and agh_foot_len
// on it, the server's own, that length; otherwise agh_onFoot is false. While the rope is held, the server checks
// the holder twice a second and frees the rope once the holder is gone, dead or down (PR-09 step 4, C7), and a
// holder on foot once they are in a vehicle or their hip is further from the rope's top than the length on foot
// and the range tolerance, 1.5 m (AUTH-06).
#include "..\script_component.hpp"

params ["_anchor", "_unit", ["_onFoot", -1]];

private _old = _anchor getVariable ["agh_holder", objNull];
if (!isNull _old && {(_old getVariable ["agh_onRope", objNull]) isEqualTo _anchor}) then {
    _old setVariable ["agh_onRope", objNull, true];
    // The hold is over, by the leave move or not: the rope state kept for later joiners goes (agh_fnc_srvAnim).
    remoteExecCall ["", netId _old];
};
private _foot = !isNull _unit && { _onFoot >= 0 };
// The length on foot, the server's own: agh_rope_above is the shared length of rope above a hanging climber's hip.
if (_foot) then { _anchor setVariable ["agh_foot_len", _onFoot] };
if ((_anchor getVariable ["agh_onFoot", false]) isNotEqualTo _foot) then { _anchor setVariable ["agh_onFoot", _foot, true] };
_anchor setVariable ["agh_holder", _unit, true];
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
        if (isNull _unit || {!alive _unit} || {!(lifeState _unit in ["HEALTHY", "INJURED"])}) exitWith {
            [_anchor, objNull] call agh_fnc_setHolder;
        };
        if !(_anchor getVariable ["agh_onFoot", false]) exitWith {};
        private _foot = _anchor getVariable ["agh_foot_len", 0];
        private _top = (getPosASL _anchor) vectorAdd ([sin (_anchor getVariable ["agh_facing", 0]), cos (_anchor getVariable ["agh_facing", 0]), 0] vectorMultiply AGH_HANG_OUT);
        if (vehicle _unit isNotEqualTo _unit || { ((getPosASL _unit) vectorAdd [0, 0, AGH_HIP_UP]) distance _top > _foot + 1.5 }) then {
            diag_log text format ["AGH|freed|onFoot|%1", [vehicle _unit isNotEqualTo _unit, ((getPosASL _unit) vectorAdd [0, 0, AGH_HIP_UP]) distance _top, _foot]];
            [_anchor, objNull] call agh_fnc_setHolder;
        };
    }, 0.5, [_anchor, _unit]] call CBA_fnc_addPerFrameHandler;
    _anchor setVariable ["agh_rope_watch", _watch];
};
