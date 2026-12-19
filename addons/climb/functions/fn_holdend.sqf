// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, reason, crouch, feetASL] call agh_fnc_holdEnd, on the climber's machine: ends the hold. "letGo" and "removed" (the
// rope came down) release the unit where it hangs with the swing's velocity, mid-swing included, and the engine's fall takes
// it from there (CLB-02); "ground" leaves it standing; "down" lets go where the unit hangs, a little out from a face
// its feet were on, so the engine takes the body (CLB-05); "over" leaves the unit to the climb over (agh_fnc_climbOverMove). The server is told, except
// when it removed the rope itself or granted the climb over, which freed the rope. "foot" puts the climber on their
// feet on solid ground, crouched with crouch, still holding the rope on foot (CLB-16, agh_fnc_footStart), with their
// feet at feetASL, where the ground was found.
#include "..\script_component.hpp"

params ["_unit", "_reason", ["_crouch", false], ["_feetAt", []]];
if (isNil "agh_climb_hold") exitWith {};
private _m = agh_climb_hold;
agh_climb_hold = nil;
removeMissionEventHandler ["EachFrame", agh_climb_eh];
agh_climb_eh = nil;
// The objects the body passed through on the rope collide with it again (agh_fnc_bodyPass).
{ if (!isNull _x) then { _unit enableCollisionWith _x } } forEach (_m getOrDefault ["passed", []]);
_unit setVariable ["agh_climbState", switch (_reason) do { case "over": { "CLIMBING_OVER" }; case "foot": { "ON_FOOT" }; default { "OFF" } }];
// The next rope state this unit reaches is sent again, whatever it last sent: a hold that ends going down sends
// no leave state, and the server has dropped the one it kept (agh_fnc_animSend, agh_fnc_setHolder).
_unit setVariable ["agh_anim_sent", nil];
// The unit leaves the rope where it hangs (C3), and one who goes onto their feet where the ground was found under the
// feet of the hang: the unit's own position is where the last frame drew it, out from the face by as much as its feet
// needed to rest on the wall, and on the edge of a ledge that is off it (CLB-16).
private _at = [getPosASL _unit, _feetAt] select (_reason isEqualTo "foot" && { _feetAt isNotEqualTo [] });
// On a rope the body hangs round the unit's origin, by the hip, and stays where it is. A unit that goes down is
// never moved toward the face: the unconscious or dead body the engine takes lies around the origin, and an origin
// nearer the face puts that body in the face, which the engine throws it out of (CLB-05, M02-010).
// With the feet on the wall the soles rest on the face, and the body the engine takes for one who goes down starts
// in that pose: soles that touch the face are thrown out of it, and the body with them. The unit is put
// AGH_DOWN_CLEAR further out first, so the body drops at the foot of the face (CLB-05, M02-013).
if (_reason isEqualTo "down" && { _m getOrDefault ["onWall", false] }) then {
    _at = _at vectorAdd ((_m get "out") vectorMultiply AGH_DOWN_CLEAR);
};
_unit setPosASL _at;

switch (_reason) do {
    case "letGo";
    case "removed": {
        [_unit] call agh_fnc_weaponMove;
        _unit setVelocity (_m get "vel");
    };
    case "ground": {
        [_unit] call agh_fnc_weaponMove;
        _unit setVelocity [0, 0, 0];
    };
    case "foot": {
        // On their feet on solid ground, still tied, at the length of rope above the hip, the rope's distance from its
        // top to the hip at least (CLB-16): the server is told (agh_fnc_srvOnFoot) and the hold on foot takes over.
        [_unit, _crouch] call agh_fnc_weaponMove;
        _unit setVelocity [0, 0, 0];
        private _len = (_m get "len") max (((_at vectorAdd [0, 0, AGH_HIP_UP]) distance (_m get "top")) + 0.02);
        [_unit, _len] remoteExecCall ["agh_fnc_srvOnFoot", 2];
        [_unit, _m get "anchor", _len] call agh_fnc_footStart;
    };
};

private _anchor = _m get "anchor";
if (!(_reason in ["removed", "over", "foot"]) && {!isNull _anchor}) then {
    [_unit, _reason] remoteExecCall ["agh_fnc_srvLeave", 2];
};
