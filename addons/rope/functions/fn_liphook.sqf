// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_lipHook: where the bare hook sits on a rope's lip (ROPE-05), [crownASL, up, eyeASL]: its
// crown, where the prongs meet, rests on the lip just out from it, its shank hangs down the face leaning out a
// little along up, and the rope is tied at its eye, AGH_HOOK_CROWN + AGH_HOOK_EYE down the shank from the crown.
// Works on every machine that has the anchor's state.
#include "..\script_component.hpp"

params ["_anchor"];
private _facing = _anchor getVariable ["agh_facing", 0];
private _out = [sin _facing, cos _facing, 0];
private _up = vectorNormalized ((_out vectorMultiply 0.2) vectorAdd [0, 0, -1]);
private _crown = (getPosASL _anchor) vectorAdd (_out vectorMultiply 0.06) vectorAdd [0, 0, 0.02];
[_crown, _up, _crown vectorAdd (_up vectorMultiply (AGH_HOOK_CROWN + AGH_HOOK_EYE))]
