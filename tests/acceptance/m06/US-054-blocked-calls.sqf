// @check US-054 The whitelist names each call with its one target, and with each of the mod's calls to the server blocked in turn while p1 is on a rope, p1 stays on it in every frame, climbs over once the calls come through again, and lets go at once though the server never hears it
// @tags acceptance acceptance-m06 US-054 US-048 MP-05 MP-02 AUTH-07 CLB-10 CLB-02 M06-007
// @setups dedicated-hc-cba
// @timeout 180
//
// US-048 criterion 4, US-054 criterion 3, MP-05: "If a call is blocked anyway, the player stays as
// they are: on the rope if on it, never dropped", and docs/multiplayer.md, "Remote execution,
// whitelists and BattlEye": a climber whose climb over goes unanswered stays on the rope.
// A whitelist or BattlEye stops a call before the server runs it, so the check blocks one by having
// the server's function do nothing but count (acceptance_m06, "block"). Not driven: the game's own
// refusal of the call by a mission's CfgRemoteExec, and a kick by BattlEye, which Shakedown cannot
// set up; the user does both by hand in G7 (plan/milestones/m06.md, "Exit criteria").
// 1. agh_fnc_srvHeight and agh_fnc_srvAnim, the calls a climb makes, blocked: p1 climbs up 5 s and
//    down 2.5 s and moves over 1 m; at least one report was blocked.
// 2. agh_fnc_srvGetOn, agh_fnc_srvRetrieve, agh_fnc_srvPlace, agh_fnc_srvLanding and
//    agh_fnc_srvTaken blocked: p1, on the rope, asks to retrieve it and to place a hook.
// 3. agh_fnc_srvClimbOver blocked: at the top p1 presses climb over; the call is blocked.
// In each p1 is on the rope in every frame and the server has it as the holder. 4. With every call
// through again, p1 climbs over onto the top and is off the rope.
// 5. Back on the rope with agh_fnc_srvLeave blocked, p1 presses let go and is off it within a
//    second: PR-09 has the client release the player at once and then tell the server. 3 s later the
//    server still has p1 as the holder (MP-02), and with the calls through again p1 gets on the rope
//    it asks for.
// Before them the whitelist itself (AUTH-07, criterion 1), read from the game's config: the entries that begin
// with agh are the functions of spec/07-tech-stack.md, section 6.5, less the Zeus ones of M12, each with its one
// target, the server's calls to clients that a joining player needs with a join entry, and no command and no mode.

private _r = ["p1", {
    private _c = configFile >> "CfgRemoteExec";
    private _f = ("true" configClasses (_c >> "Functions")) select { (toLower configName _x) find "agh" == 0 };
    private _rows = _f apply { [toLower configName _x, getNumber (_x >> "allowedTargets"), getNumber (_x >> "jip")] };
    _rows sort true;
    [
        _rows,
        (_f select { isNil { missionNamespace getVariable (configName _x) } }) apply { configName _x },
        (("true" configClasses (_c >> "Commands")) apply { toLower configName _x }) select { "agh" in _x },
        [isNumber (_c >> "Functions" >> "mode"), isNumber (_c >> "Commands" >> "mode")]
    ]
}] call skd_fnc_on;
["[entries [function, allowedTargets, jip], entries with no function, the mod's commands, a mode set for [functions, commands]]", _r] call skd_fnc_evidence;

private _want = (["srvgeton", "srvlanding", "srvheight", "srvleave", "srvclimbover", "srvanim", "srvretrieve", "srvplace", "srvtaken"] apply { [format ["agh_fnc_%1", _x], 2, 0] })
    + (["clanswer", "clrelease"] apply { [format ["agh_fnc_%1", _x], 1, 0] })
    + (["clropeappeared", "clanim"] apply { [format ["agh_fnc_%1", _x], 1, 1] });
_want sort true;
[_r select 0, "==", _want, "the whitelist holds the contract's functions, each with its one target, and no other of the mod's"] call skd_fnc_expect;
[_r select 1, "==", [], "every function whitelisted is one the game has"] call skd_fnc_expect;
[_r select 2, "==", [], "the mod whitelists no command"] call skd_fnc_expect;
[_r select 3, "==", [false, false], "the mod sets no mode"] call skd_fnc_expect;

private _m6 = call skd_lib_acceptance_m06;
private _m3 = call skd_lib_acceptance_m03;
call (_m6 get "cleanup");
(call (_m3 get "rope")) params ["_top", "_anchor"];

// (body) What must hold while _what is blocked, from p1's log since _t0.
private _held = {
    params ["_what", "_r", "_anchor"];
    private _h = ["server", { [(_this select 0) getVariable ["agh_holder", objNull], acc_m06_blocked toArray false] }, [_anchor]] call skd_fnc_on;
    [format ["%1: [frames, frames off the rope, states, feet at the start, lowest, highest, last, long frames]; [the server's holder, calls blocked]", _what], [_r, _h]] call skd_fnc_evidence;
    [_r select 1, "==", 0, format ["p1 is on the rope in every frame with %1 blocked", _what]] call skd_fnc_expect;
    [_h select 0, "==", ["p1"] call skd_fnc_player, format ["the server has p1 as the holder with %1 blocked", _what]] call skd_fnc_expect;
    private _n = 0;
    { _n = _n + (_x select 1) } forEach (_h select 1);
    [_n, ">", 0, format ["a call was blocked (%1)", _what]] call skd_fnc_expect;
};

