// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [posWorld, moving] call agh_fnc_ropeObject, on a machine with a player: creates one local object of the
// game's rope segment model, at its own size, and makes it a feature of type 1: a simple object for a part of a rope
// that lies still, or, moving, the game's own RopeSegment with its simulation off, for the part of a held rope that is
// posed again as its climber moves. The engine keeps simple objects with the static objects of their square of the map
// and looks through them all each time one is moved or deleted, up to 7 ms an object among 20 ropes at one lip; a
// RopeSegment moves at no such cost (docs/placed-rope.md, "How the rope is drawn"; PERF-02, PERF-05). The engine stops
// drawing an object by how small it shows on screen, a feature or not, which for a segment is about 20 m away (ROPE-05).
// Counts in agh_rope_nearOnly each object the engine refuses as a feature.
#include "..\script_component.hpp"

params ["_pos", ["_moving", false]];
private _o = if (_moving) then { "RopeSegment" createVehicleLocal [0, 0, 0] } else { createSimpleObject [AGH_ROPE_MODEL, _pos, true] };
if (_moving) then { _o enableSimulation false };
if !(_o setFeatureType 1) then { agh_rope_nearOnly = agh_rope_nearOnly + 1 };
_o
