// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor, hip] call agh_fnc_ropePose: the points, ASL, that the rope is drawn through (ROPE-01, C4): the
// hanging part of agh_fnc_ropeParts, then its coil. Computed from the rope's state and the holder's hip alone, so
// every machine that has the state gets the same points (MP-01). The hip is an ASL point or [] for none; left out,
// it is the hip this machine sees, agh_fnc_ropeHands, as the contract's [anchor] call agh_fnc_ropePose has it
// (spec/07-tech-stack.md, section 6.5). The server's rope, against which every machine's drawn rope is measured, is
// this pose on the server with that hip, the one MP-01 holds every machine's drawn rope to. A laid rope lies as
// agh_fnc_layPose has it.
#include "..\script_component.hpp"

params ["_anchor", "_hip"];
if (!isNil { _anchor getVariable "agh_corners" }) exitWith {
    ([_anchor] call agh_fnc_layPose) params ["_pts", "_coil"];
    _pts + _coil
};
if (isNil "_hip") then { _hip = [_anchor] call agh_fnc_ropeHands };
([_anchor, _hip] call agh_fnc_ropeParts) params ["_hang", "_coil"];
if (_coil == 0) exitWith { _hang };
_hang + (([_anchor] call agh_fnc_ropeCoil) select [1, _coil])
