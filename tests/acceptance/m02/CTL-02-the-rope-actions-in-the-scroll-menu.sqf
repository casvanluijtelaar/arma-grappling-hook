// @check CTL-02 On a rope the scroll menu offers slide, climb up, climb down, move left, move right, push off and climb over while each can apply, and each does what its key does
// @tags acceptance acceptance-m02 CTL-02 CLB-11 CLB-12 CLB-15 US-007
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240
//
// CTL-02 for the actions M02 adds. p1 hangs on M00's plain face, halfway down: the menu offers
// let go, climb up, climb down, slide, move left, move right and push off, and not climb over
// (no top within the reach to step off of a plain face). "Climb up the rope" moves p1 1 m up,
// within 0.15 m, at the climb-up speed, and holds; "Climb down the rope" 1 m down. "Move right
// along the wall" walks p1 east, 1 m within 0.2 m, then lets it swing back to rest under the top;
// "Move left along the wall" the same to the west. "Push off the wall" pushes off at once: within
// 0.5 s p1 is PUSHING_OFF, and it swings out at least 0.5 m and comes back. "Slide down the rope"
// slides p1 down until a key of CTL-01 is pressed: pressed after 1 s, climb up stops the slide.
// At the top, AT_TOP, the menu offers climb over and not move left, move right or push off
// (CLB-11, CLB-12: they do nothing there); "Climb over" climbs over at once, CLIMBING_OVER within
// 0.5 s, and p1 ends crouched on the top. Off the rope none of the rope actions is offered.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];
private _unit = ["p1"] call skd_fnc_player;
private _all = ["Let go of the rope", "Climb up the rope", "Climb down the rope", "Slide down the rope", "Move left along the wall", "Move right along the wall", "Push off the wall", "Climb over"];
private _offered = {
    ["p1", { (_this select 0) select { [_x] call ((call skd_lib_acceptance_m02) get "offered") } }, [_this]] call skd_fnc_on
};

["at the top: climb over offered, the wall actions not", {
    params ["_all", "_offered"];
    private _o = _all call _offered;
    ["offered at the top", _o] call skd_fnc_evidence;
    [_o arrayIntersect ["Move left along the wall", "Move right along the wall", "Push off the wall"], "==", [], "move left, move right and push off are not offered at the top"] call skd_fnc_expect;
    [["Let go of the rope", "Climb over"] - _o, "==", [], "let go and climb over are offered at the top"] call skd_fnc_expect;
}, [_all, _offered]] call skd_fnc_step;

["halfway down: the actions of a climber on a face", {
    params ["_top", "_all", "_offered"];
    [_top - 9] call ((call skd_lib_acceptance_m02) get "holdAt");
    private _o = _all call _offered;
    ["offered halfway down a plain face", _o] call skd_fnc_evidence;
    [_o, "==", _all - ["Climb over"], "let go, climb up, climb down, slide, move left, move right and push off, and not climb over"] call skd_fnc_expect;
}, [_top, _all, _offered]] call skd_fnc_step;

{
    _x params ["_title", "_dz", "_state"];
    [format ["%1 moves p1 1 m", _title], {
        params ["_title", "_dz", "_state", "_unit"];
        private _z = ["p1", { call ((call skd_lib_acceptance_m02) get "log"); (getPosASL player) select 2 }] call skd_fnc_on;
        ["p1", _unit, _title, 5] call skd_fnc_useAction;
        ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", _state, format ["%1 puts p1 %2", _title, _state], 2] call skd_fnc_expectOn;
        ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "HOLDING" }, "p1 holds after the move", 15] call skd_fnc_waitUntil;
        ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 10] call skd_fnc_waitUntil;
        private _moved = (["p1", { (getPosASL player) select 2 }] call skd_fnc_on) - _z;
        [format ["%1: height moved, m", _title], _moved] call skd_fnc_evidence;
        [abs (_moved - _dz), "<=", 0.15, format ["%1 moves p1 1 m", _title]] call skd_fnc_expect;
    }, [_title, _dz, _state, _unit]] call skd_fnc_step;
} forEach [["Climb up the rope", 1, "CLIMBING_UP"], ["Climb down the rope", -1, "CLIMBING_DOWN"]];

{
    _x params ["_title", "_sign"];
    [format ["%1 walks p1 1 m and lets it swing back", _title], {
        params ["_title", "_sign", "_unit", "_anchor"];
        private _x0 = ["p1", { call ((call skd_lib_acceptance_m02) get "log"); (getPosASL player) select 0 }] call skd_fnc_on;
        private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", _unit, _title, 5] call skd_fnc_useAction;
        ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "MOVING_SIDEWAYS", format ["%1 puts p1 MOVING_SIDEWAYS", _title], 2] call skd_fnc_expectOn;
        ["p1", { diag_tickTime > (_this select 0) + 2 && { call ((call skd_lib_acceptance_m02) get "still") } }, "p1 comes to rest after the swing back", 30, [_t0]] call skd_fnc_waitUntil;
        private _r = ["p1", {
            params ["_t0", "_x0", "_sign"];
            private _rows = [_t0] call ((call skd_lib_acceptance_m02) get "since");
            private _side = _rows apply { (((_x select 2) select 0) - _x0) * _sign };
            private _walk = _rows select { (_x select 1) isEqualTo "MOVING_SIDEWAYS" };
            [selectMax _side, if (count _walk > 0) then { ((((_walk select (count _walk - 1)) select 2) select 0) - _x0) * _sign } else { 0 }, ((getPosASL player) select 0) - ((getPosASL (_this select 3)) select 0)]
        }, [_t0, _x0, _sign, _anchor]] call skd_fnc_on;
        [format ["%1: [farthest that way, where the walk ended, side at rest from the anchor], m", _title], _r] call skd_fnc_evidence;
        [abs ((_r select 1) - 1), "<=", 0.2, format ["%1 walks p1 1 m that way", _title]] call skd_fnc_expect;
        [abs (_r select 2), "<", 0.1, "then p1 swings back and rests under the top"] call skd_fnc_expect;
    }, [_title, _sign, _unit, _anchor]] call skd_fnc_step;
} forEach [["Move right along the wall", 1], ["Move left along the wall", -1]];

