// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [looseRope, holder] call agh_fnc_looseTie, on the machine that made a loose rope: ties it to a missed hook's ground
// holder (ROPE-11, THR-03): its end is attached to the hook's eye, so the rope falls, rolls and lies with the hook by
// the engine's own movement of both on every machine, at no per-frame script. The holder carries the rope and its end
// for every machine and for a player who joins later (agh_looseRope, agh_loose_end); the server deletes the end with
// the holder (agh_fnc_missedHook), and this machine takes the rope down when the holder goes.
#include "..\script_component.hpp"

params ["_l", "_holder"];
private _end = _l get "end";
_end attachTo [_holder, [0, 0, AGH_HOOK_EYE]];
_l set ["holder", _holder];
_l set ["eye", getPosASL _end];
_holder setVariable ["agh_loose_key", _l get "key"];
_holder setVariable ["agh_looseRope", _l get "rope", true];
_holder setVariable ["agh_loose_end", _end, true];
_holder addEventHandler ["Deleted", { [(_this select 0) getVariable ["agh_loose_key", -1]] call agh_fnc_looseRemove }];
