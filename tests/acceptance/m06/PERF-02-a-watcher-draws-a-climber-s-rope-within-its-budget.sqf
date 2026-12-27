// @check PERF-02 Drawing the rope p1 climbs costs the machine of p2, who watches from 10 m off, under 1.30 ms a frame, with that rope alone up and with 20
// @tags acceptance acceptance-m06 PERF-02 PERF-05 ROPE-01 US-065
// @setups dedicated-two-cba
// @timeout 270
//
// PERF-02: "on each machine with a player for drawing the rope through the climber's hip ... under
// 1.30 ms a frame for each held rope ... That cost holds however many ropes hang beside it". A
// watcher's machine runs none of the climb, so what a climb adds to its frame is the drawing and
// the engine's own work for a soldier who moves. p2 stands 10 m from M00's face, looking at the
// rope in its middle; every frame of p2's is held 18 ms (acceptance_m06, "meter"). The mean frame
// over 5 s with p1 holding still on the rope, where the rope is posed no more, and over 5 s with
// p1 climbing, where it is posed in each frame the hip moved 2 cm: the difference is under
// 1.30 ms, first with that rope alone up, then with 19 more beside it, 0.5 m apart.

private _m6 = call skd_lib_acceptance_m06;
call (_m6 get "cleanup");
private _top = call ((call skd_lib_acceptance_m00) get "scene");
["p2", [100, 114.35, _top - 18], 0] call ((call skd_lib_acceptance_m17) get "putAt");

// (body) p1 on the rope _a at _x, p2 watching: [ms a frame while p1 holds, while p1 climbs].
private _read = {
    params ["_a", "_x"];
    private _m6 = call skd_lib_acceptance_m06;
    [_a, _x] call (_m6 get "getOn");
    [3] call ((call skd_lib_acceptance_m00) get "climbTo");
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 holds still", 20] call skd_fnc_waitUntil;
    ["p2", { [0.018] call ((call skd_lib_acceptance_m06) get "meter") }] call skd_fnc_on;
    private _hold = [5, "p2"] call (_m6 get "over");
    private _z0 = ["p1", { [player, "up"] call agh_fnc_setClimbInput; (getPosASL player) select 2 }] call skd_fnc_on;
    private _climb = [5, "p2"] call (_m6 get "over");
    private _z1 = ["p1", { private _z = (getPosASL player) select 2; [player, "none"] call agh_fnc_setClimbInput; [player] call agh_fnc_letGo; _z }] call skd_fnc_on;
    ["p2", { call ((call skd_lib_acceptance_m06) get "meterStop") }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    [_hold select 0, _climb select 0, _z1 - _z0]
};

private _xs = _m6 get "XS";
private _x = _xs select 9;
private _a = ([_top, [_x]] call (_m6 get "ropes")) select 0;
private _one = [_a, _x] call _read;
[_top, _xs - [_x]] call (_m6 get "ropes");
["p2", { (allMissionObjects "agh_anchor") findIf { (_x getVariable ["agh_ropeDrawn", []]) isEqualTo [] } < 0 && { count (allMissionObjects "agh_anchor") == 20 } }, "p2 draws 20 ropes", 20] call skd_fnc_waitUntil;
private _all = [_a, _x] call _read;
["p2's frame [ms while p1 holds, ms while p1 climbs, m p1 climbed], one rope up and 20", [_one, _all]] call skd_fnc_evidence;
{
    _x params ["_what", "_r"];
    [_r select 2, ">", 1, format ["p1 climbs with %1", _what]] call skd_fnc_expect;
    [(_r select 1) - (_r select 0), "<", 1.3, format ["drawing p1's rope costs p2 under 1.30 ms a frame with %1", _what]] call skd_fnc_expect;
} forEach [["one rope up", _one], ["20 ropes up", _all]];
