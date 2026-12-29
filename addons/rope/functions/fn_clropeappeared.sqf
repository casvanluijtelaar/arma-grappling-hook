// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] remoteExecCall ["agh_fnc_clRopeAppeared", 0, anchor], from the server: the rope's one entry on a
// machine with a player, the join-in-progress queue included (C5, PR-12). It lists the rope for the rope
// actions, draws it (C4), and raises agh_ropeUp once the rope's state has arrived. One rope a frame: a player who joins gets
// the entry of every rope in one, and all of them drawn in it would hold it up (PERF-01).
#include "..\script_component.hpp"

if (!hasInterface || {!(call agh_fnc_fromServer)}) exitWith {};
params [["_anchor", objNull, [objNull]]];
if (isNull _anchor) exitWith {};

[
    { isNull (_this select 0) || { agh_rope_upFrame != diag_frameNo && { !isNil { (_this select 0) getVariable "agh_facing" } } } },
    {
        params ["_anchor"];
        if (isNull _anchor) exitWith {};
        agh_rope_upFrame = diag_frameNo;
        agh_rope_list pushBackUnique _anchor;
        call agh_fnc_ropeDrawHeld;
        ["agh_ropeUp", [_anchor]] call CBA_fnc_localEvent;
    },
    [_anchor], 30
] call CBA_fnc_waitUntilAndExecute;
