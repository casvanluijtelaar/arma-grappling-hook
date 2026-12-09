// @check US-025-5 A hook thrown at a rock cliff's edge within reach catches, from every side it can arrive
// @tags acceptance acceptance-m01 US-025 ROPE-03 THR-02 M01-004 M01-006
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 900
//
// US-025 criterion 3 for the rock cliff, a ROPE-03 target SPK-03 left open
// (docs/milestones/m01.md, "What waits"): the six rock classes the spec names, at two sides
// each. The check finds each lip itself ("lips") and throws the short hook onto the top behind
// it and onto the face below it, straight on and 45 degrees either way. The promise is asserted
// as written: every throw at a lip catches. A terrain cliff waits for a map with one, as the
// setups run on VR (spec/04-functional-requirements.md, ROPE-03).

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;

// Each side is searched in columns 1 m apart across the rock, for the lowest lip of the first
// column that has one.
private _cols = [0, 1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6];
private _targets = [
    ["Land_StoneSharp_small", [0, 180], 0, _cols],
    ["Land_StoneSharp_wall", [0, 180], 0, _cols],
    ["Land_BluntRock_spike", [0, 180], 0, _cols],
    ["Land_BluntRock_wallH", [0, 180], 0, _cols],
    ["Land_SharpRock_monolith", [0, 180], 0, _cols],
    ["Land_SharpRock_spike", [0, 180], 0, _cols]
];
[_targets] call (_acc get "catchTargets");
