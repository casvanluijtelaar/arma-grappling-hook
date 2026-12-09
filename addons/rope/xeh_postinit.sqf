// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Post-init: the server starts the rope count and clears the rope a respawned unit comes with; a machine
// with a player adds the player's actions to each unit it controls (C6).
#include "script_component.hpp"

if (isServer) then {
    agh_ropeCount = 0;
    publicVariable "agh_ropeCount";
    // The engine hands a respawned unit the variables of the unit that died, agh_onRope among them. The
    // new unit holds no rope (US-053), and the server alone writes agh_onRope (P1).
    addMissionEventHandler ["EntityRespawned", {
        params ["_new"];
        if (!isNull (_new getVariable ["agh_onRope", objNull])) then { _new setVariable ["agh_onRope", objNull, true] };
    }];
};

if (hasInterface) then {
    ["unit", {
        params ["_unit"];
        [_unit] call agh_fnc_addActions;
    }, true] call CBA_fnc_addPlayerEventHandler;
};
