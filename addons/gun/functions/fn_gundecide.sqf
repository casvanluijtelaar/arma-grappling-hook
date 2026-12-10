// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, decision, originASL, touchedASL, shotPosASL] call agh_fnc_gunDecide, on the server, from
// agh_fnc_landingDecide: acts on the decision for the grapple gun's hook (PR-03 steps 5 to 7). decision is
// [outcome, reason, lip, facing]. A catch whose shooter cannot take the line, being down or dead, on a rope or
// line already (a player holds at most one), or no longer carrying the gun, is a miss with the reason taken
// (GUN-02, GUN-03). A catch makes the line from the lip to where the shooter fired from, with the shooter as its
// holder (agh_fnc_lineCreate), plays agh_snd_catch at the anchor, sets the gun ON_LINE and answers the shooter's
// machine, which puts the shooter on the line. A miss plays agh_snd_miss at the touched point, leaves nothing,
// moves nobody, and reels the hook in over the distance it flew (GUN-04). Raises agh_decided.
#include "..\script_component.hpp"

params ["_unit", "_decision", "_origin", "_touched", "_at"];
_decision params ["_outcome", "_reason", ["_lip", []], ["_facing", 0]];

if (_outcome isEqualTo "catch" && {
    !alive _unit || {!(lifeState _unit in ["HEALTHY", "INJURED"])} || {!isNull (_unit getVariable ["agh_onRope", objNull])}
    || {handgunWeapon _unit isNotEqualTo "agh_gun"}
}) then {
    _outcome = "miss";
    _reason = "taken";
};

if (_outcome isEqualTo "catch") then {
    private _line = [_unit, _lip, _facing, _at] call agh_fnc_lineCreate;
    ["agh_snd_catch", getPosASL _line] call agh_fnc_playSound;
    [_unit, "ON_LINE"] call agh_fnc_gunSetState;
    [_unit, "granted", [_line, false]] call agh_fnc_answer;
} else {
    ["agh_snd_miss", _touched] call agh_fnc_playSound;
    [_unit, _origin distance _touched, objNull] call agh_fnc_gunReel;
};
["agh_decided", [_unit, "agh_gun_hook", _outcome, _reason]] call CBA_fnc_localEvent;
