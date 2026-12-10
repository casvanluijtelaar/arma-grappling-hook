// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [itemClass, touchedASL, surfaceNormal] call agh_fnc_missedHook, on the server: a missed hook (PR-04 step 4,
// THR-03, C10), or the hook of a broken rope (ROPE-07). Makes an agh_hook_holder with the item 0.15 m out from the touched surface; it falls under the
// engine's physics and lies where it comes to rest, the same on every machine and for a player who joins
// later. Returns the holder.
#include "..\script_component.hpp"

params ["_item", "_pos", "_normal"];
private _n = if (vectorMagnitude _normal > 0.5) then { vectorNormalized _normal } else { [0, 0, 1] };
private _p = _pos vectorAdd (_n vectorMultiply 0.15);
private _holder = createVehicle ["agh_hook_holder", ASLToATL _p, [], 0, "CAN_COLLIDE"];
_holder setPosASL _p;
// A thrown hook or a round is a magazine; a placed hook, which a broken rope can leave (ROPE-07), an item.
if (isClass (configFile >> "CfgMagazines" >> _item)) then {
    _holder addMagazineCargoGlobal [_item, 1];
} else {
    _holder addItemCargoGlobal [_item, 1];
};
// A still simulated holder can stay asleep in the air; a small push starts its fall.
_holder setVelocity [0, 0, -0.1];
_holder
