// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, climbState, swinging] call agh_fnc_holdAnim, where the unit is local, each frame of a hold and on
// each change of climb state: plays the mod's own animation state (addons/anims, docs/animations.md) of the
// climb state and the weapon in hand, and returns its name. Holding still, swinging included, with the rifle
// or the sidearm in hand, the climber has it up and uses it as standing still allows (CLB-03); moving on the
// rope, both hands are on it, the rifle slung and the sidearm holstered, and it is still the weapon in hand
// (CLB-09). On the grapple gun's line the rider takes no weapon up (GUN-02). A change of state blends from a
// rope state (playMoveNow); the first state, and a state the game has not reached within AGH_ANIM_SETTLE,
// is put at once (switchMove). The state shows on every machine (both commands run where the unit is local).
#include "..\script_component.hpp"

params ["_unit", "_state", ["_swinging", false]];

private _line = !isNil "agh_climb_hold" && { agh_climb_hold getOrDefault ["line", false] };
private _kind = [_unit] call agh_fnc_weaponKind;
private _rfl = _kind isEqualTo "rfl";
private _want = switch (true) do {
    case (_line): { ["agh_rope_line", "agh_rope_up", "agh_rope_down"] select ((["MOTOR_UP", "MOTOR_DOWN"] find _state) + 1) };
    case (_state isEqualTo "CLIMBING_UP"): { ["agh_rope_up", "agh_rope_up_rfl"] select _rfl };
    case (_state isEqualTo "CLIMBING_DOWN"): { ["agh_rope_down", "agh_rope_down_rfl"] select _rfl };
    case (_state isEqualTo "SLIDING"): { ["agh_rope_slide", "agh_rope_slide_rfl"] select _rfl };
    case (_state isEqualTo "MOVING_SIDEWAYS"): { ["agh_rope_side", "agh_rope_side_rfl"] select _rfl };
    case (_state isEqualTo "PUSHING_OFF"): { ["agh_rope_push", "agh_rope_push_rfl"] select _rfl };
    case (_state isEqualTo "CLIMBING_OVER"): { ["agh_rope_over", "agh_rope_over_rfl"] select _rfl };
    case (_rfl): { "agh_rope_rfl" };
    case (_kind isEqualTo "pst"): { "agh_rope_pst" };
    case (_swinging): { "agh_rope_swing" };
    default { "agh_rope_hold" };
};

private _now = animationState _unit;
if (_now isEqualTo _want) exitWith { _unit setVariable ["agh_anim_want", [_want, time]]; _want };
// The game's own weapon switch on the rope runs through the mod's switch states (CLB-03); it is let run.
if (_now in ["agh_rope_rfl_pst", "agh_rope_rfl_pst_end", "agh_rope_pst_rfl", "agh_rope_pst_rfl_end"] && { _want in ["agh_rope_rfl", "agh_rope_pst"] }) exitWith { _want };

(_unit getVariable ["agh_anim_want", ["", -1]]) params ["_asked", "_at"];
if (_asked isNotEqualTo _want) then {
    _unit setVariable ["agh_anim_want", [_want, time]];
    if ((_now select [0, 9]) isEqualTo "agh_rope_" && { _state isNotEqualTo "CLIMBING_OVER" }) then {
        _unit playMoveNow _want;
    } else {
        _unit switchMove [_want];
    };
} else {
    if (time - _at > AGH_ANIM_SETTLE) then {
        _unit setVariable ["agh_anim_want", [_want, time]];
        _unit switchMove [_want];
    };
};
_want
