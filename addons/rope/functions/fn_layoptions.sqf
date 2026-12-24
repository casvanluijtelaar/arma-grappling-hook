// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [spacing, ropeLength] call agh_fnc_layOptions: the settings of one trace (SPK-07), a HashMap: the prototype's
// defaults (prototypes/rope-lay/src/trace/trace.js, DEFAULTS), with the catch's values from ROPE-03's settings.
//   spacing    m between two rays down               link, refine   rays from hit to hit; halving the gap at an edge
//   edge       how exact an edge is found            jump           a height difference that is an edge
//   nudge      to either side of a wall's face       tolerance      how far simplifying may move the rope
//   standDepth a top this deep is stood on           bridge         the deepest dip the rope is pulled across
//   level      a normal this upright is a top        length         the rope's
#include "..\script_component.hpp"

params [["_spacing", 0.25], ["_length", 30]];
createHashMapFromArray [
    ["spacing", _spacing], ["link", true], ["refine", true], ["edge", 0.01], ["jump", 0.3], ["nudge", 0.002],
    ["tolerance", 0.02], ["standDepth", 0.6], ["bridge", 0.6], ["length", _length], ["level", agh_edgeTopNormal],
    ["catchHeight", agh_edgeCatchHeight + 0.05], ["catchDepth", agh_edgeCatchDepth], ["drop", agh_edgeDrop]
]
