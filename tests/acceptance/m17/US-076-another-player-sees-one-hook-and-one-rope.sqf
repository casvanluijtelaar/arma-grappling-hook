// @check US-076 On a dedicated server p2 sees each hook p1 throws and fires fly with one rope joined to it, then one hook and the laid rope in their place, alike for both; and one throw made five times catches five times
// @tags acceptance acceptance-m17 US-076 ROPE-11 FB-01 MP-01 M06-001 M06-002 M06-015
// @setups dedicated-two-cba
// @timeout 300
//
// US-076 criterion 4 and spec/04-functional-requirements.md, section 1, "The loose rope as a check reads it".
// p2 stands 20 m off and is read in every frame it draws (M17's "looseWatch" and "catchWatch"). The five throws are at a
// block's top 0.19 m behind its lip, the place where chance once decided on a dedicated server (M06-002).

private _m14 = call skd_lib_acceptance_m14;
[["agh_gunhook_short"], ["agh_gun"]] call (_m14 get "begin");
private _g = getTerrainHeightASL [100, 118];
[100, 130, _g] call (_m14 get "block");
["p2", [118, 108], 315] call ((call skd_lib_acceptance_m17) get "putAt");
[{
    if (!isNil "acc_m17_lwEh") then { removeMissionEventHandler ["Draw3D", acc_m17_lwEh]; acc_m17_lwEh = nil };
    if (!isNil "acc_m17_catchEh") then { removeMissionEventHandler ["Draw3D", acc_m17_catchEh]; acc_m17_catchEh = nil };
}, [], "p2"] call skd_fnc_cleanup;

{
    [_x select 0, {
        params ["_what", "_item", "_aim", "_stand", "_decision"];
        private _m14 = call skd_lib_acceptance_m14;
        private _m17 = call skd_lib_acceptance_m17;
        private _block = objNull;
        if (_stand isEqualTo []) then { _block = (["p1", _aim, 180, 6, 1.5] call ((call skd_lib_acceptance_m01) get "stand")) select 1 } else { [_stand] call (_m17 get "standAt") };
        if (_item isEqualTo "agh_gunhook_short") then { call (_m17 get "load") };
        private _seen = count (["server", "agh_decided"] call skd_fnc_events);
        private _before = call (_m14 get "ropes");
        ["p2", { [25] call ((call skd_lib_acceptance_m17) get "looseWatch"); [_this select 0, 25] call ((call skd_lib_acceptance_m17) get "catchWatch") }, [_aim]] call skd_fnc_on;
        if (_item isEqualTo "agh_gunhook_short") then { [_aim] call (_m17 get "fire") } else { [_item, _aim] call (_m14 get "thrown") };
        private _dec = [_seen, 25] call ((call skd_lib_acceptance_m01) get "decided");
        [_dec select 2, "==", _decision, format ["%1: the server decides %2", _what, _decision]] call skd_fnc_expect;
        private _a = [_before] call (_m14 get "newRope");
        ["p2", { ((_this select 0) getVariable ["agh_ropeDrawn", []]) isNotEqualTo [] }, "p2 draws the laid rope", 10, [_a]] call skd_fnc_waitUntil;
        [2, "p2"] call ((call skd_lib_acceptance_m03) get "pass");
        private _f = ["p2", { call ((call skd_lib_acceptance_m17) get "looseRead") }] call skd_fnc_on;
        private _c = ["p2", { call ((call skd_lib_acceptance_m17) get "catchRead") }] call skd_fnc_on;
        _f = createHashMapFromArray _f;
        _c = createHashMapFromArray _c;
        ["p2's frames of the flight, and of the rope that takes its place", [["fly", "withRope", "worst", "most", "near"] apply { _f get _x }, ["not1", "bothFor", "neitherFor", "lipBefore", "hooksShown"] apply { _c get _x }]] call skd_fnc_evidence;
        [_f get "fly", ">", 0, format ["%1: p2 sees the hook fly", _what]] call skd_fnc_expect;
        [_f get "withRope", "==", _f get "fly", format ["%1: with a rope in every frame", _what]] call skd_fnc_expect;
        [_f get "worst", "<=", 0.3, format ["%1: joined to it", _what]] call skd_fnc_expect;
        [_f get "most", "<=", 1, format ["%1: one rope, never two", _what]] call skd_fnc_expect;
        [_c get "not1", "==", 0, format ["%1: p2 sees one hook in every frame", _what]] call skd_fnc_expect;
        [_c get "bothFor", "<=", 0.1, format ["%1: never two ropes for more than 0.1 s", _what]] call skd_fnc_expect;
        [_c get "neitherFor", "<=", 0.1, format ["%1: never no rope for more than 0.1 s", _what]] call skd_fnc_expect;
        private _alike = [_a, ["p1", "p2"]] call ((call skd_lib_acceptance_m03) get "seenAlike");
        ["[machine, m from the server's rope, holder]", _alike] call skd_fnc_evidence;
        { [_x select 1, "<", 1, format ["%1: %2 draws the rope where the server has it", _what, _x select 0]] call skd_fnc_expect } forEach _alike;
        if (!isNull _block) then { deleteVehicle _block };
        call (_m14 get "clean");
    }, _x] call skd_fnc_step;
} forEach [
    ["a throw at a roof's edge", "agh_hook_short", [100, 125.05, _g + 8.9], [], "catch"],
    ["a shot at a roof's edge", "agh_gunhook_short", [100, 124.75, _g + 8.7], [100, 114, _g], "catch"],
    ["a throw at open ground", "agh_hook_short", [100, 85, _g], [100, 100, _g], "rest"]
];

["the same throw five times", {
    params ["_aim"];
    private _m14 = call skd_lib_acceptance_m14;
    private _block = (["p1", _aim, 180, 6, 1.5] call ((call skd_lib_acceptance_m01) get "stand")) select 1;
    private _out = [];
    for "_i" from 1 to 5 do {
        _out pushBack (((["agh_hook_short", _aim] call (_m14 get "thrown")) select 1) select 2);
        call (_m14 get "clean");
    };
    if (!isNull _block) then { deleteVehicle _block };
    [_out, "==", ["catch", "catch", "catch", "catch", "catch"], "each of the five catches"] call skd_fnc_expect;
}, [[100, 124.94, _g + 9]]] call skd_fnc_step;
