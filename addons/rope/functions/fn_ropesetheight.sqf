// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor, heightOnRope] call agh_fnc_ropeSetHeight, on the server: keeps the holder's height on the rope, the
// length of rope from their hip down to the lowest point the hip reaches on their part, and so the length of rope above
// the hip (agh_fnc_ropePart). Every machine draws the rope through the holder's hip only within that length
// plus the range tolerance (AUTH-06), so the server shares the length, agh_rope_above on the anchor, each
// time it has moved 0.25 m from the length it last shared, at most 10 times a second.
#include "..\script_component.hpp"

params ["_anchor", "_height"];
private _part = [_anchor] call agh_fnc_ropePart;
if (count _part == 0) exitWith {};
private _lenTop = _part get "lenTop";
private _lenMax = _part get "lenMax";
_height = (_height max 0) min (_lenMax - _lenTop);
_anchor setVariable ["agh_rope_height", _height];
private _len = _lenMax - _height;
if (abs (_len - (_anchor getVariable ["agh_rope_above", -1e9])) < 0.25) exitWith {};
// The server shares the length no more than 10 times a second, however often a client reports (PERF-03):
// a report within 0.1 s of the last share is shared, with the newest height then, once that 0.1 s is up.
private _wait = 0.1 - (diag_tickTime - (_anchor getVariable ["agh_rope_aboveAt", -1]));
if (_wait <= 0) exitWith {
    _anchor setVariable ["agh_rope_aboveAt", diag_tickTime];
    _anchor setVariable ["agh_rope_above", _len, true];
};
if (_anchor getVariable ["agh_rope_abovePending", false]) exitWith {};
_anchor setVariable ["agh_rope_abovePending", true];
[{
    params ["_anchor"];
    if (isNull _anchor) exitWith {};
    _anchor setVariable ["agh_rope_abovePending", false];
    [_anchor, _anchor getVariable ["agh_rope_height", 0]] call agh_fnc_ropeSetHeight;
}, [_anchor], _wait] call CBA_fnc_waitAndExecute;
