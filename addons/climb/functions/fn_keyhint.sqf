// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, onLine] call agh_fnc_keyHint, on the climber's machine: on getting on a rope, shows the player for 5
// seconds the keys bound now to climb up, climb down, slide, let go, climb over, move left, move right and push
// off, and on the grapple gun's line (onLine) the first five (FB-04), each by the key the player has bound to
// it. Keeps the text and when it showed in agh_climb_keyHint.
#include "..\script_component.hpp"

params ["_unit", ["_onLine", false]];
if (!hasInterface || {_unit isNotEqualTo player}) exitWith {};

private _key = {
    params ["_action"];
    private _bind = ["Grappling hooks", _action] call CBA_fnc_getKeybind;
    if (isNil "_bind") exitWith { localize "STR_agh_climb_hintUnbound" };
    private _k = _bind select 5;
    if ((_k select 0) < 0) exitWith { localize "STR_agh_climb_hintUnbound" };
    _k call CBA_fnc_localizeKey
};
private _lines = [
    ["STR_agh_climb_keyClimbUp", "agh_climbUp"], ["STR_agh_climb_keyClimbDown", "agh_climbDown"],
    ["STR_agh_climb_keySlide", "agh_slide"], ["STR_agh_climb_keyLetGo", "agh_letGo"],
    ["STR_agh_climb_keyClimbOver", "agh_climbOver"], ["STR_agh_climb_keyMoveLeft", "agh_moveLeft"],
    ["STR_agh_climb_keyMoveRight", "agh_moveRight"], ["STR_agh_climb_keyPushOff", "agh_pushOff"]
] select [0, [8, 5] select _onLine] apply { format ["%1: %2", localize (_x select 0), [_x select 1] call _key] };
private _text = _lines joinString "\n";
hintSilent _text;
agh_climb_keyHint = [_text, time];
[{
    if (!isNil "agh_climb_keyHint" && { (agh_climb_keyHint select 1) isEqualTo _this }) then { hintSilent "" };
}, time, 5] call CBA_fnc_waitAndExecute;