[] call (_m3 get "getOnFoot");
["the calls of a climb are blocked", {
    params ["_anchor", "_held"];
    ["server", { [["agh_fnc_srvHeight", "agh_fnc_srvAnim"]] call ((call skd_lib_acceptance_m06) get "block") }, "==", true, "the server runs neither function", 2] call skd_fnc_expectOn;
    private _r = [5, 2.5] call ((call skd_lib_acceptance_m06) get "upAndDown");
    ["the height reports and the rope states", _r, _anchor] call _held;
    [(_r select 5) - (_r select 3), ">", 1, "p1 climbs with its reports blocked"] call skd_fnc_expect;
    ["server", { call ((call skd_lib_acceptance_m06) get "giveBack") }] call skd_fnc_on;
}, [_anchor, _held]] call skd_fnc_step;

["the calls for ropes and hooks are blocked", {
    params ["_anchor", "_held"];
    ["server", { [["agh_fnc_srvGetOn", "agh_fnc_srvRetrieve", "agh_fnc_srvPlace", "agh_fnc_srvLanding", "agh_fnc_srvTaken"]] call ((call skd_lib_acceptance_m06) get "block") }, "==", true, "the server runs none of the functions", 2] call skd_fnc_expectOn;
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", {
        params ["_a"];
        [player, _a] call agh_fnc_retrieve;
        [player, _a] remoteExecCall ["agh_fnc_srvRetrieve", 2];
        [player, "agh_placed_long"] remoteExecCall ["agh_fnc_srvPlace", 2];
        true
    }, [_anchor]] call skd_fnc_on;
    [2] call ((call skd_lib_acceptance_m03) get "pass");
    private _r = ["p1", { _this call ((call skd_lib_acceptance_m06) get "ridden") }, [_t0]] call skd_fnc_on;
    ["the calls for ropes and hooks", _r, _anchor] call _held;
    ["server", { call ((call skd_lib_acceptance_m06) get "giveBack") }] call skd_fnc_on;
}, [_anchor, _held]] call skd_fnc_step;

["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
[_top] call ((call skd_lib_acceptance_m00) get "getOnTop");
["the climb over is blocked", {
    params ["_anchor", "_held"];
    ["server", { [["agh_fnc_srvClimbOver"]] call ((call skd_lib_acceptance_m06) get "block") }, "==", true, "the server does not run the function", 2] call skd_fnc_expectOn;
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    [4] call ((call skd_lib_acceptance_m03) get "pass");
    private _r = ["p1", { _this call ((call skd_lib_acceptance_m06) get "ridden") }, [_t0]] call skd_fnc_on;
    ["the climb over", _r, _anchor] call _held;
    ["server", { call ((call skd_lib_acceptance_m06) get "giveBack") }] call skd_fnc_on;
}, [_anchor, _held]] call skd_fnc_step;

["with the calls through again p1 climbs over", {
    params ["_top"];
    ["p1", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" && { ((getPosASL player) select 2) > (_this select 0) - 0.5 } }, "==", true, "p1 climbs over onto the top once the call comes through", 20, [_top]] call skd_fnc_expectOn;
}, [_top]] call skd_fnc_step;

["a let go the server never hears lets p1 go", {
    params ["_anchor"];
    [] call ((call skd_lib_acceptance_m03) get "getOnFoot");
    ["server", { [["agh_fnc_srvLeave"]] call ((call skd_lib_acceptance_m06) get "block") }, "==", true, "the server does not run the function", 2] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 is off the rope at once", 1] call skd_fnc_expectOn;
    [3] call ((call skd_lib_acceptance_m03) get "pass");
    private _r = ["server", { [(_this select 0) getVariable ["agh_holder", objNull], acc_m06_blocked toArray false] }, [_anchor]] call skd_fnc_on;
    ["server", { call ((call skd_lib_acceptance_m06) get "giveBack") }] call skd_fnc_on;
    ["p1", { [player, _this select 0] call agh_fnc_getOn; true }, [_anchor]] call skd_fnc_on;
    private _again = ["p1", { (player getVariable ["agh_climbState", "OFF"]) isNotEqualTo "OFF" }, "p1 is on again", 5] call skd_fnc_tryWaitUntil;
    ["3 s after the blocked let go: [the server's holder, calls blocked]; p1 gets on again with the calls through", [_r, _again]] call skd_fnc_evidence;
    private _n = 0;
    { _n = _n + (_x select 1) } forEach (_r select 1);
    [_n, ">", 0, "the let go was blocked"] call skd_fnc_expect;
    [_r select 0, "==", ["p1"] call skd_fnc_player, "the server keeps p1 as the holder until p1 asks again"] call skd_fnc_expect;
    [_again, "==", true, "p1 gets on the rope again with the calls through"] call skd_fnc_expect;
}, [_anchor]] call skd_fnc_step;
