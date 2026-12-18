// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, reason] call agh_fnc_holdEnd, on the climber's machine: ends the hold. "letGo" and "removed" (the
// rope came down) release the unit where it hangs with the swing's velocity, mid-swing included, and the engine's fall takes
// it from there (CLB-02); "ground" leaves it standing; "down" lets go where the unit hangs, a little out from a face
// its feet were on, so the engine takes the body (CLB-05); "over" leaves the unit to the climb over (agh_fnc_climbOverMove). The server is told, except
// when it removed the rope itself or granted the climb over, which freed the rope.
#include "..\script_component.hpp"

params ["_unit", "_reason"];
if (isNil "agh_climb_hold") exitWith {};
private _m = agh_climb_hold;
agh_climb_hold = nil;
removeMissionEventHandler ["EachFrame", agh_climb_eh];
agh_climb_eh = nil;
_unit setVariable ["agh_climbState", ["OFF", "CLIMBING_OVER"] select (_reason isEqualTo "over")];
// The next rope state this unit reaches is sent again, whatever it last sent: a hold that ends going down sends
// no leave state, and the server has dropped the one it kept (agh_fnc_animSend, agh_fnc_setHolder).
_unit setVariable ["agh_anim_sent", nil];
// The unit leaves the rope where it hangs (C3).
private _at = getPosASL _unit;
// On the grapple gun's line the pose draws the body AGH_LINE_HANDS_OUT in front of the unit's origin, the way the
// rider faces, at the hands' line. A rider who lets go, or whose line comes down, is put where the body was drawn,
// as far toward the hands' line as leaves its origin AGH_LEAVE_ROOM off anything in the way but the line, so the
// body does not jump back as the ride ends (GUN-02). On a rope the body hangs round the unit's origin, by the hip,
// and stays where it is. A unit that goes down is never moved toward the face: the unconscious or dead body the
// engine takes lies around the origin, and an origin nearer the face puts that body in the face, which the engine
// throws it out of (CLB-05, M02-010).
if (_reason in ["letGo", "removed"] && { _m getOrDefault ["line", false] }) then {
    private _in = [_m] call agh_fnc_ropeFace;
    private _shift = AGH_LINE_HANDS_OUT;
    {
        private _p = _at vectorAdd [0, 0, _x];
        // The line runs through the hands, in the way: it is skipped.
        {
            _x params ["_pos", "", "_obj"];
            if (isNull _obj || { ((getModelInfo _obj) select 0) isNotEqualTo "rope.p3d" }) exitWith {
                _shift = _shift min ((_pos distance _p) - AGH_LEAVE_ROOM);
            };
        } forEach (lineIntersectsSurfaces [_p, _p vectorAdd (_in vectorMultiply (AGH_LINE_HANDS_OUT + AGH_LEAVE_ROOM)), _unit, objNull, true, 4, "GEOM", "VIEW"]);
    } forEach AGH_BODY_HEIGHTS;
    if (_shift > 0) then { _at = _at vectorAdd (_in vectorMultiply _shift) };
};
// With the feet on the wall the soles rest on the face, and the body the engine takes for one who goes down starts
// in that pose: soles that touch the face are thrown out of it, and the body with them. The unit is put
// AGH_DOWN_CLEAR further out first, so the body drops at the foot of the face (CLB-05, M02-013).
if (_reason isEqualTo "down" && { _m getOrDefault ["onWall", false] } && { !(_m getOrDefault ["line", false]) }) then {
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
};

private _anchor = _m get "anchor";
if (!(_reason in ["removed", "over"]) && {!isNull _anchor}) then {
    [_unit, _reason] remoteExecCall ["agh_fnc_srvLeave", 2];
};
