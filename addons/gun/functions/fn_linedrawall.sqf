// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [] call agh_fnc_lineDrawAll, on a machine with a player, each frame while it lists a grapple gun line: draws
// each (agh_fnc_lineDraw) and deletes what it drew of a line that is gone. A line is always ridden or reeling
// in, so it costs what a held rope does (PERF-02), and the handler goes with the last line.
#include "..\script_component.hpp"

agh_line_list = agh_line_list select { !isNull _x && { !(_x getVariable ["agh_rope_removed", false]) } };
agh_line_drawn = agh_line_drawn select {
    _x params ["_line", "_objs"];
    if (_line in agh_line_list) then { true } else {
        { deleteVehicle _x } forEach _objs;
        if (!isNull _line) then { _line setVariable ["agh_ropeDrawn", nil] };
        false
    }
};
{ [_x] call agh_fnc_lineDraw } forEach agh_line_list;
if (agh_line_list isEqualTo [] && { agh_line_drawEh >= 0 }) then {
    removeMissionEventHandler ["EachFrame", agh_line_drawEh];
    agh_line_drawEh = -1;
};
