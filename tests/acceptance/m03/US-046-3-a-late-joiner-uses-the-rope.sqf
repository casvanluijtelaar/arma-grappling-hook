// @check US-046-3 A player who joined in progress on a dedicated server is offered get on and retrieve at a rope, and on it every key and climb over at the top work
// @tags acceptance acceptance-m03 US-046 CTL-03 PLAT-01
// @setups dedicated-late-cba dedicated-late-cba-ace
// @timeout 300
//
// US-046 criterion 3 and CTL-03 "after joining in progress"; waits on DEF-07 for a machine that
// runs a late joiner. p1 puts the long rope up and goes off to the side. p2 joins in progress,
// draws the rope within 1 m of the server's, and at the rope's foot is offered "Get on rope" and
// "Retrieve rope"; it gets on from the menu; climb up held 6 s, climb down held 1 s, slide held
// 0.3 s, move right held 2 s each move it as on a rope (CLIMBING_UP, CLIMBING_DOWN, SLIDING,
// MOVING_SIDEWAYS and the feet that way); let go's key drops it; then from the top it gets on and
// climb over's key brings it standing onto the top. p2 then retrieves the rope from the top.

private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
["p1", [104, 119, getTerrainHeightASL [104, 119]], 0] call skd_fnc_place;
if !("p2" in (call skd_fnc_machines)) then { ["p2"] call skd_fnc_join };
private _unit = ["p2"] call skd_fnc_player;
["p2", { !(((_this select 0) getVariable ["agh_ropeDrawn", []]) isEqualTo []) }, "p2 draws the rope", 30, [_anchor]] call skd_fnc_waitUntil;
private _seen = [_anchor, ["p2"]] call (_m3 get "seenAlike");
["[machine, drawn apart from the server's rope m, holder]", _seen] call skd_fnc_evidence;
[(_seen select 0) select 1, "<", 1, "p2 draws the rope within 1 m of the server's"] call skd_fnc_expect;

// (body) p2 holds _key _secs s: [states, feet before, feet after].
private _hold = {
    params ["_key", "_secs"];
    ["p2", { acc_m03_p2log = []; acc_m03_p2Eh = addMissionEventHandler ["EachFrame", { acc_m03_p2log pushBack [player getVariable ["agh_climbState", "OFF"], getPosASL player] }]; true }] call skd_fnc_on;
    private _t0 = ["p2", { diag_tickTime }] call skd_fnc_on;
    ["p2", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
    ["p2", { diag_tickTime > (_this select 0) + (_this select 1) }, format ["%1 is held", _key], _secs + 15, [_t0, _secs]] call skd_fnc_waitUntil;
    ["p2", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
    ["p2", {
        removeMissionEventHandler ["EachFrame", acc_m03_p2Eh];
        private _s = []; { _s pushBackUnique (_x select 0) } forEach acc_m03_p2log;
        [_s, (acc_m03_p2log select 0) select 1, (acc_m03_p2log select (count acc_m03_p2log - 1)) select 1]
    }] call skd_fnc_on
};

["the late joiner at and on the rope", {
    params ["_unit", "_top", "_anchor", "_hold", "_m3"];
    private _f = _m3 get "FOOT";
    ["p2", [_f select 0, _f select 1, getTerrainHeightASL _f], 0] call skd_fnc_place;
    { ["p2", { [_this select 0] call ((call skd_lib_acceptance_m00) get "offered") }, format ["%1 is offered to p2 at the foot", _x], 10, [_x]] call skd_fnc_waitUntil } forEach ["Get on rope", "Retrieve rope"];
    ["p2"] call (_m3 get "getOnFoot");
    private _r = [];
    {
        _x params ["_key", "_secs", "_state", "_axis", "_sign"];
        private _h = [_key, _secs] call _hold;
        _r pushBack [_key, _h];
        [_state in (_h select 0), "==", true, format ["%1 puts p2 %2", _key, _state]] call skd_fnc_expect;
        [_sign * (((_h select 2) select _axis) - ((_h select 1) select _axis)), ">", 0.2, format ["%1 moves p2 that way", _key]] call skd_fnc_expect;
    } forEach [["agh_climbUp", 6, "CLIMBING_UP", 2, 1], ["agh_climbDown", 1, "CLIMBING_DOWN", 2, -1], ["agh_slide", 0.3, "SLIDING", 2, -1], ["agh_moveRight", 2, "MOVING_SIDEWAYS", 0, 1]];
    ["each key's [states, feet before, after]", _r] call skd_fnc_evidence;
    ["p2", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    ["p2", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "the let go key drops p2", 3] call skd_fnc_expectOn;
    ["p2", { call ((call skd_lib_acceptance_m00) get "landed") }, "p2 lands", 15] call skd_fnc_waitUntil;
    ["p2", { call ((call skd_lib_acceptance_m00) get "heal") }] call skd_fnc_on;
    ["p2", [100, 125.6, _top], 180] call skd_fnc_place;
    ["p2", _unit, "Get on rope", 10] call skd_fnc_useAction;
    ["p2", { player getVariable ["agh_climbState", "OFF"] }, "==", "AT_TOP", "p2 holds the rope at its top", 10] call skd_fnc_expectOn;
    ["p2", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    ["p2", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" && { ((getPosASL player) select 2) > (_this select 0) - 0.5 } }, "p2 climbs over onto the top", 20, [_top]] call skd_fnc_waitUntil;
    ["p2", { call ((call skd_lib_acceptance_m00) get "kit"); player removeItems "agh_placed_long"; true }] call skd_fnc_on;
    ["p2", [100, 125.6, _top], 180] call skd_fnc_place;
    ["p2", _unit, "Retrieve rope", 10] call skd_fnc_useAction;
    ["server", { allMissionObjects "agh_anchor" }, "==", [], "p2 takes the rope down", 10] call skd_fnc_expectOn;
}, [_unit, _top, _anchor, _hold, _m3]] call skd_fnc_step;
