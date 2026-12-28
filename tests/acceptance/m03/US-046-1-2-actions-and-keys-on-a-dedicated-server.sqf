// @check US-046-1-2 At a rope get on and retrieve are offered, and on it every key and climb over at the top work, on a dedicated server as in singleplayer; the server and the headless client draw nothing and carry no action
// @tags acceptance acceptance-m03 US-046 CTL-03 CTL-02 GEN-01 PLAT-01 PLC-02
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 300
//
// US-046 criteria 1 and 2, CTL-03 "from the start", GEN-01 and PLAT-01 in singleplayer and on the
// Windows dedicated server: the same check, the same bars, in both. At the rope's foot "Get on
// rope" and "Retrieve rope" are offered; p1 gets on from the menu; climb up held 16 s rises over
// 2 m with CLIMBING_UP; climb down held 1.5 s and slide held 0.3 s each lower p1 by over 0.3 m,
// CLIMBING_DOWN and SLIDING; move right and move left held 2 s each walk p1 over 0.2 m that way,
// MOVING_SIDEWAYS; push off takes p1 over 0.5 m out; let go drops p1 (docs/climbing.md). Then p1
// gets on from the top (PLC-02) and climb over's key brings it standing onto the top. On a
// dedicated server the server and hc1 have no agh_ropeDrawn (a dedicated server and a headless
// client draw nothing, docs/placed-rope.md) and hc1 carries no action of the mod. The late joiner
// of criterion 3 has no check until M14's test round (tests/acceptance/coverage/m03.md).

private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
[[100, 125.6, _top]] call ((call skd_lib_acceptance_m02) get "cleanupAt");

["every action and key at and on the rope", {
    params ["_top", "_anchor", "_m3"];
    private _r = [_top, _anchor] call (_m3 get "everyKey");
    ["[what, held, reading] for each action and key", _r] call skd_fnc_evidence;
    { [_x select 1, "==", true, _x select 0] call skd_fnc_expect } forEach _r;
    [count _r, "==", 11, "every action and key was tried"] call skd_fnc_expect;
}, [_top, _anchor, _m3]] call skd_fnc_step;

private _watchers = call (_m3 get "watchers");
if (_watchers isNotEqualTo []) then {
    ["the server and the headless client draw nothing and carry no action", {
        params ["_anchor", "_watchers"];
        {
            private _r = [_x, {
                params ["_a"];
                private _titles = ["Place hook (15 m)", "Place hook (30 m)", "Get on rope", "Retrieve rope", "Let go of the rope"];
                private _have = if (isNull player) then { [] } else { (actionIDs player) apply { (player actionParams _x) select 0 } };
                [_a getVariable ["agh_ropeDrawn", []], _titles select { _x in _have }]
            }, [_anchor]] call skd_fnc_on;
            [format ["%1: [agh_ropeDrawn, the mod's actions]", _x], _r] call skd_fnc_evidence;
            [_r, "==", [[], []], format ["%1 draws no rope and carries no action of the mod", _x]] call skd_fnc_expect;
        } forEach _watchers;
    }, [_anchor, _watchers]] call skd_fnc_step;
};
