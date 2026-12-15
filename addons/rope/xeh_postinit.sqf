// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Post-init: the server starts the rope count, clears the rope a respawned unit comes with and frees the
// rope of a player who leaves; a machine with a player adds the player's actions to each unit it controls,
// and again when a mission has removed them (C6).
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
    // A player who leaves or crashes frees the rope they hold as soon as the server learns of it (MP-02).
    addMissionEventHandler ["HandleDisconnect", {
        params ["_unit"];
        [_unit] call agh_fnc_onDisconnect;
        false
    }];
};

if (hasInterface) then {
    ["unit", {
        params ["_unit"];
        [_unit] call agh_fnc_addActions;
    }, true] call CBA_fnc_addPlayerEventHandler;
    // A mission that removes the player's actions (removeAllActions, removeAction) takes the mod's with them;
    // they are added again within a second (CTL-03, US-052, C6). The game raises no event for it, so the
    // machine looks once a second whether the unit still has each of them.
    [{
        if (!isNull player) then { [player] call agh_fnc_addActions };
    }, 1] call CBA_fnc_addPerFrameHandler;
    // Each rope is drawn with segments as large as its distance from the camera needs to show (ROPE-05).
    [{ call agh_fnc_ropeStride }, 0.25] call CBA_fnc_addPerFrameHandler;
};
