// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The laid rope's constants and its ray (SPK-07, plan/implementation-plan.md, section 4), shared by the
// functions\fn_lay*.sqf files. The constants are those of prototypes/rope-lay/src/trace/trace.js.

// Rise over run, about 50 degrees: a steeper part of the rope is climbed, a flatter one is lain on.
#define LAY_STEEP 1.2
// A ray from hit to hit runs this far, m, above the surface, and one begins this far off a face.
#define LAY_LIFT 0.05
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
// What simplifying looks at a point costs, in points to a unit, a unit being a ray with the script around it; and what
// the look for a lip and the laying cost, in units to a corner (agh_fnc_layStep).
#define LAY_LOOKS 3
#define LAY_UNITS_LIP 0.5
#define LAY_UNITS_LAY 3
