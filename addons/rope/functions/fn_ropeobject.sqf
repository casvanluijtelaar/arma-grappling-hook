// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [posWorld] call agh_fnc_ropeObject, on a machine with a player: creates one local simple object of the
// game's rope segment model, at its own size, and makes it a feature of type 1. The engine stops drawing an
// object by how small it shows on screen, a feature or not, which for a segment is about 20 m away (ROPE-05).
// Counts in agh_rope_nearOnly each object the engine refuses as a feature.
#include "..\script_component.hpp"

params ["_pos"];
private _o = createSimpleObject [AGH_ROPE_MODEL, _pos, true];
if !(_o setFeatureType 1) then { agh_rope_nearOnly = agh_rope_nearOnly + 1 };
_o
