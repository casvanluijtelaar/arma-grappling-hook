// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, reason] call agh_fnc_holdEnd, on the climber's machine: ends the hold. "letGo" and "removed" (the
// rope came down) release the unit where its body was drawn with the swing's velocity, mid-swing included, and the engine's fall takes
// it from there (CLB-02); "ground" leaves it standing; "down" only lets go where the unit hangs, so the engine
// takes the body (CLB-05); "over" leaves the unit to the climb over (agh_fnc_climbOverMove). The server is told, except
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
// The unit leaves the helper where it hangs, its feet on the helper's origin, and the helper goes (C3).
private _helper = _m getOrDefault ["helper", objNull];
private _at = [getPosASL _unit, getPosASL _helper] select (!isNull _helper);
// The climbing pose draws the body AGH_ROPE_HANDS_OUT in front of the unit's origin, the way the climber
// faces, at the hands' line. A unit that leaves the rope by letting go or by the rope coming down is put where
// its body was drawn, as far toward the hands' line as leaves its origin AGH_LEAVE_ROOM off anything in the
// way but the held rope: one who lets go with their body in an opening lands in it, and the body does not
// jump back off the face as the hold ends (CLB-02, US-070, M02-006). A unit that goes down stays where it
// hangs: the unconscious or dead body the engine takes lies around the origin, and an origin AGH_LEAVE_ROOM
// off the face puts that body in the face, which the engine throws it out of (CLB-05, M02-010).
if (_reason in ["letGo", "removed"]) then {
    private _in = [_m] call agh_fnc_ropeFace;
    private _shift = AGH_ROPE_HANDS_OUT;
    {
        private _p = _at vectorAdd [0, 0, _x];
        // The held rope hangs through the hands' line, in the way: it is skipped.
        {
            _x params ["_pos", "", "_obj"];
            if (isNull _obj || { ((getModelInfo _obj) select 0) isNotEqualTo "rope.p3d" }) exitWith {
                _shift = _shift min ((_pos distance _p) - AGH_LEAVE_ROOM);
            };
        } forEach (lineIntersectsSurfaces [_p, _p vectorAdd (_in vectorMultiply (AGH_ROPE_HANDS_OUT + AGH_LEAVE_ROOM)), _unit, _helper, true, 4, "GEOM", "VIEW"]);
    } forEach AGH_BODY_HEIGHTS;
    if (_shift > 0) then { _at = _at vectorAdd (_in vectorMultiply _shift) };
};
detach _unit;
deleteVehicle _helper;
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
