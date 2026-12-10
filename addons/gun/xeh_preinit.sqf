// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Pre-init on every machine: the server's reels and the units it has seen carry a grapple gun; the grapple gun
// lines a machine with a player draws, and what it drew of each; and the relay that stops it drawing a line
// that went (agh_fnc_lineRemove).
#include "script_component.hpp"

agh_gun_reels = [];
agh_gun_carrying = [];
agh_line_list = [];
// [line, objects, hands drawn to, when drawn] for each line this machine draws; the EachFrame handler, or -1.
agh_line_drawn = [];
agh_line_drawEh = -1;

["agh_line_down", {
    params ["_line"];
    if (!hasInterface) exitWith {};
    agh_line_list = agh_line_list - [_line, objNull];
    if (agh_line_drawEh >= 0) then { call agh_fnc_lineDrawAll };
}] call CBA_fnc_addEventHandler;
