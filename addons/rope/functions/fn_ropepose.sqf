// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor, hip] call agh_fnc_ropePose: the points, ASL, that the rope is drawn through (ROPE-01, C4), from the hook to its
// end and on through its coil: as it was laid (agh_fnc_layPose), and with somebody on it, the part they are on through
// their hip (agh_fnc_ropeHeld). Computed from the rope's state and the holder's hip alone, so every machine that has the
// state gets the same points (MP-01). The hip is an ASL point or [] for none; left out, it is the hip this machine sees,
// agh_fnc_ropeHands, as the contract's [anchor] call agh_fnc_ropePose has it (spec/07-tech-stack.md, section 6.5). The
// server's rope, against which every machine's drawn rope is measured, is this pose on the server with that hip.
#include "..\script_component.hpp"

params ["_anchor", "_hip"];
if (isNil "_hip") then { _hip = [_anchor] call agh_fnc_ropeHands };
([_anchor] call agh_fnc_layPose) params ["_pts", "_coil"];
if (_hip isEqualTo []) exitWith { _pts + _coil };
([_anchor, _hip] call agh_fnc_ropeHeld) params ["_from", "_to", "_held"];
(_pts select [0, _from]) + _held + (_pts select [_to + 1]) + _coil
