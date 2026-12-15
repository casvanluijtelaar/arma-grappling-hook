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
// is put at once (switchMove). Each rope state the unit reaches is sent to every other machine
// (agh_fnc_animSend), as the game shows a remote unit only in states its own moves lead to.
#include "..\script_component.hpp"

params ["_unit", "_state", ["_swinging", false]];

private _held = !isNil "agh_climb_hold";
private _line = _held && { agh_climb_hold getOrDefault ["line", false] };
private _kind = [_unit] call agh_fnc_weaponKind;
private _rfl = _kind isEqualTo "rfl";
// Climbing up or down, the state of the pace nearest the climb's: a loop of the climb is AGH_ANIM_LOOP of rope,
// and the paces go up by a factor of the square root of two (CLB-01, docs/animations.md).
private _paced = {
    params ["_move"];
    private _rate = abs ([0, agh_climb_hold getOrDefault ["lenRate", 0]] select _held);
    private _i = 0 max (round (6 + 2 * (log ((_rate / AGH_ANIM_LOOP) max 0.01) / log 2))) min 9;
    format ["agh_rope_%1%2_%3", _move, ["", "_rfl"] select _rfl, AGH_ANIM_PACES select _i]
};
private _want = switch (true) do {
    // On the grapple gun's line the motor carries the rider, still or moving (GUN-02).
    case (_line): { "agh_rope_line" };
    case (_state isEqualTo "CLIMBING_UP"): { ["up"] call _paced };
    case (_state isEqualTo "CLIMBING_DOWN"): { ["down"] call _paced };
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
if ((_now select [0, 9]) isEqualTo "agh_rope_") then { [_unit, _now] call agh_fnc_animSend };
if (_now isEqualTo _want) exitWith { _unit setVariable ["agh_anim_want", [_want, time]]; _want };
// The game's own weapon switch on the rope runs through the mod's switch states (CLB-03); it is let run.
if (_now in ["agh_rope_rfl_pst", "agh_rope_rfl_pst_end", "agh_rope_pst_rfl", "agh_rope_pst_rfl_end"] && { _want in ["agh_rope_rfl", "agh_rope_pst"] }) exitWith { _want };

(_unit getVariable ["agh_anim_want", ["", -1]]) params ["_asked", "_at"];
if (_asked isNotEqualTo _want) then {
    _unit setVariable ["agh_anim_want", [_want, time]];
    if ((_now select [0, 9]) isEqualTo "agh_rope_" && { _state isNotEqualTo "CLIMBING_OVER" }) then {
        _unit playMoveNow _want;
    } else {
        // A state put at once is reached at once, and sent now: the climb over is put once and not looked at again.
        _unit switchMove [_want];
        [_unit, _want] call agh_fnc_animSend;
    };
} else {
    if (time - _at > AGH_ANIM_SETTLE) then {
        _unit setVariable ["agh_anim_want", [_want, time]];
        _unit switchMove [_want];
        [_unit, _want] call agh_fnc_animSend;
    };
};
_want
