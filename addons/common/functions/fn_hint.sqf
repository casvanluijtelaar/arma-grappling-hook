// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [reason] call agh_fnc_hint: shows the player the hint of a refusal's reason (FB-03), in their language
// where the mod is translated, for AGH_HINT_TIME s from the last refusal.
#include "..\script_component.hpp"

params [["_reason", "", [""]]];
if (!hasInterface) exitWith {};

private _text = switch (_reason) do {
    case "taken": { localize "STR_agh_common_hint_taken" };
    case "noEdge": { localize "STR_agh_common_hint_noEdge" };
    case "noRoom": { localize "STR_agh_common_hint_noRoom" };
    case "noStamina": { localize "STR_agh_common_hint_noStamina" };
    case "limit": { localize "STR_agh_common_hint_limit" };
    case "switchedOff": { localize "STR_agh_common_hint_switchedOff" };
    case "outOfReach": { localize "STR_agh_common_hint_outOfReach" };
    default { "" };
};
if (_text isNotEqualTo "") then {
    hint _text;
    [AGH_HINT_TIME] call agh_fnc_hintEnd;
};
