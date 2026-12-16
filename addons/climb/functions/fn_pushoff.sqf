// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] call agh_fnc_pushOff: pushes off the face (PR-07, CLB-12). With a face within the wall reach, not
// moving away from it, and in any state but AT_TOP and CLIMBING_OVER, it adds AGH_PUSH_OFF to the swing's
// velocity, straight out from the face, or at 45 degrees toward the side whose key is held, and drains a
// second of climbing up's stamina. Out of stamina it is refused with the "out of stamina" hint. Otherwise
// it does nothing. Called where the unit is local, while it is on a rope.
#include "..\script_component.hpp"

params [["_unit", objNull, [objNull]]];
if (isNil "agh_climb_hold" || {(agh_climb_hold get "unit") isNotEqualTo _unit}) exitWith {};
private _m = agh_climb_hold;
// On the grapple gun's line push off does nothing (CLB-12).
if ((_m get "state") isEqualTo "AT_TOP" || { _m getOrDefault ["line", false] }) exitWith {};
private _out = _m get "out";
if (((_m get "vel") vectorDotProduct _out) > 0.1) exitWith {};
private _wall = [_m] call agh_fnc_wallDist;
_m set ["wall", _wall];
if (_wall < 0) exitWith {};
if (_m get "tired") exitWith {
    ["agh_refused", [_unit, "noStamina"]] call CBA_fnc_localEvent;
    if (_unit isEqualTo player) then { ["noStamina"] call agh_fnc_hint };
};

private _side = _m get "side";
private _push = _out;
if (_side isNotEqualTo "none") then {
    private _right = [-(_out select 1), _out select 0, 0];
    _push = vectorNormalized (_out vectorAdd (_right vectorMultiply ([-1, 1] select (_side isEqualTo "right"))));
};
_m set ["vel", (_m get "vel") vectorAdd (_push vectorMultiply AGH_PUSH_OFF)];
_m set ["pushing", true];
_m set ["pushAt", time];
_m set ["menuSide", []];
if !(missionNamespace getVariable ["ace_advanced_fatigue_enabled", false]) then {
    _m set ["stamina", ((_m get "stamina") - (agh_staminaDrain max 0)) max 0];
};
