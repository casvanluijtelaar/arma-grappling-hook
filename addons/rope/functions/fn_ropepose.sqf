// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor, hands] call agh_fnc_ropePose: the points, ASL, that the rope is drawn through (ROPE-01, C4): the
// hanging part of agh_fnc_ropeParts, then its coil. Computed from the rope's state and the hands alone, so
// every machine that has the state gets the same points (MP-01). The server's rope, against which every
// machine's drawn rope is measured, is this pose with the hands of agh_fnc_ropeHands on the server.
#include "..\script_component.hpp"

params ["_anchor", ["_hands", []]];
// A grapple gun's line: its own pose (agh_fnc_linePose).
if (_anchor isKindOf "agh_line_anchor") exitWith { [_anchor, _hands] call agh_fnc_linePose };
([_anchor, _hands] call agh_fnc_ropeParts) params ["_hang", "_coil"];
if (_coil == 0) exitWith { _hang };
_hang + (([_anchor] call agh_fnc_ropeCoil) select [1, _coil])
