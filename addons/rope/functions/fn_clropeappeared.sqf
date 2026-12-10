// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] remoteExecCall ["agh_fnc_clRopeAppeared", 0, anchor], from the server: the rope's one entry on a
// machine with a player, the join-in-progress queue included (C5, PR-12). It lists the rope for the rope
// actions, draws it (C4), and raises agh_ropeUp once the rope's state has arrived.
#include "..\script_component.hpp"

if (!hasInterface || {!(call agh_fnc_fromServer)}) exitWith {};
params [["_anchor", objNull, [objNull]]];
if (isNull _anchor) exitWith {};
// A grapple gun's line is drawn with its rider and never listed for the rope actions (GUN-05, PLAT-08).
if (_anchor isKindOf "agh_line_anchor") exitWith { [_anchor] call agh_fnc_lineAppeared };

[
    { !isNil { (_this select 0) getVariable "agh_facing" } || { isNull (_this select 0) } },
    {
        params ["_anchor"];
        if (isNull _anchor) exitWith {};
        agh_rope_list pushBackUnique _anchor;
        call agh_fnc_ropeDrawHeld;
        ["agh_ropeUp", [_anchor]] call CBA_fnc_localEvent;
    },
    [_anchor], 30
] call CBA_fnc_waitUntilAndExecute;
