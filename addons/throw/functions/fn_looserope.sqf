// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [positionASL, length] call agh_fnc_looseRope, on the machine where the thrower is local: makes a loose rope's engine
// rope (ROPE-11, C18) and returns [end, rope]. The end is an object of the mod's own transport class, agh_loose_end,
// which the engine needs a rope to start from (research/04-engine-ropes.md, section 2): an empty model with no damage,
// at the point given. The rope hangs from it at the length given, its other end free, and the engine's physics moves
// it from there. The engine makes every rope on every machine, from local helpers too (docs/milestones/m00.md, SPK-01's
// follow-up), so one machine makes it, with an end every machine has, and each machine moves its free end itself.
// Each segment of the rope costs the engine time in every frame it moves, more the more objects stand near it, so the
// rope has one for every AGH_LOOSE_SEGMENT m, half as many as the engine gives it by default (PERF-02).
#include "..\script_component.hpp"

params ["_pos", "_len"];
private _end = createVehicle ["agh_loose_end", ASLToATL _pos, [], 0, "CAN_COLLIDE"];
_end allowDamage false;
_end setPosASL _pos;
_end setVelocity [0, 0, 0];
private _rope = ropeCreate [_end, [0, 0, 0], _len, [], [], "Rope", round (_len / AGH_LOOSE_SEGMENT)];
[_end, _rope]
