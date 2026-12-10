// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_ropeHands: where this machine draws the rope through its holder's hands, ASL, or []
// when nobody holds it (PR-07 step 5). Read from the holder as this machine draws them: AGH_ROPE_HANDS_UP
// above the feet and AGH_ROPE_HANDS_OUT in front of them, the way the holder faces, so the rope follows the
// climber's swing as each machine sees it (ROPE-01, MP-01). Only within the range the server granted
// (AUTH-06): never above the rope's top, nor further from it than the server's length of rope above the
// hands, agh_rope_above, plus the range tolerance of 1.5 m; hands seen outside it are drawn through the
// nearest point within it.
#include "..\script_component.hpp"

params ["_anchor"];
// A grapple gun's line: its rider's hands (agh_fnc_lineHands).
if (_anchor isKindOf "agh_line_anchor") exitWith { [_anchor] call agh_fnc_lineHands };

private _holder = _anchor getVariable ["agh_holder", objNull];
if (isNull _holder || {!alive _holder} || {(_holder getVariable ["agh_onRope", objNull]) isNotEqualTo _anchor}) exitWith { [] };
private _top = ([_anchor] call agh_fnc_ropeLine) select 0;
private _dir = vectorDirVisual _holder;
_dir = [_dir select 0, _dir select 1, 0];
_dir = if (vectorMagnitude _dir < 0.01) then { [0, 0, 0] } else { vectorNormalized _dir };
private _hands = ((getPosASLVisual _holder) vectorAdd (_dir vectorMultiply AGH_ROPE_HANDS_OUT)) vectorAdd [0, 0, AGH_ROPE_HANDS_UP];

([_anchor] call agh_fnc_ropeLenRange) params ["_lenTop"];
private _max = (_anchor getVariable ["agh_rope_above", _anchor getVariable ["agh_length", 0]]) + 1.5;
private _r = _hands vectorDiff _top;
if (vectorMagnitude _r > _max) then { _hands = _top vectorAdd ((vectorNormalized _r) vectorMultiply _max) };
if ((_hands select 2) > (_top select 2) - _lenTop) then { _hands set [2, (_top select 2) - _lenTop] };
_hands
