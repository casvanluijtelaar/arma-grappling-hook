// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_ropeHands: where this machine draws the rope through its holder's hands, ASL, or []
// when nobody holds it (PR-07 step 5). Read from the holder as this machine draws them, so the rope moves
// with the climber it is seen with.
#include "..\script_component.hpp"

params ["_anchor"];

private _holder = _anchor getVariable ["agh_holder", objNull];
if (isNull _holder || {!alive _holder} || {(_holder getVariable ["agh_onRope", objNull]) isNotEqualTo _anchor}) exitWith { [] };
([_anchor] call agh_fnc_ropeLine) params ["_top", "", "_facing"];
private _feet = getPosASLVisual _holder;
[(_top select 0) + AGH_ROPE_HANDS_OUT * sin _facing, (_top select 1) + AGH_ROPE_HANDS_OUT * cos _facing, (_feet select 2) + AGH_ROPE_HANDS_UP]
