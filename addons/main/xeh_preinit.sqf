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

[
    "agh_ropeLengthRound", "SLIDER",
    [localize "STR_agh_main_ropeLengthRound", localize "STR_agh_main_ropeLengthRoundTip"],
    _category, [2, 100, 100, 1], 1
] call CBA_fnc_addSetting;

private _climb = [localize "STR_agh_main_category", localize "STR_agh_main_categoryClimb"];

[
    "agh_speedUp", "SLIDER",
    [localize "STR_agh_main_speedUp", localize "STR_agh_main_speedUpTip"],
    _climb, [0.05, 2, 0.6, 2], 1
] call CBA_fnc_addSetting;

[
    "agh_speedDown", "SLIDER",
    [localize "STR_agh_main_speedDown", localize "STR_agh_main_speedDownTip"],
    _climb, [0.05, 2, 0.5, 2], 1
] call CBA_fnc_addSetting;

[
    "agh_speedSlide", "SLIDER",
    [localize "STR_agh_main_speedSlide", localize "STR_agh_main_speedSlideTip"],
    _climb, [0.5, 6, 3, 2], 1
] call CBA_fnc_addSetting;

[
    "agh_speedSide", "SLIDER",
    [localize "STR_agh_main_speedSide", localize "STR_agh_main_speedSideTip"],
    _climb, [0.05, 2, 1.2, 2], 1
] call CBA_fnc_addSetting;

[
    "agh_loadFloor", "SLIDER",
    [localize "STR_agh_main_loadFloor", localize "STR_agh_main_loadFloorTip"],
    _climb, [0, 1, 0.3, 2], 1
] call CBA_fnc_addSetting;

// How much load slows hand climbing and walking the wall (CLB-04): speed x max(floor, 1 - this x load).
[
    "agh_loadSlowdown", "SLIDER",
    [localize "STR_agh_main_loadSlowdown", localize "STR_agh_main_loadSlowdownTip"],
    _climb, [0, 2, 0.5, 2], 1
] call CBA_fnc_addSetting;

// The room a climb over needs above a lip (CLB-08, CLB-15), sized to the game's crouch a climb over ends in
// (spec/04-functional-requirements.md, section 1).
[
    "agh_roomHeight", "SLIDER",
    [localize "STR_agh_main_roomHeight", localize "STR_agh_main_roomHeightTip"],
    _climb, [0.5, 2, 1.25, 2], 1
] call CBA_fnc_addSetting;

[
    "agh_roomDepth", "SLIDER",
    [localize "STR_agh_main_roomDepth", localize "STR_agh_main_roomDepthTip"],
    _climb, [0.3, 2, 1.3, 2], 1
] call CBA_fnc_addSetting;

[
    "agh_roomWidth", "SLIDER",
    [localize "STR_agh_main_roomWidth", localize "STR_agh_main_roomWidthTip"],
    _climb, [0.3, 1.5, 0.6, 2], 1
] call CBA_fnc_addSetting;

private _throw =[localize "STR_agh_main_category", localize "STR_agh_main_categoryThrow"];

// The thrown hook's launch speed, used as set at every elevation (THR-01).
[
    "agh_throwSpeed", "SLIDER",
    [localize "STR_agh_main_throwSpeed", localize "STR_agh_main_throwSpeedTip"],
    _throw, [5, 30, 14, 1], 1
] call CBA_fnc_addSetting;

// The grapple gun: its launch speed (GUN-06), and its motor (GUN-07).
private _gun = [localize "STR_agh_main_category", localize "STR_agh_main_categoryGun"];

[
    "agh_gunSpeed", "SLIDER",
    [localize "STR_agh_main_gunSpeed", localize "STR_agh_main_gunSpeedTip"],
    _gun, [10, 100, 31.3, 1], 1
] call CBA_fnc_addSetting;

[
    "agh_speedMotor", "SLIDER",
    [localize "STR_agh_main_speedMotor", localize "STR_agh_main_speedMotorTip"],
    _gun, [0.2, 5, 1.0, 2], 1
] call CBA_fnc_addSetting;

// The 40mm round's launch speed, the same from every launcher (GL-01).
[
    "agh_40mmSpeed", "SLIDER",
    [localize "STR_agh_main_40mmSpeed", localize "STR_agh_main_40mmSpeedTip"],
    [localize "STR_agh_main_category", localize "STR_agh_main_category40mm"], [10, 100, 22.1, 1], 1
] call CBA_fnc_addSetting;

// The edge values of ROPE-03, which the server's edge finder reads (spec/04-functional-requirements.md, section 1).
private _edge = [localize "STR_agh_main_category", localize "STR_agh_main_categoryEdge"];

[
    "agh_edgeTopNormal", "SLIDER",
    [localize "STR_agh_main_edgeTopNormal", localize "STR_agh_main_edgeTopNormalTip"],
    _edge, [0.5, 1, 0.8, 2], 1
] call CBA_fnc_addSetting;

[
    "agh_edgeTopDepth", "SLIDER",
    [localize "STR_agh_main_edgeTopDepth", localize "STR_agh_main_edgeTopDepthTip"],
    _edge, [0.05, 1, 0.15, 2], 1
] call CBA_fnc_addSetting;

[
    "agh_edgeDrop", "SLIDER",
    [localize "STR_agh_main_edgeDrop", localize "STR_agh_main_edgeDropTip"],
    _edge, [0.5, 5, 1.5, 1], 1
] call CBA_fnc_addSetting;

[
    "agh_edgeCatchHeight", "SLIDER",
    [localize "STR_agh_main_edgeCatchHeight", localize "STR_agh_main_edgeCatchHeightTip"],
    _edge, [0.3, 2, 1.0, 1], 1
] call CBA_fnc_addSetting;

[
    "agh_edgeCatchDepth", "SLIDER",
    [localize "STR_agh_main_edgeCatchDepth", localize "STR_agh_main_edgeCatchDepthTip"],
    _edge, [0.5, 10, 3.0, 1], 1
] call CBA_fnc_addSetting;

// The unit the edge finder's rays skip while it decides (agh_fnc_edgeRay).
agh_edge_ignore = objNull;
