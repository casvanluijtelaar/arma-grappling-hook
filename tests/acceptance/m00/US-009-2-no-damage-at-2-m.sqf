// @check US-009-2 Letting go 2 m above the ground does no damage; from higher, the game's normal fall damage
// @tags acceptance acceptance-m00 US-009 CLB-02
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120
//
// p1 climbs the rope from its foot to 2 m and lets go with the key: the engine hands p1 no
// damage at all. Then, from 6 m, the let go deals what the game's own fall from that point
// deals, hit point by hit point (CLB-02). The damage is read from the engine's HandleDamage
// calls and not dealt (tests/acceptance/docs/m00-suite.md, "Reading a fall's damage").

private _acc = call skd_lib_acceptance_m00;
call (_acc get "cleanup");
private _top = call (_acc get "scene");
private _anchor = [_top] call (_acc get "putUp");

["2 m up: no damage", {
    params ["_acc"];
    call (_acc get "getOnBelow");
    private _h = [2] call (_acc get "climbTo");
    ([] call (_acc get "fallPair")) params ["_from", "_a", "_b"];
    ["let go from", _from] call skd_fnc_evidence;
    ["the let go's hits", _a] call skd_fnc_evidence;
    ["the game's fall's hits", _b] call skd_fnc_evidence;
    [_from, "<", 2.15, "p1 let go about 2 m up"] call skd_fnc_expect;
    [_a, "==", [], "the let go 2 m up hands p1 no damage"] call skd_fnc_expect;
    ["p1", { [damage player, (getAllHitPointsDamage player) select 2 findIf { _x > 0 }] }, "==", [0, -1], "p1 is unhurt", 2] call skd_fnc_expectOn;
}, [_acc]] call skd_fnc_step;

["6 m up: the game's fall damage", {
    params ["_acc"];
    call (_acc get "getOnBelow");
    [6] call (_acc get "climbTo");
    ([] call (_acc get "fallPair")) params ["_from", "_a", "_b"];
    ["let go from", _from] call skd_fnc_evidence;
    ["the let go's hits", _a] call skd_fnc_evidence;
    ["the game's fall's hits", _b] call skd_fnc_evidence;
    [[_a, _b] call (_acc get "compareHits"), "==", [], "the let go 6 m up deals what the game's own fall from there deals"] call skd_fnc_expect;
    [_a isEqualTo [], "==", false, "the let go 6 m up deals damage"] call skd_fnc_expect;
}, [_acc]] call skd_fnc_step;

call (_acc get "takeDown");