["Push off the wall pushes off at once", {
    params ["_unit"];
    private _t0 = ["p1", { call ((call skd_lib_acceptance_m02) get "log"); diag_tickTime }] call skd_fnc_on;
    ["p1", _unit, "Push off the wall", 5] call skd_fnc_useAction;
    private _t1 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "PUSHING_OFF" || { (acc_m02_log findIf { (_x select 1) isEqualTo "PUSHING_OFF" }) >= 0 } }, "p1 pushes off", 2] call skd_fnc_waitUntil;
    ["p1", { diag_tickTime > (_this select 0) + 6 }, "the swing ends", 10, [_t1]] call skd_fnc_waitUntil;
    private _r = ["p1", {
        params ["_t0"];
        private _rows = [_t0] call ((call skd_lib_acceptance_m02) get "since");
        private _i = _rows findIf { (_x select 1) isEqualTo "PUSHING_OFF" };
        [if (_i < 0) then { -1 } else { ((_rows select _i) select 0) }, [_t0] call ((call skd_lib_acceptance_m02) get "swing")]
    }, [_t0]] call skd_fnc_on;
    ["the push off: first PUSHING_OFF tick, the action used at tick; the swing", [_r, _t1]] call skd_fnc_evidence;
    [((_r select 0) - _t1) max 0, "<=", 0.5, "p1 pushes off within 0.5 s of the choice"] call skd_fnc_expect;
    [((_r select 1) select 1), ">=", 0.5, "p1 swings out at least 0.5 m"] call skd_fnc_expect;
    [((_r select 1) select 3), ">=", 0, "p1 comes back onto the wall"] call skd_fnc_expect;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
}, [_unit]] call skd_fnc_step;

["Slide down the rope slides until a key is pressed", {
    params ["_unit"];
    private _z = ["p1", { (getPosASL player) select 2 }] call skd_fnc_on;
    ["p1", _unit, "Slide down the rope", 5] call skd_fnc_useAction;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "SLIDING", "the slide action slides", 2] call skd_fnc_expectOn;
    ["p1", { ((getPosASL player) select 2) < (_this select 0) - 2 }, "p1 slides 2 m with no key held", 5, [_z]] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "CLIMBING_UP", "climb up pressed stops the slide", 2] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "HOLDING", "p1 holds", 2] call skd_fnc_expectOn;
    ["p1", { [player getVariable ["agh_climbState", "OFF"], ((getPosASL player) select 2) > getTerrainHeightASL [100, 122] + 0.5] }, "==", ["HOLDING", true], "p1 holds above the ground", 2] call skd_fnc_expectOn;
}, [_unit]] call skd_fnc_step;

["Climb over at the top climbs over at once", {
    params ["_unit", "_top", "_all", "_offered"];
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "AT_TOP", "p1 climbs to the top", 90] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    private _t0 = ["p1", { call ((call skd_lib_acceptance_m02) get "log"); diag_tickTime }] call skd_fnc_on;
    ["p1", _unit, "Climb over", 5] call skd_fnc_useAction;
    private _t1 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { (acc_m02_log findIf { (_x select 1) isEqualTo "CLIMBING_OVER" }) >= 0 }, "p1 climbs over", 3] call skd_fnc_waitUntil;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 is over", 10] call skd_fnc_expectOn;
    private _r = ["p1", {
        private _i = acc_m02_log findIf { (_x select 1) isEqualTo "CLIMBING_OVER" };
        [(acc_m02_log select _i) select 0, stance player, (getPosASL player) select 2]
    }] call skd_fnc_on;
    ["climb over: first CLIMBING_OVER tick, stance, feet ASL; the action used at tick", [_r, _t1]] call skd_fnc_evidence;
    [((_r select 0) - _t1) max 0, "<=", 0.5, "p1 climbs over within 0.5 s of the choice"] call skd_fnc_expect;
    [_r select 1, "==", "CROUCH", "p1 ends crouched"] call skd_fnc_expect;
    [abs ((_r select 2) - _top), "<", 0.3, "p1 ends on the top"] call skd_fnc_expect;
    private _o = _all call _offered;
    ["offered off the rope", _o] call skd_fnc_evidence;
    [_o, "==", [], "off the rope none of the rope actions is offered"] call skd_fnc_expect;
}, [_unit, _top, _all, _offered]] call skd_fnc_step;
