// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Pre-init on every machine: the start line, and the settings (CFG-01). Every setting is global, so the
// server's value holds on every machine.
#include "script_component.hpp"

diag_log text format ["AGH|start|%1", getText (configFile >> "CfgPatches" >> "agh_main" >> "versionStr")];

private _category = [localize "STR_agh_main_category", localize "STR_agh_main_categoryRope"];

[
    "agh_ropeLengthShort", "SLIDER",
    [localize "STR_agh_main_ropeLengthShort", localize "STR_agh_main_ropeLengthShortTip"],
    _category, [2, 100, 15, 1], 1
] call CBA_fnc_addSetting;

[
    "agh_ropeLengthLong", "SLIDER",
    [localize "STR_agh_main_ropeLengthLong", localize "STR_agh_main_ropeLengthLongTip"],
    _category, [2, 100, 30, 1], 1
] call CBA_fnc_addSetting;

private _climb = [localize "STR_agh_main_category", localize "STR_agh_main_categoryClimb"];

[
    "agh_speedUp", "SLIDER",
    [localize "STR_agh_main_speedUp", localize "STR_agh_main_speedUpTip"],
    _climb, [0.05, 2, 0.3, 2], 1
] call CBA_fnc_addSetting;

[
    "agh_speedDown", "SLIDER",
    [localize "STR_agh_main_speedDown", localize "STR_agh_main_speedDownTip"],
    _climb, [0.05, 2, 0.5, 2], 1
] call CBA_fnc_addSetting;
