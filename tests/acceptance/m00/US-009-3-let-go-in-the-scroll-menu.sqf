// @check US-009-3 On a rope, "Let go of the rope" is in the scroll menu and drops the player as the key does; off a rope it is not offered
// @tags acceptance acceptance-m00 US-009 CTL-02 CLB-02
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// "Let go of the rope" is not offered off a rope: with no rope up, standing at the foot of a
// free rope and after letting go. On the rope, at its top and holding 5 m up, it is offered, and
// choosing it drops p1 as the key does: off the rope and falling within 0.5 s, the rope freed on
// every machine, and the fall's damage the game's own from that point, as US-009-2 holds the key.

private _acc = call skd_lib_acceptance_m00;
private _players = (call skd_fnc_machines) select { (_x select [0, 1]) isEqualTo "p" };
// [title, offered, description]: p1 reads the action offered, or not, within 3 s, since the
// menu works out the rope in reach a few times a second (docs/placed-rope.md).
private _offered = {
    params ["_title", "_want", "_what"];
    ["p1", { [_this select 0] call ((call skd_lib_acceptance_m00) get "offered") }, "==", _want, _what, 3, [_title]] call skd_fnc_expectOn;
};

call (_acc get "cleanup");
private _top = call (_acc get "scene");

["off a rope, with no rope up, let go is not offered", {
    params ["_offered"];
    ["Let go of the rope", false, "Let go of the rope is not offered with no rope up"] call _offered;
}, [_offered]] call skd_fnc_step;

private _anchor = [_top] call (_acc get "putUp");

["off a rope, at the foot of a free rope, let go is not offered", {
    params ["_offered"];
    ["p1", [100, 123.5, getTerrainHeightASL [100, 123.5]], 0] call skd_fnc_place;
    ["Get on rope", true, "Get on rope is offered at the rope's foot"] call _offered;
    ["Let go of the rope", false, "Let go of the rope is not offered off the rope"] call _offered;
}, [_offered]] call skd_fnc_step;

["at the rope's top, let go is offered and drops p1", {
    params ["_acc", "_top", "_anchor", "_players", "_offered"];
    [_top] call (_acc get "getOnTop");
    ["Let go of the rope", true, "Let go of the rope is offered at the rope's top"] call _offered;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStart") }] call skd_fnc_on;
    ["menu", _anchor, _players] call (_acc get "letGoAtOnce");
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStop") }] call skd_fnc_on;
    ["Let go of the rope", false, "Let go of the rope is not offered once p1 let go"] call _offered;
}, [_acc, _top, _anchor, _players, _offered]] call skd_fnc_step;

["5 m up, let go from the menu deals the game's fall damage", {
    params ["_acc", "_offered"];
    call (_acc get "getOnBelow");
    [5] call (_acc get "climbTo");
    ["Let go of the rope", true, "Let go of the rope is offered holding the rope 5 m up"] call _offered;
    (["menu"] call (_acc get "fallPair")) params ["_from", "_a", "_b"];
    ["let go from", _from] call skd_fnc_evidence;
    ["the let go's hits", _a] call skd_fnc_evidence;
    ["the game's fall's hits", _b] call skd_fnc_evidence;
    [_a isEqualTo [], "==", false, "the let go from the menu 5 m up deals damage"] call skd_fnc_expect;
    [[_a, _b] call (_acc get "compareHits"), "==", [], "the let go from the menu 5 m up deals what the game's own fall from there deals"] call skd_fnc_expect;
    ["Let go of the rope", false, "Let go of the rope is not offered on the ground"] call _offered;
}, [_acc, _offered]] call skd_fnc_step;

call (_acc get "takeDown");
