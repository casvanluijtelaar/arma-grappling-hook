// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, itemClass, originASL, touchedASL, surfaceNormal, arrival, throwPosASL, touchedObject, sender, source] call
// agh_fnc_landingDecide, on the server: decides catch or miss for a landing report agh_fnc_srvLanding has tied
// to a throw or shot (PR-04). throwPosASL is where the server had the thrower at that throw; touchedObject is
// the object the report names, objNull for terrain; source is "thrown" or "gun", as the server saw the hook leave
// (agh_fnc_thrown). In PR-04's order:
//   1. The item is switched on. Every item is on until M08 (plan/implementation-plan.md, section 5).
//   2. The origin is within the report tolerance, 5 m, of where the server has the unit now or had it at the
//      throw; the touched point is within the rope's length of the origin, for the grapple gun as for a throw
//      (GUN-06). Reason: outOfReach.
//   3. The server's own edge check at the touched point finds an edge (agh_fnc_findEdge), finding the surface
//      again along the arrival, else into the normal, and its lip is within the rope's length of the origin
//      (ROPE-03, part 4). Reasons: noEdge; outOfReach for a lip beyond reach.
//   4. The rope count is below the limit. There is no limit until M08.
// A catch puts the rope up from the lip with the source (agh_fnc_ropeCreate) and plays agh_snd_catch at the anchor.
// A hook the grapple gun fired makes its shooter the rope's holder on foot in the same step, tied at the rope's
// whole length less AGH_HIP_UP, the length a hold has at the rope's end, when they are alive, awake, on foot and on no other rope; otherwise the rope goes up free (GUN-02).
// A miss plays agh_snd_miss at the touched point and leaves the hook there in a holder that falls, with the origin
// for the loose rope a joining player lays (agh_fnc_missedHook, GUN-04). Raises agh_decided on the server: [unit,
// itemClass, "catch" | "miss", reason], reason "" on a catch.
#include "..\script_component.hpp"

params ["_unit", "_item", "_origin", "_touched", "_normal", "_arrival", "_at", ["_object", objNull], ["_sender", "local"], ["_source", "thrown"]];
private _length = [agh_ropeLengthShort, agh_ropeLengthLong] select (getText (configFile >> "CfgMagazines" >> _item >> "agh_version") == "long");

private _decision = call {
    if (((_at distance _origin) > 5) && { ((getPosASL _unit) distance _origin) > 5 }) exitWith { ["miss", "outOfReach"] };
    if ((_touched distance _origin) > _length) exitWith { ["miss", "outOfReach"] };
    if (_arrival isEqualTo []) then {
        _arrival = if (vectorMagnitude _normal > 0.5) then { _normal vectorMultiply -1 } else { _touched vectorDiff _origin };
    };
    ([_touched, _arrival, _origin, _unit, _object] call agh_fnc_findEdge) params ["_found", "", "_lip", "_facing"];
    if (!_found) exitWith { ["miss", "noEdge"] };
    if ((_lip distance _origin) > _length) exitWith { ["miss", "outOfReach"] };
    ["catch", "", _lip, _facing]
};

_decision params ["_outcome", "_reason", "_lip", "_facing"];
if (_outcome == "catch") then {
    private _anchor = [_lip, _facing, _length, _item, _source] call agh_fnc_ropeCreate;
    ["agh_snd_catch", getPosASL _anchor] call agh_fnc_playSound;
    if (_source isEqualTo "gun" && { alive _unit } && { lifeState _unit in ["HEALTHY", "INJURED"] } && { vehicle _unit isEqualTo _unit }
        && { isNull (_unit getVariable ["agh_onRope", objNull]) }) then {
        // Tied at the whole rope, measured as a hold measures a rope's end, at the feet (section 1 of 04).
        [_anchor, _unit, _length - AGH_HIP_UP] call agh_fnc_setHolder;
        [_unit, "onFoot", [_anchor, _length - AGH_HIP_UP]] call agh_fnc_answer;
    };
} else {
    private _holder = [_item, _touched, _normal] call agh_fnc_missedHook;
    _holder setVariable ["agh_origin", _origin, true];
    ["agh_snd_miss", _touched] call agh_fnc_playSound;
};
["agh_decided", [_unit, _item, _outcome, _reason]] call CBA_fnc_localEvent;
