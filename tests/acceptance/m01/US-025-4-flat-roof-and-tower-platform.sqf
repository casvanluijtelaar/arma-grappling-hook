// @check US-025-4 A hook thrown at a railed flat roof or a tower platform within reach catches, from every side it can arrive
// @tags acceptance acceptance-m01 US-025 ROPE-03 THR-02 M01-004 M01-006
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 600
//
// US-025 criterion 3 for the ROPE-03 targets SPK-03 left open (docs/milestones/m01.md, "What
// waits"): the railed flat roof Land_Cargo_HQ_V1_F and the tower platforms
// Land_Cargo_Patrol_V1_F and Land_Cargo_Tower_V1_F, at two sides each. The check finds each lip
// itself ("lips") and throws the short hook onto the top behind it and onto the face below it,
// straight on and 45 degrees either way. The promise is asserted as written: every throw at a
// lip catches. The flat roof Land_i_Shop_01_V1_F is US-001-1's.

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;

private _targets = [
    ["Land_Cargo_HQ_V1_F", [0, 90]],
    ["Land_Cargo_Patrol_V1_F", [0, 180]],
    ["Land_Cargo_Tower_V1_F", [0, 270]]
];
[_targets] call (_acc get "catchTargets");
