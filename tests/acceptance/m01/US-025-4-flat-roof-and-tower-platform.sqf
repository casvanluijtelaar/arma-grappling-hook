// @check US-025-4 A hook thrown at a railed flat roof or a tower platform within reach catches, from every side it can arrive
// @tags acceptance acceptance-m01 US-025 ROPE-03 THR-02 M01-004 M01-007 M17-005
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 1200
//
// US-025 criterion 3 for the flat roof and the tower platform, each kind as ROPE-03 names its
// targets: the flat roofs Land_i_Shop_01_V1_F, at its east and west roof edges, and the railed
// Land_Cargo_HQ_V1_F; the tower platforms Land_Cargo_Patrol_V1_F and Land_Cargo_Tower_V1_F; at
// every side, as a hook arrives from every side; so each kind has 20 judged throws or more, and a
// rate of 95 in 100 does not turn on a single throw. The check finds each lip itself ("lips") and throws the short hook onto the top
// behind it and onto the face below it, straight on and 45 degrees either way. Of each kind's
// judged throws at least 95 in 100 catch, read on this run's throws. A hook that touches a face
// running on above the catch height, such as the wall that rises from a narrow ledge, or an
// underside, has no edge there (ROPE-03): it is not a throw at a lip, and it must not catch.
// The lip thrown at has a top under the hook's way back from each of the three approaches
// ("topEachWay"): the middle of the patrol tower's south side runs along a 0.06 m beam beside the
// ladder hatch, a top only straight on (M01-007).

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;

private _cols = [0, 1, -1, 2, -2];
private _keep = { _this call ((call skd_lib_acceptance_m01) get "topEachWay") };
private _targets = [
    ["Land_i_Shop_01_V1_F", [90, 270], 0, _cols, "flat roof", _keep],
    ["Land_Cargo_HQ_V1_F", [0, 90, 180, 270], 0, _cols, "flat roof", _keep],
    ["Land_Cargo_Patrol_V1_F", [0, 90, 180, 270], 0, _cols, "tower platform", _keep],
    ["Land_Cargo_Tower_V1_F", [0, 90, 180, 270], 0, _cols, "tower platform", _keep]
];
[_targets] call (_acc get "catchTargets");
