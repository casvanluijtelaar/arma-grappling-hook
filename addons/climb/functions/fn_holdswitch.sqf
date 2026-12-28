// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, [move, place, blend, restart]] call agh_fnc_holdSwitch, on the machine that draws the unit: puts the unit in the
// move at once, at place in its animation (switchMove). Where the unit is this machine's climber, it marks the frames,
// this one and AGH_NET_KICK_FRAMES more, in which the hold gives the unit the kick that brings every other machine the next update at once (agh_fnc_holdMove,
// AGH_NET_KICK, MP-06): the game sends a switch on the unit's own machine with its next update, and every other
// machine draws the unit falling from that update until the one after it. A switch on a machine that draws another
// player's unit stays on that machine and moves nothing.
#include "..\script_component.hpp"

params ["_unit", "_move"];
private _into = (animationState _unit) isNotEqualTo (_move select 0);
_unit switchMove _move;
private _m = missionNamespace getVariable ["agh_climb_hold", createHashMap];
if (local _unit && { (_m getOrDefault ["unit", objNull]) isEqualTo _unit }) then {
    // With no other machine there is nothing to send for, and no switch for the next one to wait for: the turn's pose
    // waits only for a state the game blends into, which a state the unit is put in is not (agh_fnc_turnPose).
    if (isMultiplayer) then {
        _m set ["kickUntil", diag_frameNo + AGH_NET_KICK_FRAMES];
        _m set ["switchAt", diag_tickTime];
    } else {
        if (_into) then { _m set ["putIn", _move select 0] };
    };
};
