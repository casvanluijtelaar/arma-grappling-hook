// @check US-001-1 A hook thrown at a flat roof's edge catches, and within one second a rope hangs taut from the lip down the face
// @tags acceptance acceptance-m01 US-001 THR-01 THR-02 ROPE-01 FB-01
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 90
//
// US-001 criterion 1 and FB-01. p1 holds the short hook as its only throwable, the game's
// throwable selection's choice, and throws it at the lip of a flat roof, Land_i_Shop_01_V1_F
// (ROPE-03's flat roof target), at the lip of its roof on its west side, 8.3 m up, standing 6 m
// out from the face on a block whose top is 1.5 m below the roof. The catch is the server's
// agh_decided; "within one second" is timed on p1's own clock, from the hook's first touch (its
// own HitPart, Deflected or Deleted event) to the first frame p1 has the rope drawn; "taut from
// the lip down the face" is the rope p1 draws (agh_ropeDrawn): from the lip straight down to the
// ground ("hangs" in tests/_lib/acceptance_m01.sqf). SPK-03 left this target's lips catching on
// most landings, not all, an answer that waits on the user (docs/milestones/m01.md); the check
// throws at a lip its own oracle finds and holds the story's promise there.

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
["p1", { call ((call skd_lib_acceptance_m01) get "kit"); call ((call skd_lib_acceptance_m01) get "watchDrawn") }] call skd_fnc_on;

// From a hand above the roof, so the hook comes down onto it and does not skim over its parapet.
private _r = ["agh_hook_short", "Land_i_Shop_01_V1_F", 270, true, 0.5] call (_acc get "catchAt");
_r params ["_anchor", "_shot", "_lip", "_obj", "_dec"];
["the throw", [_shot, _lip, _dec]] call skd_fnc_evidence;

["the hook catches on the roof's lip", {
    params ["_dec", "_anchor", "_shot", "_obj", "_lip"];
    // The game names no object a hook hits on some buildings, so the touch is judged by where it is.
    [((_shot select 1) select 2) distance _lip, "<", 1, "the hook touches the roof by its lip, where it was aimed"] call skd_fnc_expect;
    [_dec select [1, 3], "==", ["agh_hook_short", "catch", ""], "the server decides a catch"] call skd_fnc_expect;
    [isNull _anchor, "==", false, "a rope is up"] call skd_fnc_expect;
}, [_dec, _anchor, _shot, _obj, _lip]] call skd_fnc_step;

["within one second of the touch p1 has the rope drawn", {
    params ["_anchor", "_shot"];
    ["p1", { (acc_m01_drawn findIf { (_x select 0) isEqualTo (_this select 0) }) >= 0 }, "p1 draws the rope", 5, [_anchor]] call skd_fnc_waitUntil;
    private _at = ["p1", { (acc_m01_drawn select (acc_m01_drawn findIf { (_x select 0) isEqualTo (_this select 0) })) select 1 }, [_anchor]] call skd_fnc_on;
    private _took = _at - ((_shot select 1) select 0);
    ["s from the hook's touch to the rope drawn on p1", _took] call skd_fnc_evidence;
    [_took, "<", 1, "the rope hangs within one second of the hook touching (US-001 criterion 1, FB-01)"] call skd_fnc_expect;
}, [_anchor, _shot]] call skd_fnc_step;

["the rope hangs taut from the lip down the face to the ground", {
    params ["_anchor", "_lip"];
    ["p1", { [_this select 0, _this select 1] call ((call skd_lib_acceptance_m01) get "hangs") }, "==", [], "p1 draws the rope from the lip straight down the face (ROPE-01)", 5, [_anchor, _lip]] call skd_fnc_expectOn;
}, [_anchor, _lip]] call skd_fnc_step;
