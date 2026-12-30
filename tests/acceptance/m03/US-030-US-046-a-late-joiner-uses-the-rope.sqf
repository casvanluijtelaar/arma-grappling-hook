// @check US-030 US-046 A player who joins a mission in progress finds each rope as the others have it, with its climber on it, and a missed hook where it lies with its loose rope, and every rope action and key works for them
// @tags acceptance acceptance-m03 US-030 US-046 MP-03 MP-01 CTL-03 PLAT-01
// @setups dedicated-late-cba
// @timeout 300
//
// Before p2 joins p1 puts a rope up from a top, throws a hook onto open ground, whose rope is laid from where
// it lies, and leaves a missed hook: a landing the server refuses, reported by p1's machine as a modified client
// would (US-061), where the thrown hook touches but at a speed no hook has. p1 is on the first rope as p2 joins. Then p2 plays every action and key on it.

private _m3 = call skd_lib_acceptance_m03;
private _m14 = call skd_lib_acceptance_m14;
[["agh_hook_short"]] call (_m14 get "begin");
(call (_m3 get "rope")) params ["_top", "_anchor"];

["a thrown hook's rope and a missed hook lie there", {
    private _m1 = call skd_lib_acceptance_m01;
    private _m14 = call skd_lib_acceptance_m14;
    private _g = getTerrainHeightASL [130, 100];
    ["p1", [130, 100, _g], 180] call skd_fnc_place;
    private _r = ["agh_hook_short", [130, 90, _g]] call (_m14 get "thrown");
    [(_r select 1) select 2, "==", "rest", "the hook on open ground leaves its rope there"] call skd_fnc_expect;
    ["p1", { acc_m01_forgeArgs = _this; true }, [[136, 92, _g]]] call skd_fnc_on;
    ["p1", "agh_hook_short", [136, 92, _g], "params ['_p', '_o']; acc_m01_shot set ['forged', [['agh_hook_short', _o, acc_m01_forgeArgs select 0, [0, 0, 1], objNull, [30, 0, -1]]] call ((call skd_lib_acceptance_m01) get 'forge')]"] call (_m1 get "throw");
    ["server", { private _h = allMissionObjects "agh_hook_holder"; count _h == 1 && { vectorMagnitude velocity (_h select 0) < 0.05 } }, "==", true, "one missed hook lies there", 20] call skd_fnc_expectOn;
}] call skd_fnc_step;

[] call (_m3 get "getOnFoot");
if !("p2" in (call skd_fnc_machines)) then { ["p2"] call skd_fnc_join };
private _unit = ["p2"] call skd_fnc_player;

["p2 finds it all as the others have it", {
    params ["_anchor", "_m3"];
    ["p2", { count (allMissionObjects "agh_anchor") == 2 && { (allMissionObjects "agh_anchor") findIf { (_x getVariable ["agh_ropeDrawn", []]) isEqualTo [] } < 0 } }, "p2 draws both ropes", 30] call skd_fnc_waitUntil;
    private _all = ["server", { allMissionObjects "agh_anchor" }] call skd_fnc_on;
    {
        private _was = ["server", { _this call ((call skd_lib_acceptance_m14) get "read") }, [_x]] call skd_fnc_on;
        ["p2", { params ["_a", "_was"]; private _m = call skd_lib_acceptance_m14; [[_a] call (_m get "read"), _was] call (_m get "alike") }, "==", true, format ["p2 has the rope's corners, parts, spare length and climber as the server has them, %1", _was], 5, [_x, _was]] call skd_fnc_expectOn;
        [(([_x, ["p2"]] call (_m3 get "seenAlike")) select 0) select 1, "<", 1, "p2 draws it within 1 m of the server's"] call skd_fnc_expect;
    } forEach _all;
    ["p2", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", ["p1"] call skd_fnc_player, "p2 sees p1 on the first rope", 5, [_anchor]] call skd_fnc_expectOn;
    private _at = ["server", { getPosASL ((allMissionObjects "agh_hook_holder") select 0) }] call skd_fnc_on;
    {
        [format ["the missed hook on %1: [each holder's place], [each loose end's place, its ropes, what they join]", _x], [_x, {
            [(allMissionObjects "agh_hook_holder") apply { getPosASL _x }, (allMissionObjects "agh_loose_end") apply { [getPosASL _x, count (ropes _x), (ropes _x) apply { ropeEndPosition _x }, isObjectHidden _x] }]
        }] call skd_fnc_on] call skd_fnc_evidence;
    } forEach ["server", "p1", "p2"];
    ["p2", {
        private _h = allMissionObjects "agh_hook_holder";
        count _h == 1 && { ((getPosASL (_h select 0)) distance (_this select 0)) < 0.3 } && { ((allMissionObjects "agh_loose_end") findIf { (ropes _x) isNotEqualTo [] }) >= 0 }
    }, "==", true, "the missed hook lies where it lies for the server, with its loose rope", 10, [_at]] call skd_fnc_expectOn;
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    ["p1", [104, 119, getTerrainHeightASL [104, 119]], 0] call skd_fnc_place;
}, [_anchor, _m3]] call skd_fnc_step;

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
    ["p2", { call ((call skd_lib_acceptance_m00) get "kit"); player removeMagazines "agh_hook_long"; true }] call skd_fnc_on;
    ["p2", [100, 125.6, _top], 180] call skd_fnc_place;
    ["p2", _unit, "Retrieve rope", 10] call skd_fnc_useAction;
    ["server", { isNull (_this select 0) }, "==", true, "p2 takes the rope down", 10, [_anchor]] call skd_fnc_expectOn;
}, [_unit, _top, _anchor, _hold, _m3]] call skd_fnc_step;
