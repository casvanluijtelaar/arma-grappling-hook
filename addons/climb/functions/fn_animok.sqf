// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [move] call agh_fnc_animOk: true when the move is one the mod shows a climber in on other machines: one of
// its own rope states, or a state of the game's own a climber leaves the rope in (agh_fnc_weaponMove).
#include "..\script_component.hpp"

params [["_move", "", [""]]];
private _m = toLowerANSI _move;
isClass (configFile >> "CfgMovesMaleSdr" >> "States" >> _m) && {
    (_m select [0, 9]) isEqualTo "agh_rope_" || { _m in AGH_LEAVE_MOVES }
}
