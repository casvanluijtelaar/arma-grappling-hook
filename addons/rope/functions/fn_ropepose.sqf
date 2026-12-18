// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor, hip] call agh_fnc_ropePose: the points, ASL, that the rope is drawn through (ROPE-01, C4): the
// hanging part of agh_fnc_ropeParts, then its coil. Computed from the rope's state and the holder's hip alone, so
// every machine that has the state gets the same points (MP-01). The server's rope, against which every
// machine's drawn rope is measured, is this pose with the hip of agh_fnc_ropeHands on the server.
#include "..\script_component.hpp"

params ["_anchor", ["_hip", []]];
// A grapple gun's line: its own pose (agh_fnc_linePose).
if (_anchor isKindOf "agh_line_anchor") exitWith { [_anchor, _hip] call agh_fnc_linePose };
// With the rope's physics live (agh_physLive, SPK-10), the points of the rope this machine steps (C4).
if (agh_physLive && { netId _anchor in agh_sim }) exitWith { +(((agh_sim get (netId _anchor)) get "rope") get "pos") };
([_anchor, _hip] call agh_fnc_ropeParts) params ["_hang", "_coil"];
if (_coil == 0) exitWith { _hang };
_hang + (([_anchor] call agh_fnc_ropeCoil) select [1, _coil])
