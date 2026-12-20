// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [holder] call agh_fnc_hookRest, on the server: once a missed hook has come to rest, slower than 0.05 m/s for
// 0.5 s, or after 10 s, lays it flat on the surface it rests on, its shank along the surface and its prongs on it,
// on the geometry box of the model, 0.04 m to its sides, on which it rests as laid; the surface is what the hook
// lies on, never a rope or bare hook a machine with a player draws there, the server's own on a hosted game, so it lies the same way on every
// machine and for a player who joins later (THR-03, the user's decision of 2026-12-18). Its simulation stays on: the
// game's Take finds nothing in a holder whose simulation is off, and the holder is righted when it is turned back on. Marks it agh_hook_laid, public, which the machine that made the hook's loose rope waits
// for before it leaves the rope to the engine (agh_fnc_looseFrame). A twice-a-second check until then; nothing after.
#include "..\script_component.hpp"

params ["_holder"];
[{
    params ["_args", "_pfh"];
    _args params ["_holder", "_since", "_start"];
    if (isNull _holder) exitWith { [_pfh] call CBA_fnc_removePerFrameHandler };
    if (vectorMagnitude velocity _holder > 0.05) exitWith { _args set [1, -1] };
    if (_since < 0) then { _since = time; _args set [1, time] };
    if (time - _since < 0.5 && { time - _start < 10 }) exitWith {};
    [_pfh] call CBA_fnc_removePerFrameHandler;
    private _p = getPosASL _holder;
    private _hit = (lineIntersectsSurfaces [_p vectorAdd [0, 0, 0.3], _p vectorAdd [0, 0, -2], _holder, objNull, true, 4, "GEOM", "VIEW"])
        select {
            private _o = _x select 2;
            isNull _o || { !(_o isKindOf "AllVehicles") && { !(_o isKindOf "agh_hook_holder") }
                && { !(((getModelInfo _o) select 0) in ["rope.p3d", "hook_bare.p3d", "hook_bare_fly.p3d"]) } }
        };
    private _at = [_p vectorAdd [0, 0, -0.06], [0, 0, 1]];
    if (_hit isNotEqualTo []) then { _at = [(_hit select 0) select 0, (_hit select 0) select 1] };
    _at params ["_ground", "_normal"];
    // The shank lies along the surface, the way the hook already points across it.
    private _along = vectorDir _holder;
    _along = _along vectorDiff (_normal vectorMultiply (_along vectorDotProduct _normal));
    if (vectorMagnitude _along < 0.1) then { _along = [1, 0, 0] vectorDiff (_normal vectorMultiply (_normal select 0)) };
    _holder setVectorDirAndUp [_normal, vectorNormalized _along];
    _holder setPosASL (_ground vectorAdd (_normal vectorMultiply 0.045));
    _holder setVariable ["agh_hook_laid", true, true];
}, 0.5, [_holder, -1, time]] call CBA_fnc_addPerFrameHandler;
