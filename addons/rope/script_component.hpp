// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
#define COMPONENT rope
#include "\z\agh\addons\main\script_mod.hpp"
#include "\z\agh\addons\main\script_macros.hpp"

// The rope's physics (C4, prototypes/rope/src/physics/rope.js), in metres, seconds and kilograms.
#define AGH_GRAVITY 9.81
// The rope's own radius, which keeps it off what it lies on.
#define AGH_PHYS_RADIUS 0.02
#define AGH_PHYS_FRICTION 0.6
// No point of the rope goes faster, m/s.
#define AGH_PHYS_FASTEST 60
// Of a length's error left after a step.
#define AGH_PHYS_LATE_LEFT 0.8
// A rope nobody holds is at rest once no point has moved this far in this time (section 1 of 04).
#define AGH_PHYS_REST_WAY 0.03
#define AGH_PHYS_REST_TIME 0.5
// Of the loops a rope let down on the ground falls into.
#define AGH_PHYS_LOOP_RADIUS 0.3
// How soon a rope pulled tight is straight.
#define AGH_PHYS_TAUT_TIME 0.03
// A rope this near a lip's corner bends on it.
#define AGH_PHYS_CORNER 0.1
// The prototype's count of SQF commands a point costs, once a step and in each pass.
#define AGH_PHYS_WORK_STEP 95
#define AGH_PHYS_WORK_PASS 105
// The user's settings of SPK-09, prototypes/rope/rope-settings.json (section 1 of 04).
#define AGH_PHYS_PER_METRE 1.5
#define AGH_PHYS_RATE 30
#define AGH_PHYS_PASSES 2
// kg a metre: Marlow Static LSK 11 mm, 74 g/m.
#define AGH_PHYS_WEIGHT 0.074
// How much a metre of rope gives for each newton: 0.5 % under 85 kg.
#define AGH_PHYS_STRETCH (0.005 / (85 * 9.81))
#define AGH_PHYS_DAMPING 1.5
// A loose rope in flight is slowed by the air alone.
#define AGH_PHYS_AIR_DAMPING 0.3
#define AGH_PHYS_HOOK_MASS 0.75
#define AGH_PHYS_HOOK_RADIUS 0.06
// The width of a column of the game's world whose solid a rope finds once (agh_fnc_physCells).
#define AGH_PHYS_CELL 0.1
