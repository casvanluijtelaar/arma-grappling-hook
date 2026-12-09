// @check US-064-2 Letting go 15 m up does what the game's own fall from 15 m does, no more and no less
// @tags acceptance acceptance-m00 US-064 CLB-02
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120
//
// p1 gets on at the rope's top, climbs down to 15 m and lets go with the key. The damage the
// engine hands p1, hit point by hit point, is the game's own fall's from the same point; with
// ACE, ACE's medical takes the same calls. Whether such a fall kills is the game's (CLB-02),
// so the check reads the damage and keeps p1 alive (tests/acceptance/docs/m00-suite.md).

private _acc = call skd_lib_acceptance_m00;
call (_acc get "cleanup");
private _top = call (_acc get "scene");
private _anchor = [_top] call (_acc get "putUp");

["15 m up", {
    params ["_acc", "_top"];
    [_top] call (_acc get "getOnTop");
    [15] call (_acc get "climbTo");
    ([] call (_acc get "fallPair")) params ["_from", "_a", "_b"];
    ["let go from", _from] call skd_fnc_evidence;
    ["the let go's hits", _a] call skd_fnc_evidence;
    ["the game's fall's hits", _b] call skd_fnc_evidence;
    [_from, ">=", 14.9, "p1 let go 15 m up"] call skd_fnc_expect;
    [_a isEqualTo [], "==", false, "the let go 15 m up deals damage"] call skd_fnc_expect;
    [[_a, _b] call (_acc get "compareHits"), "==", [], "the let go 15 m up deals what the game's own fall from there deals"] call skd_fnc_expect;
}, [_acc, _top]] call skd_fnc_step;

call (_acc get "takeDown");
