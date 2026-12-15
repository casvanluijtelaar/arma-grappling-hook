// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, move] call agh_fnc_animSend, where the unit is local: shows the unit in the move on every other
// machine, and on those that join later, through the server (agh_fnc_srvAnim). The game shows a remote unit
// in a state only where its own moves lead to it, and nothing of the game's leads into a rope state (PLAT-04),
// so the climber's machine sends each rope state it reaches, once, and the state it leaves the rope in.
#include "..\script_component.hpp"

params ["_unit", "_move"];
if (!isMultiplayer || { (_unit getVariable ["agh_anim_sent", ""]) isEqualTo _move }) exitWith {};
_unit setVariable ["agh_anim_sent", _move];
[_unit, _move] remoteExecCall ["agh_fnc_srvAnim", 2];
