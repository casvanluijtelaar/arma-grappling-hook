// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [line] call agh_fnc_lineAppeared, on a machine with a player, from the line's one join-in-progress entry
// (agh_fnc_clRopeAppeared): once the line's state has arrived, this machine draws the line with its rider, a
// player who joins in progress included (PLAT-08). A line is never listed for the rope actions (GUN-05).
#include "..\script_component.hpp"

params ["_line"];
[
    { !isNil { (_this select 0) getVariable "agh_bottomASL" } || { isNull (_this select 0) } },
    {
        params ["_line"];
        if (isNull _line || {_line getVariable ["agh_rope_removed", false]}) exitWith {};
        agh_line_list pushBackUnique _line;
        if (agh_line_drawEh < 0) then {
            agh_line_drawEh = addMissionEventHandler ["EachFrame", { call agh_fnc_lineDrawAll }];
        };
        call agh_fnc_lineDrawAll;
    },
    [_line], 30
] call CBA_fnc_waitUntilAndExecute;
