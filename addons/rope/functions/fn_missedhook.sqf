// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [itemClass, touchedASL, surfaceNormal] call agh_fnc_missedHook, on the server: a missed hook (PR-04 step 4,
// THR-03, C10), or the hook of a broken rope (ROPE-07). Makes an agh_hook_holder with the item 0.15 m out
// from the touched surface, which falls under the engine's physics and lies where it comes to rest, the same
// on every machine and for a player who joins later, flat on what it rests on (agh_fnc_hookRest). Where a missed hook lies below within 1.5 m across the
// ground, the new one is laid on the ground instead, 1.5 m to either side along the surface or 1.2 m further
// out from it, the first of those 1.5 m clear of every missed hook there. Raises agh_rope_missed on every machine,
// which hides it while the hook that touched is still drawn flying in (ROPE-11). Returns the holder.
#include "..\script_component.hpp"

params ["_item", "_pos", "_normal"];
private _n = if (vectorMagnitude _normal > 0.5) then { vectorNormalized _normal } else { [0, 0, 1] };
private _p = _pos vectorAdd (_n vectorMultiply 0.15);
// A simulated holder that lands or is laid within about 1.5 m of another is thrown off it by the engine's
// physics, as far as into the face it lies at (M03-001), so a hook is not dropped onto one lying below it.
private _below = (allMissionObjects "agh_hook_holder") select { ((getPosASL _x) select 2) < (_p select 2) };
if (_below findIf { (_p distance2D (getPosASL _x)) < 1.5 } >= 0) then {
    private _flat = [_n select 0, _n select 1, 0];
    private _out = if (vectorMagnitude _flat > 0.1) then { vectorNormalized _flat } else { [0, 1, 0] };
    private _along = [_out select 1, -(_out select 0), 0];
    {
        private _q = (_p vectorAdd (_along vectorMultiply (_x select 0))) vectorAdd (_out vectorMultiply (_x select 1));
        if (_below findIf { (_q distance2D (getPosASL _x)) < 1.5 } < 0) exitWith {
            private _g = (lineIntersectsSurfaces [_q, _q vectorAdd [0, 0, -1000], objNull, objNull, true, 8, "GEOM", "VIEW"])
                select { isNull (_x select 2) || { !((_x select 2) isKindOf "agh_hook_holder") && { ((getModelInfo (_x select 2)) select 0) isNotEqualTo "rope.p3d" } } };
            if (_g isNotEqualTo []) then { _p = ((_g select 0) select 0) vectorAdd [0, 0, 0.05] };
        };
    } forEach [[1.5, 0], [-1.5, 0], [0, 1.2]];
};
private _holder = createVehicle ["agh_hook_holder", ASLToATL _p, [], 0, "CAN_COLLIDE"];
_holder setPosASL _p;
// A thrown hook or a round is a magazine; a placed hook, which a broken rope can leave (ROPE-07), an item.
if (isClass (configFile >> "CfgMagazines" >> _item)) then {
    _holder addMagazineCargoGlobal [_item, 1];
} else {
    _holder addItemCargoGlobal [_item, 1];
};
// The end of the loose rope tied to it (ROPE-11, agh_fnc_looseTie) goes with it, and the rope with its end, whoever
// made it and whether or not they are still in the game.
_holder addEventHandler ["Deleted", {
    private _end = (_this select 0) getVariable ["agh_loose_end", objNull];
    if (!isNull _end) then { deleteVehicle _end };
}];
// A still simulated holder can stay asleep in the air; a small push starts its fall.
_holder setVelocity [0, 0, -0.1];
[_holder] call agh_fnc_hookRest;
["agh_rope_missed", [_holder]] call CBA_fnc_globalEvent;
_holder
