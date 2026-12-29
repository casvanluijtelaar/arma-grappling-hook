// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [piece, moving] call agh_fnc_ropeObject, on a machine with a player: creates one local object of the rope's piece, an
// index in agh_rope_pieces, and makes it a feature of type 1: a simple object for a part of a rope that lies still, or,
// moving, the mod's class of that piece, a RopeSegment of the game's with its simulation off, for the part of a held rope
// that is posed again as its climber moves. The engine keeps simple objects with the static objects of their square of the
// map and looks through them all each time one is moved or deleted; a RopeSegment moves at no such cost
// (docs/placed-rope.md, "How the rope is drawn"; PERF-02, PERF-05).
// Counts in agh_rope_nearOnly each object the engine refuses as a feature.
#include "..\script_component.hpp"

params ["_piece", ["_moving", false]];
private _name = agh_rope_pieces select _piece;
private _o = if (_moving) then { ("agh_" + _name) createVehicleLocal [0, 0, 0] } else { createSimpleObject [format ["z\agh\addons\rope\data\%1.p3d", _name], [0, 0, 0], true] };
if (_moving) then { _o enableSimulation false };
if !(_o setFeatureType 1) then { agh_rope_nearOnly = agh_rope_nearOnly + 1 };
_o
