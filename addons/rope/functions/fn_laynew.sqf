// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [originASL, endASL, arc, options, lip, mustCatch, solid, past, ignore] call agh_fnc_layNew: a trace of the rope
// along one flight, not yet begun (layAlong of the prototype, SPK-07), for agh_fnc_layStep to go on with. end is where
// the flight stops, a little off the surface; arc is agh_fnc_layArc's; lip is one agh_fnc_layAbove found above the
// flight's end, [s, height], or []; with mustCatch there is a rope only if an edge lies behind the end, and only that
// far back is looked at until one does. Without a lip the last few metres are looked at first, for the lip the hook is
// dragged to. The trace runs in the upright plane from the origin to the end. A flight that
// goes on past the touch, a hook that rolled on, is looked down on from the touch's height, or the end's if higher.
#include "..\script_component.hpp"

params ["_origin", "_end", "_arc", "_o", ["_lip", []], ["_mustCatch", false], ["_solid", []], ["_past", []], ["_ign", objNull]];
private _along = _end vectorDiff _origin;
_along set [2, 0];
private _span = vectorMagnitude _along;
_along = if (_span < 0.01) then { [0, 1, 0] } else { _along vectorMultiply (1 / _span) };
_arc params ["_touch", "_height", "_m", "_k"];
// Ground further back from the hook than the rope is long is never reached, so it is not looked at.
private _first = 0 max (_span - (_o get "length") - 1);
private _near = if (_lip isEqualTo []) then { _first max (_span - 2 * (_o get "catchDepth") - 0.5) } else { _first };
createHashMapFromArray [
    ["plane", [_origin select 0, _origin select 1, _along select 0, _along select 1]], ["arc", [_touch, _height, _m, _k]],
    ["span", _span], ["endZ", _end select 2], ["opts", _o], ["lip", _lip], ["mustCatch", _mustCatch], ["caught", _lip isNotEqualTo []],
    ["first", _first], ["near", _near], ["solid", _solid], ["past", _past], ["ign", _ign],
    ["phase", "begin"], ["profile", []], ["stack", []], ["part", []], ["tail", []], ["simple", []], ["rays", 0], ["result", []]
]
