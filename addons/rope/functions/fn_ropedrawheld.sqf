// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [] call agh_fnc_ropeDrawHeld, on a machine with a player: keeps every held rope this machine lists drawn
// through its holder's hip, with one EachFrame handler that runs only while some listed rope is held
// (PERF-01, PERF-02). Called whenever a rope's holder changes or a rope is listed.
#include "..\script_component.hpp"

if (!hasInterface) exitWith {};
private _held = agh_rope_list select { !isNull _x && {!isNull (_x getVariable ["agh_holder", objNull])} };
{ [_x] call agh_fnc_ropeDraw } forEach (agh_rope_list select { !isNull _x });
if (_held isEqualTo []) exitWith {
    if (agh_rope_drawEh >= 0) then { removeMissionEventHandler ["EachFrame", agh_rope_drawEh]; agh_rope_drawEh = -1 };
};
if (agh_rope_drawEh < 0) then {
    agh_rope_drawEh = addMissionEventHandler ["EachFrame", {
        private _held = agh_rope_list select { !isNull _x && {!isNull (_x getVariable ["agh_holder", objNull])} };
        // The rope this machine's own climber is on is drawn by their hold, once it has put them where they hang.
        private _own = (missionNamespace getVariable ["agh_climb_hold", createHashMap]) getOrDefault ["anchor", objNull];
        {
            if (_x isNotEqualTo _own) then {
                // With the physics live the rope steps itself (agh_fnc_simTick).
                if (!agh_physLive) then { [_x] call agh_fnc_ropeDraw };
                // The climber's feet stay on the wall as this machine sees them turn (CLB-03, agh_fnc_turnPose).
                private _u = _x getVariable "agh_holder";
                private _d = vectorDirVisual _u;
                private _turn = (((_d select 0) atan2 (_d select 1)) - (_x getVariable ["agh_facing", getDir _x]) + 720) mod 360 - 180;
                [_u, _turn] call agh_fnc_turnPose;
            };
        } forEach _held;
        if (_held isEqualTo []) then { call agh_fnc_ropeDrawHeld };
    }];
};
