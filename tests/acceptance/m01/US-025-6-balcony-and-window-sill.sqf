// @check US-025-6 A hook thrown at a balcony or a window sill within reach catches, from every side it can arrive
// @tags acceptance acceptance-m01 US-025 ROPE-03 THR-02 M01-005
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 600
//
// US-025 criterion 3 for the balcony and the window sill, ROPE-03 targets SPK-03 passed
// (docs/milestones/m01.md): Land_i_House_Big_01_V1_F, Land_i_House_Big_02_V1_F and
// Land_i_Stone_HouseBig_V1_F: the first two at each side where the check's own reading of
// ROPE-03 ("lips") finds a lip, a sill, a balcony's parapet or the eave. Land_i_House_Big_01_V1_F
// shows it one only to a hook thrown east, at its west side. Land_i_Stone_HouseBig_V1_F is not
// thrown at: every throw the check aims at the lips it finds there goes past them into the house
// (run r-20261209-060924-34), so it holds no throw (tests/acceptance/docs/m01-suite.md). It throws the short hook
// onto the top behind it and onto the face below it, straight on and 45 degrees either way. The
// check cannot tell a sill's lip from a parapet's on these houses, so their throws are one kind,
// "balcony or window sill", of whose judged throws at least 95 in 100 catch (ROPE-03).

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;

// The houses have their sills and balconies off centre: each side is searched in columns 1 m
// apart across its width, and the lowest lip of the first column that has one is thrown at.
private _cols = [0, 1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6, 7, -7];
private _targets = [
    ["Land_i_House_Big_01_V1_F", [90], 0, _cols, "balcony or window sill"],
    ["Land_i_House_Big_02_V1_F", [0, 90, 180, 270], 0, _cols, "balcony or window sill"]
];
[_targets] call (_acc get "catchTargets");
