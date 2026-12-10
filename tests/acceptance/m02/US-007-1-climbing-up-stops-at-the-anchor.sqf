// @check US-007-1 Climbing up stops at the anchor, hanging, and p1 does not climb over by itself; there it can wait, climb down, slide or let go
// @tags acceptance acceptance-m02 US-007 CLB-06 CLB-14
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240
//
// US-007 criteria 1 and 3, CLB-06. From 3 m below the top p1 holds the climb-up key down: it
// reaches AT_TOP and stays there with the key still held for 10 s more, on the rope, hanging
// straight below the anchor (CLB-14: at AT_TOP the climber hangs still, straight below it): its
// feet within 0.1 m of the anchor along the face and still. Then from the top, each in turn:
// it waits 10 s, climbs down, comes back up, slides, comes back up, and lets go.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];

["climb up to the anchor and hold the key", {
    params ["_top", "_anchor"];
    [_top - 4.8] call ((call skd_lib_acceptance_m02) get "holdAt");
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "AT_TOP", "climbing up stops at the anchor, AT_TOP", 30] call skd_fnc_expectOn;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 10 }, "10 s pass with the key held", 20, [_t0]] call skd_fnc_waitUntil;
    private _r = ["p1", {
        params ["_t0", "_a"];
        private _rows = [_t0] call ((call skd_lib_acceptance_m02) get "since");
        private _ap = getPosASL _a;
        [
            (_rows select { (_x select 1) isNotEqualTo "AT_TOP" || { !(_x select 5) } }) apply { _x select 1 },
            selectMax (_rows apply { abs (((_x select 2) select 0) - (_ap select 0)) }),
            selectMax (_rows apply { (_x select 2) distance ((_rows select 0) select 2) }),
            (getPosASL player) vectorDiff _ap
        ]
    }, [_t0, _anchor]] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    ["at the top for 10 s: states off AT_TOP or off the rope, the most along the face from the anchor, the most it moved, feet less the anchor", _r] call skd_fnc_evidence;
    [_r select 0, "==", [], "p1 stays AT_TOP on the rope with the key held and does not climb over"] call skd_fnc_expect;
    [_r select 1, "<", 0.1, "p1 hangs straight below the anchor"] call skd_fnc_expect;
    [_r select 2, "<", 0.05, "p1 hangs still at the top"] call skd_fnc_expect;
}, [_top, _anchor]] call skd_fnc_step;

["at the top p1 can wait, climb down, slide or let go", {
    params ["_top"];
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 10 }, "p1 waits 10 s", 20, [_t0]] call skd_fnc_waitUntil;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "AT_TOP", "after waiting p1 still hangs AT_TOP", 1] call skd_fnc_expectOn;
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
    // The fall from the top is the game's own (US-064); its damage is read, not dealt, so p1
    // lives through it (M00's "recStart").
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStart") }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    ["p1", { [player getVariable ["agh_climbState", "OFF"], isNull (player getVariable ["agh_onRope", objNull])] }, "==", ["OFF", true], "let go from the top lets p1 go", 2] call skd_fnc_expectOn;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStop") }] call skd_fnc_on;
}, [_top]] call skd_fnc_step;
