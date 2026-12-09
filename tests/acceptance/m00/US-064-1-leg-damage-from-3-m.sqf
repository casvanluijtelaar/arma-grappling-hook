// @check US-064-1 Letting go 3 m or more above the ground deals the game's leg damage for a fall from that height
// @tags acceptance acceptance-m00 US-064 CLB-02
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240
//
// p1 lets go with the key 3 m, 5 m and 9 m up, each after climbing up from the rope's foot,
// and each time takes leg damage, the same on every hit point as the game's own fall from the
// same point (tests/acceptance/docs/m00-suite.md, "Reading a fall's damage").

private _acc = call skd_lib_acceptance_m00;
call (_acc get "cleanup");
private _top = call (_acc get "scene");
private _anchor = [_top] call (_acc get "putUp");

{
    [format ["%1 m up", _x], {
        params ["_acc", "_h"];
        call (_acc get "getOnBelow");
        [_h] call (_acc get "climbTo");
        ([] call (_acc get "fallPair")) params ["_from", "_a", "_b"];
        [format ["%1 m: let go from", _h], _from] call skd_fnc_evidence;
        [format ["%1 m: the let go's hits", _h], _a] call skd_fnc_evidence;
        [format ["%1 m: the game's fall's hits", _h], _b] call skd_fnc_evidence;
        private _legs = (_a select { (_x select 0) isEqualTo "hitlegs" }) apply { _x select 1 };
        [_legs isEqualTo [], "==", false, format ["the let go %1 m up deals leg damage", _h]] call skd_fnc_expect;
        [[_a, _b] call (_acc get "compareHits"), "==", [], format ["the let go %1 m up deals what the game's own fall from there deals", _h]] call skd_fnc_expect;
    }, [_acc, _x]] call skd_fnc_step;
} forEach [3, 5, 9];

call (_acc get "takeDown");
