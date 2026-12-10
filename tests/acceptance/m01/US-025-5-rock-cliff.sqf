// @check US-025-5 A hook thrown at a rock cliff's real lip within reach catches, from every side it can arrive
// @tags acceptance acceptance-m01 US-025 ROPE-03 THR-02 M01-004
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 1500
//
// US-025 criterion 3 for the rock cliff at its real lips (ROPE-03): the five rock classes ROPE-03
// names with real lips, at every side, all the kind "rock cliff". The check finds each lip
// itself ("lips") and keeps only a real one ("realLip"): a level top the top depth deep at a
// corner and a sheer drop. A rough rounded rock is not held to the bar
// (plan/deferred/06-rough-rounded-rocks.md), so Land_StoneSharp_small, whose every lip is
// rough, is not thrown at. The short hook goes onto the top behind the lip and onto the face
// below it, straight on and 45 degrees either way; of the judged throws at least 95 in 100 catch,
// read on this run's throws. A terrain cliff waits for a map with one, as the setups run on VR.

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;

// Each side is searched in columns 1 m apart across the rock, for the lowest real lip of the
// first column that has one.
private _cols = [0, 1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6];
private _keep = { _this call ((call skd_lib_acceptance_m01) get "realLip") };
private _targets = [
    ["Land_StoneSharp_wall", [0, 90, 180, 270], 0, _cols, "rock cliff", _keep],
    ["Land_BluntRock_spike", [0, 90, 180, 270], 0, _cols, "rock cliff", _keep],
    ["Land_BluntRock_wallH", [0, 90, 180, 270], 0, _cols, "rock cliff", _keep],
    ["Land_SharpRock_monolith", [0, 90, 180, 270], 0, _cols, "rock cliff", _keep],
    ["Land_SharpRock_spike", [0, 90, 180, 270], 0, _cols, "rock cliff", _keep]
];
[_targets] call (_acc get "catchTargets");
