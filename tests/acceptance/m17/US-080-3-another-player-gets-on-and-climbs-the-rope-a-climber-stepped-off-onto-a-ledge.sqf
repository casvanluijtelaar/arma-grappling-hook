// @check US-080-3 Another player gets on and climbs the rope a climber stepped off onto a ledge, and both draw it through the new holder's hip as the server does
// @tags acceptance acceptance-m17 US-080 CLB-16 MP-01 MP-03
// @setups dedicated-two-cba
// @timeout 300
//
// US-080's "I or anyone else can get on it again" and CLB-16's "free for anyone to get on" for
// another player (DEF-07; plan/milestones/m17.md, "What only more machines show": "that another
// player can climb a rope whose climber stepped off onto a balcony"), and MP-01 between the two.
// 1. M17's ledge (lib "ledge"): p1 climbs down the long rope on M00's face until solid ground
//    under its feet, the ledge 8 m up, takes it off the rope onto it (CLB-16). The server has the
//    rope free, its length, bottom and anchor as before (lib "ropeState").
// 2. p2 at the face's foot takes "Get on rope" from the menu, the server has p2 as the holder,
//    and p2 climbs by hand about 2 m.
// 3. p1, standing on the ledge, and p2 draw the rope within 1 m of the server's rope
//    (agh_fnc_ropePose, M03's "seenAlike") and read p2 as its holder; p1 is still off the rope.

private _m17 = call skd_lib_acceptance_m17;
([] call (_m17 get "ledge")) params ["_top", "_g", "_a", "_r", "_before"];
private _p2 = ["p2"] call skd_fnc_player;
[{
    if ((player getVariable ["agh_climbState", "OFF"]) isNotEqualTo "OFF") then { [player] call agh_fnc_letGo };
}, [], "p2"] call skd_fnc_cleanup;

["the rope stays free after p1 steps off onto the ledge", {
    params ["_a", "_before"];
    private _m17 = call skd_lib_acceptance_m17;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server has the rope free", 5, [_a]] call skd_fnc_tryWaitUntil;
    private _now = [_a] call (_m17 get "ropeState");
    ["the rope before p1 got on and now [up, holder, length, bottom, anchor]", [_before, _now]] call skd_fnc_evidence;
    [_now select 1, "==", objNull, "the server has nobody on the rope"] call skd_fnc_expect;
    [_now select 2, "==", _before select 2, "the rope's length is as before"] call skd_fnc_expect;
    [(_now select 3) distance (_before select 3), "<=", 0.1, "the rope's bottom is where it was"] call skd_fnc_expect;
    [(_now select 4) distance (_before select 4), "<=", 0.01, "the anchor is where it was"] call skd_fnc_expect;
}, [_a, _before]] call skd_fnc_step;

["p2 gets on at the foot and climbs", {
    params ["_a", "_p2"];
    ["p2", (call skd_lib_acceptance_m03) get "FOOT"] call ((call skd_lib_acceptance_m17) get "putAt");
    ["p2", _p2, "Get on rope", 10] call skd_fnc_useAction;
    ["p2", { player getVariable ["agh_climbState", "OFF"] }, "in", ["HOLDING", "AT_END"], "p2 holds the rope from its foot", 10] call skd_fnc_expectOn;
    ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", _p2, "the server has p2 as the holder", 5, [_a]] call skd_fnc_expectOn;
    private _z0 = ["p2", { (getPosASL player) select 2 }] call skd_fnc_on;
    ["p2", { [player, "up"] call agh_fnc_setClimbInput; true }] call skd_fnc_on;
    private _ok = ["p2", { ((getPosASL player) select 2) >= (_this select 0) + 2 }, "p2 climbs 2 m", 20, [_z0]] call skd_fnc_tryWaitUntil;
    ["p2", { [player, "none"] call agh_fnc_setClimbInput; true }] call skd_fnc_on;
    [_ok, "==", true, "p2 climbs 2 m up the rope p1 stepped off"] call skd_fnc_expect;
    ["p2", { player getVariable ["agh_climbState", "OFF"] }, "in", ["HOLDING", "AT_END"], "p2 holds still on the rope", 5] call skd_fnc_expectOn;
}, [_a, _p2]] call skd_fnc_step;

["p1 on the ledge and p2 on the rope draw it alike", {
    params ["_a", "_p2"];
    [1, "server"] call ((call skd_lib_acceptance_m03) get "pass");
    private _seen = [_a, ["p1", "p2"]] call ((call skd_lib_acceptance_m03) get "seenAlike");
    ["[machine, apart from the server's rope m, holder it reads]", _seen] call skd_fnc_evidence;
    {
        _x params ["_who", "_apart", "_h"];
        [_apart, "<=", 1, format ["%1 draws the rope within 1 m of the server's", _who]] call skd_fnc_expect;
        [_h, "==", _p2, format ["%1 reads p2 on the rope", _who]] call skd_fnc_expect;
    } forEach _seen;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 is still off the rope, on the ledge", 3] call skd_fnc_expectOn;
    ["p2", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server has the rope free after p2 lets go", 10, [_a]] call skd_fnc_waitUntil;
}, [_a, _p2]] call skd_fnc_step;
