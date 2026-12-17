// @check US-023 With no room above the lip, climb over leaves p1 hanging at the top with the "no room" refusal, and it can still wait, climb down, slide or let go
// @tags acceptance acceptance-m02 US-023 CLB-06 CLB-08 FB-03
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// US-023 criteria 1 and 2. With p1 AT_TOP, a VR block is put over the top 0.6 m above it, a low
// overhang that leaves less than the room-to-climb-over height (agh_roomHeight, 1.25 m) above the
// lip. The climb over key leaves p1 AT_TOP on the rope, and p1's machine raises agh_refused
// [p1, "noRoom"], the reason whose hint is "No room to climb over here." (FB-03; the hint's text
// on the screen is the user's to read in G7, tests/acceptance/docs/m02-suite.md). Pressed again it
// is refused again. Then p1 waits, climbs down, slides and lets go.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];

["the overhang", {
    params ["_top"];
    ["Land_VR_Block_04_F", [100, 130, _top + 0.6]] call ((call skd_lib_acceptance_m02) get "make");
}, [_top]] call skd_fnc_step;

["climb over is refused with no room", {
    params ["_top", "_anchor"];
    ["p1", { call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;
    [{ call ((call skd_lib_acceptance_m02) get "unlisten") }, [], "p1"] call skd_fnc_cleanup;
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    for "_n" from 1 to 2 do {
        ["p1", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
        ["p1", { count acc_m02_refused >= (_this select 0) }, format ["p1's machine raises agh_refused (press %1)", _n], 5, [_n]] call skd_fnc_waitUntil;
    };
    private _p = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 3 }, "3 s pass", 10, [_p]] call skd_fnc_waitUntil;
    private _r = ["p1", { [acc_m02_refused apply { _x select 1 }, (acc_m02_log select { (_x select 1) isNotEqualTo "AT_TOP" || { !(_x select 5) } }) apply { _x select 1 }] }] call skd_fnc_on;
    ["refusals heard on p1 [unit, reason], and states off AT_TOP or off the rope since the press", _r] call skd_fnc_evidence;
    [(_r select 0) apply { _x select 1 }, "==", ["noRoom", "noRoom"], "each press is refused with noRoom, once"] call skd_fnc_expect;
    [((_r select 0) select 0) select 0, "==", ["p1"] call skd_fnc_player, "the refusal names p1"] call skd_fnc_expect;
    [_r select 1, "==", [], "p1 stays hanging at the top, on the rope"] call skd_fnc_expect;
    ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", ["p1"] call skd_fnc_player, "the server still has p1 on the rope", 2, [_anchor]] call skd_fnc_expectOn;
}, [_top, _anchor]] call skd_fnc_step;

["p1 can still wait, climb down, slide or let go", {
    params ["_top"];
    {
        _x params ["_key", "_state"];
        ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
        ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", _state, format ["%1 from the top puts p1 %2", _key, _state], 3] call skd_fnc_expectOn;
        ["p1", { ((getPosASL player) select 2) < (_this select 0) - 2.3 }, format ["p1 goes down from the top (%1)", _state], 10, [_top]] call skd_fnc_waitUntil;
        ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
        ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
        ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "AT_TOP", "p1 climbs back to the top", 30] call skd_fnc_expectOn;
        ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    } forEach [["agh_climbDown", "CLIMBING_DOWN"], ["agh_slide", "SLIDING"]];
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStart") }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 lets go", 2] call skd_fnc_expectOn;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStop") }] call skd_fnc_on;
}, [_top]] call skd_fnc_step;
