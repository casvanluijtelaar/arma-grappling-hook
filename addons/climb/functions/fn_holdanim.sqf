// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, climbState] call agh_fnc_holdAnim, where the unit is local: plays the vanilla placeholder state of
// a climb state until the mod's own states come in M05 (plan/implementation-plan.md, section 5). The state
// shows on every machine (switchMove, run where the unit is local).
#include "..\script_component.hpp"

params ["_unit", "_state"];

private _anim = switch (_state) do {
    case "CLIMBING_UP": { "LadderCivilUpLoop" };
    case "CLIMBING_DOWN": { "LadderCivilDownLoop" };
    default { "LadderCivilStatic" };
};
_unit switchMove [_anim];
