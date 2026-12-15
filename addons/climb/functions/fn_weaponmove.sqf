// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, crouch] call agh_fnc_weaponMove, where the unit is local, as it leaves the rope: puts it in the
// game's own standing state, or crouching state, of the weapon it has in hand, the one it held last on the
// rope, so it leaves holding it (CLB-08, CLB-09), on every machine (agh_fnc_animSend). Returns the state's name.
#include "..\script_component.hpp"

params ["_unit", ["_crouch", false]];
private _pose = ["AmovPerc", "AmovPknl"] select _crouch;
private _move = _pose + (switch ([_unit] call agh_fnc_weaponKind) do {
    case "rfl": { "MstpSrasWrflDnon" };
    case "pst": { "MstpSrasWpstDnon" };
    case "lnr": { "MstpSrasWlnrDnon" };
    default { "MstpSnonWnonDnon" };
});
_unit switchMove [_move];
[_unit, toLowerANSI _move] call agh_fnc_animSend;
_unit setVariable ["agh_anim_want", nil];
_move
