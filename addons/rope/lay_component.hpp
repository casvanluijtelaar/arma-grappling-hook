// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The laid rope's constants and its ray (SPK-07, plan/implementation-plan.md, section 4), shared by the
// functions\fn_lay*.sqf files. The constants are those of prototypes/rope-lay/src/trace/trace.js.

// Rise over run, about 50 degrees: a steeper part of the rope is climbed, a flatter one is lain on.
#define LAY_STEEP 1.2
// A ray from hit to hit runs this far, m, above the surface, and one begins this far off a face.
#define LAY_LIFT 0.1
// The least height, m, that counts as a climb.
#define LAY_CLIMB_MIN 1.5
// The deepest a gap is halved.
#define LAY_DEPTH 24

// The first solid surface from FROM to TO into HIT, or []: on the geometry LOD, the view geometry where a model has
// none (ROPE-03). Needs _solid, the objects this trace has found to hold a rope, _past, those it looks past, and
// _ign, an object no ray meets. Written out in place, as a function call costs about what a ray does (PERF-06).
#define LAY_RAY(HIT,FROM,TO) \
    HIT = (lineIntersectsSurfaces [FROM, TO, _ign, objNull, true, 1, "GEOM", "VIEW"]) param [0, []]; \
    if (HIT isNotEqualTo [] && { !isNull (HIT select 2) } && { !((HIT select 2) in _solid) }) then { \
        HIT = [FROM, TO, _ign, _solid, _past] call agh_fnc_layPast; \
    }
// Metres between two rays down, at most, where a catch is decided.
#define LAY_CATCH_SPACING 0.25
// What simplifying and pulling taut look at a point costs, in points to a unit, a unit being a ray with the script around
// it; how many points of a profile a unit sorts into corners; and what the laying costs, in units to a corner
// (agh_fnc_layStep).
#define LAY_LOOKS 3
#define LAY_LOOKS_TAUT 2
#define LAY_KEEP 20
#define LAY_UNITS_LAY 0.5
// And a point of the profile whose rays go with many others in one command.
#define LAY_UNITS_PAIR 0.8
// The rays from all round a point of the rope, 22.5 degrees apart, begin these m off it; all of them together cost
// about this many units.
#define LAY_ROUND [[0.0, 0.35], [0.1339, 0.3234], [0.2475, 0.2475], [0.3234, 0.1339], [0.35, 0.0], [0.3234, -0.1339], [0.2475, -0.2475], [0.1339, -0.3234], [0.0, -0.35], [-0.1339, -0.3234], [-0.2475, -0.2475], [-0.3234, -0.1339], [-0.35, -0.0], [-0.3234, 0.1339], [-0.2475, 0.2475], [-0.1339, 0.3234]]
#define LAY_UNITS_ROUND 5
// And what the look for a lip above a face costs at most, about.
#define LAY_UNITS_ABOVE 12
