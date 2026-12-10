// @check PERF-03 The server shares a climber's length of rope above the hands no more than 10 times a second, only when it moves, and where the climber stops
// @tags acceptance acceptance-m03 PERF-03 AUTH-06 US-057
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 180
//
// PERF-03 "The server sends a climber's height to other machines no more than 10 times a second",
// and "rope state is sent only when it changes", as docs/multiplayer.md says the share runs: the
// server writes agh_rope_above on the anchor each time it has moved 0.25 m and no more than 10
// times a second, a climber who stops shared where they stopped. The server and hc1 note each
// change of agh_rope_above each frame.
// 1. p1 holds the rope at rest 3 s: no change on either.
// 2. p1 slides down from 12 m with the slide key, at 3 m/s, 12 steps of 0.25 m a second were each
//    shared: on the server two changes are never less than 0.1 s apart, less a frame's rounding of
//    5 ms, and no 1 s from a change on holds more than 10; hc1, which only receives them, gets no
//    more than 10 in any such second either. Once p1 rests, the server's last value is within
//    0.3 m of the length of rope it then has above the hands (0.25 m, the share's step, and the
//    hands' 5 cm).
// 3. The mod's own client reports at most four times a second, so the cap is pressed by a modified
//    client: p1's machine sends agh_fnc_srvHeight itself every frame for 3 s, the height jumping
//    between 4 m and 8 m, both inside the rope whichever end section 6.5's heightOnRope counts
//    from, so each report is 0.25 m or more from the last. However the server answers them, it
//    shares no more than 10 times in any second and never twice within 0.1 s, and hc1 receives
//    no more than 10 in any second.
private _m0 = call skd_lib_acceptance_m00;
private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
private _w = ["server", "hc1"];
[] call (_m3 get "getOnFoot");
["held at", [12] call (_m0 get "climbTo")] call skd_fnc_evidence;
["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;

["at rest nothing is shared", {
    params ["_anchor", "_w", "_m3"];
    { [_x, { _this call ((call skd_lib_acceptance_m03) get "shares") }, [_anchor]] call skd_fnc_on } forEach _w;
    [3] call (_m3 get "pass");
    private _r = _w apply { [_x, { call ((call skd_lib_acceptance_m03) get "sharesStop") }] call skd_fnc_on };
    ["at rest, per machine [changes, least apart, most in 1 s, last, fps]", _r] call skd_fnc_evidence;
    { [_x select 0, "==", 0, format ["%1 sees no change of agh_rope_above while p1 rests", _w select _forEachIndex]] call skd_fnc_expect } forEach _r;
}, [_anchor, _w, _m3]] call skd_fnc_step;

["a slide is shared at most 10 times a second", {
    params ["_anchor", "_w", "_m3"];
    { [_x, { _this call ((call skd_lib_acceptance_m03) get "shares") }, [_anchor]] call skd_fnc_on } forEach _w;
    private _r0 = ["agh_slide", 2.5] call (_m3 get "hold");
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
    [1] call (_m3 get "pass");
    private _r = _w apply { [_x, { call ((call skd_lib_acceptance_m03) get "sharesStop") }] call skd_fnc_on };
    // The length above the hands p1 has now: from the anchor to the hands as the server draws them.
    private _above = ["server", { private _h = [_this select 0] call agh_fnc_ropeHands; if (_h isEqualTo []) then { -1 } else { _h distance getPosASL (_this select 0) } }, [_anchor]] call skd_fnc_on;
    ["the slide [states, feet before, after, out]; per machine [changes, least apart s, most in 1 s, last value, fps]; the server's hands from the anchor at rest", [_r0, _r, _above]] call skd_fnc_evidence;
    [((_r0 select 1) select 2) - ((_r0 select 2) select 2), ">", 3, "p1 slides down over 3 m"] call skd_fnc_expect;
    (_r select 0) params ["_n", "_least", "_most", "_last"];
    [_n, ">=", 5, "the server shares the slide"] call skd_fnc_expect;
    [_least, ">=", 0.095, "the server never shares twice within 0.1 s"] call skd_fnc_expect;
    [_most, "<=", 10, "the server shares no more than 10 times in any second"] call skd_fnc_expect;
    [((_r select 1) select 2), "<=", 10, "hc1 receives no more than 10 shares in any second"] call skd_fnc_expect;
    [abs (_last - _above), "<=", 0.3, "the last share is where p1 stopped"] call skd_fnc_expect;
}, [_anchor, _w, _m3]] call skd_fnc_step;

["a modified client reporting every frame is shared at most 10 times a second", {
    params ["_anchor", "_w", "_m3"];
    { [_x, { _this call ((call skd_lib_acceptance_m03) get "shares") }, [_anchor]] call skd_fnc_on } forEach _w;
    ["p1", {
        acc_m03_forged = 0;
        acc_m03_forgeEh = addMissionEventHandler ["EachFrame", {
            acc_m03_forged = acc_m03_forged + 1;
            [player, [4, 8] select (acc_m03_forged % 2)] remoteExecCall ["agh_fnc_srvHeight", 2];
        }];
        true
    }] call skd_fnc_on;
    [3] call (_m3 get "pass");
    private _sent = ["p1", { removeMissionEventHandler ["EachFrame", acc_m03_forgeEh]; acc_m03_forged }] call skd_fnc_on;
    [1] call (_m3 get "pass");
    private _r = _w apply { [_x, { call ((call skd_lib_acceptance_m03) get "sharesStop") }] call skd_fnc_on };
    ["reports sent in 3 s; per machine [changes, least apart s, most in 1 s, last value, fps]", [_sent, _r]] call skd_fnc_evidence;
    [_sent, ">", 30, "p1's machine reports more than 10 times a second"] call skd_fnc_expect;
    (_r select 0) params ["_n", "_least", "_most"];
    [_least, ">=", 0.095, "the server never shares twice within 0.1 s"] call skd_fnc_expect;
    [_most, "<=", 10, "the server shares no more than 10 times in any second"] call skd_fnc_expect;
    [((_r select 1) select 2), "<=", 10, "hc1 receives no more than 10 shares in any second"] call skd_fnc_expect;
}, [_anchor, _w, _m3]] call skd_fnc_step;

["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;

