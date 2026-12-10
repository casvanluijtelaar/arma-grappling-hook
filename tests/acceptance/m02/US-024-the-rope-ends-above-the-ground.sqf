// @check US-024 Climbing down or sliding stops at the end of a rope that ends above the ground, holding on, and only climbing up or letting go acts there
// @tags acceptance acceptance-m02 US-024 CLB-07
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 180
//
// US-024 criteria 1 and 2, CLB-07. p1 places the short hook (15 m) on the 18 m face, so the rope
// ends about 3 m above the ground (agh_bottomASL). It gets on from the top and slides with the
// key: it stops at the rope's end in AT_END, on the rope, above the ground, and holds there.
// Holding climb down, then slide, for 3 s each changes nothing: AT_END, within 0.05 m. Climb up
// takes it up the rope; climb down brings it back to AT_END; let go drops it.

private _m0 = call skd_lib_acceptance_m00;
call (_m0 get "cleanup");
private _top = call (_m0 get "scene");
[_top] call ((call skd_lib_acceptance_m02) get "cleanupTop");

["the short rope", {
    params ["_top"];
    private _unit = ["p1"] call skd_fnc_player;
    ["p1", { call ((call skd_lib_acceptance_m00) get "kit"); player removeItems "agh_placed_long"; player addItem "agh_placed_short"; "agh_placed_short" in items player }, "==", true, "p1 carries the short placed hook", 10] call skd_fnc_expectOn;
    ["p1", [100, 125.6, _top], 180] call skd_fnc_place;
    ["p1", _unit, "Place hook (15 m)", 10] call skd_fnc_useAction;
    ["server", { count (allMissionObjects "agh_anchor") == 1 && { !isNil {(allMissionObjects "agh_anchor" select 0) getVariable "agh_bottomASL"} } }, "the server has the rope up", 10] call skd_fnc_waitUntil;
}, [_top]] call skd_fnc_step;
private _anchor = ["server", { allMissionObjects "agh_anchor" select 0 }] call skd_fnc_on;
private _bottom = ["server", { (_this select 0) getVariable "agh_bottomASL" }, [_anchor]] call skd_fnc_on;
["the rope's bottom end, ASL, and the ground below it", [_bottom, getTerrainHeightASL _bottom]] call skd_fnc_evidence;
[(_bottom select 2) - getTerrainHeightASL _bottom, ">", 2, "the short rope ends above the ground"] call skd_fnc_expect;

["slide to the end and stop there", {
    params ["_top", "_bottom"];
    ["p1", { !isNil {(_this select 0) getVariable "agh_holder"} }, "p1 has the rope's state", 10, [allMissionObjects "agh_anchor" select 0]] call skd_fnc_waitUntil;
    [_top] call ((call skd_lib_acceptance_m00) get "getOnTop");
    ["p1", "Grappling hooks", "agh_slide", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "AT_END", "sliding stops at the rope's end, AT_END", 15] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_slide", "up"] call skd_fnc_pressKey;
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest at the end", 10] call skd_fnc_waitUntil;
    private _at = ["p1", { [getPosASL player, ((getPosASL player) select 2) - getTerrainHeightASL getPosASL player, isNull (player getVariable ["agh_onRope", objNull])] }] call skd_fnc_on;
    ["at the end: feet ASL, above the ground, off the rope", _at] call skd_fnc_evidence;
    [(_at select 1) > 0.5 && { !(_at select 2) }, "==", true, "p1 holds on at the end, above the ground"] call skd_fnc_expect;
    // The end holds the climber where their feet reach the rope's bottom (docs/climbing.md, "The swing", step 1).
    [abs (((_at select 0) select 2) - (_bottom select 2)), "<", 0.3, "p1 stops where its feet reach the rope's end"] call skd_fnc_expect;
}, [_top, _bottom]] call skd_fnc_step;

["climb down and slide do nothing at the end", {
    {
        private _p0 = ["p1", { getPosASL player }] call skd_fnc_on;
        ["p1", "Grappling hooks", _x, "down"] call skd_fnc_pressKey;
        private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", { diag_tickTime > (_this select 0) + 3 }, "3 s pass", 10, [_t]] call skd_fnc_waitUntil;
        private _r = ["p1", { [player getVariable ["agh_climbState", "OFF"], (getPosASL player) distance (_this select 0), selectMax (([_this select 1] call ((call skd_lib_acceptance_m02) get "since")) apply { (_x select 2) distance (_this select 0) })] }, [_p0, _t]] call skd_fnc_on;
        ["p1", "Grappling hooks", _x, "up"] call skd_fnc_pressKey;
        [format ["%1 held 3 s at the end: state, moved, most moved", _x], _r] call skd_fnc_evidence;
        [_r select 0, "==", "AT_END", format ["%1 leaves p1 AT_END", _x]] call skd_fnc_expect;
        [_r select 2, "<", 0.05, format ["%1 does not move p1 at the end", _x]] call skd_fnc_expect;
    } forEach ["agh_climbDown", "agh_slide"];
}] call skd_fnc_step;

["climb up from the end, back down, and let go", {
    private _z0 = ["p1", { (getPosASL player) select 2 }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "CLIMBING_UP", "climb up acts at the end", 3] call skd_fnc_expectOn;
    ["p1", { ((getPosASL player) select 2) > (_this select 0) + 0.5 }, "p1 climbs 0.5 m up from the end", 10, [_z0]] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    ["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "AT_END", "climbing down stops at the end again", 15] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStart") }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    ["p1", { [player getVariable ["agh_climbState", "OFF"], isNull (player getVariable ["agh_onRope", objNull])] }, "==", ["OFF", true], "let go at the end lets p1 go", 2] call skd_fnc_expectOn;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStop") }] call skd_fnc_on;
}] call skd_fnc_step;
