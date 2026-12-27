// @check US-048-2 Climbing up and down while the server, then p1's own game, then both hold a frame 0.3 s about once a second, p1 is on the rope in every frame and the server keeps it as the holder
// @tags acceptance acceptance-m06 US-048 CLB-10 MP-05
// @setups sp-cba dedicated-hc-cba
// @timeout 150
//
// US-048 criterion 2 and CLB-10: "frame-rate drops, server load, network delay ... leave them on".
// p1 gets on the long rope of M00's face from its foot and, three times, climbs up 5 s and down
// 2.5 s with the keys, while a handler of the check's own holds one frame 0.3 s in every second
// (acceptance_m06, "stall") on the server, on p1's machine, and on both. On a dedicated server
// every report and answer then comes late and in bursts, which is as near to a lagging connection
// as a check comes: Shakedown cannot slow a connection (m06-suite.md). In singleplayer the server
// and p1 are one machine, so its three rounds are the same stall.
// Held each time: the machines stalled at least 5 times; p1 was on the rope, in no frame OFF, and
// moved more than 1 m; the server has p1 as the rope's holder after. Then p1 lets go and lands:
// the rope was p1's to leave.

private _m6 = call skd_lib_acceptance_m06;
private _m3 = call skd_lib_acceptance_m03;
call (_m6 get "cleanup");
(call (_m3 get "rope")) params ["_top", "_anchor"];
[] call (_m3 get "getOnFoot");
private _dedicated = ["server", { isDedicated }] call skd_fnc_on;

{
    _x params ["_what", "_who"];
    [format ["climbing while %1", _what], {
        params ["_what", "_who", "_anchor"];
        { [_x, { [0.3, 1] call ((call skd_lib_acceptance_m06) get "stall") }] call skd_fnc_on } forEach _who;
        private _r = [5, 2.5] call ((call skd_lib_acceptance_m06) get "upAndDown");
        private _n = _who apply { [_x, { call ((call skd_lib_acceptance_m06) get "stallStop") }] call skd_fnc_on };
        private _h = ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, [_anchor]] call skd_fnc_on;
        [format ["%1: [machines, stalls]; [frames, frames off the rope, states, feet at the start, lowest, highest, last, frames of 0.25 s or longer]; the server's holder", _what], [_who, _n, _r, _h]] call skd_fnc_evidence;
        { [_x, ">=", 5, format ["%1 held a frame 0.3 s at least 5 times", _who select _forEachIndex]] call skd_fnc_expect } forEach _n;
        if ("p1" in _who || { !(["server", { isDedicated }] call skd_fnc_on) }) then { [_r select 7, ">=", 5, format ["p1's own log has at least 5 frames of 0.25 s or longer while %1", _what]] call skd_fnc_expect };
        [(_r select 5) - (_r select 3), ">", 1, format ["p1 climbs up while %1", _what]] call skd_fnc_expect;
        [_r select 1, "==", 0, format ["p1 is on the rope in every frame while %1", _what]] call skd_fnc_expect;
        [_h, "==", ["p1"] call skd_fnc_player, format ["the server has p1 as the holder after %1", _what]] call skd_fnc_expect;
    }, [_what, _who, _anchor]] call skd_fnc_step;
} forEach ([
    ["the server stalls", ["server"]],
    ["p1's own game stutters", ["p1"]],
    ["both do", ["server", "p1"]]
] select [0, [1, 3] select _dedicated]);

["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 lets go when it chooses to", 3] call skd_fnc_expectOn;
["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
