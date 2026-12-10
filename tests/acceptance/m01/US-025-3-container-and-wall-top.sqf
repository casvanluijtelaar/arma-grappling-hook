// @check US-025-3 A hook thrown at a container or a wall top within reach catches, from every side it can arrive
// @tags acceptance acceptance-m01 US-025 ROPE-03 THR-02
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 600
//
// US-025 criterion 3 for the container and the wall top, the ROPE-03 targets SPK-03 passed
// (docs/milestones/m01.md): Land_Cargo20_military_green_F, Land_Cargo40_military_green_F,
// Land_CncWall4_F and Land_Mil_WallBig_4m_F. The check finds each lip itself ("lips" in
// tests/_lib/acceptance_m01.sqf), and throws the short hook onto the top behind it and onto the
// face below it, straight on and 45 degrees either way, at two sides. Of each kind's judged
// throws, "container" and "wall top", at least 95 in 100 catch (ROPE-03); every target is thrown
// at before the check judges, and every throw that misses is listed.

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;

private _cols = [0, 1, -1, 2, -2];
private _targets = [
    ["Land_Cargo20_military_green_F", [0, 90], 0, _cols, "container"],
    ["Land_Cargo40_military_green_F", [0, 270], 0, _cols, "container"],
    ["Land_CncWall4_F", [0, 180], 0, _cols, "wall top"],
    ["Land_Mil_WallBig_4m_F", [180, 0], 0, _cols, "wall top"]
];
private _all = [_targets] call (_acc get "catchTargets");
