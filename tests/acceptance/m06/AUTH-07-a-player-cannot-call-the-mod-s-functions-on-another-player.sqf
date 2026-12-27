// @check AUTH-07 One player's game calling the mod's client functions on another player's game, and on the server's functions for that player, neither drops them from their rope nor hides a rope from them
// @tags acceptance acceptance-m06 AUTH-07 AUTH-02 US-054 CLB-10
// @setups dedicated-two-cba
// @timeout 150
//
// AUTH-07: "No client may call any of the mod's functions on another client", AUTH-02 and CLB-10.
// p2 holds the long rope of M00's face, 3 m up. p1's game, modified, sends to p2's machine each
// client function of spec/07-tech-stack.md, section 6.5 (agh_fnc_clRelease, agh_fnc_clAnswer,
// agh_fnc_clAnim, agh_fnc_clRopeAppeared), once with p2's unit alone, once with the unit and the
// rope, once with the unit and a text, and to the server agh_fnc_srvLeave for p2's unit. The
// arguments of the client functions are not in the contract, so these are guesses a malicious
// player might make; the promise holds for any. For 3 s p2 is on the rope in every frame, still
// draws it, and the server has p2 as its holder; no script error comes of it.

private _m6 = call skd_lib_acceptance_m06;
private _m3 = call skd_lib_acceptance_m03;
call (_m6 get "cleanup");
(call (_m3 get "rope")) params ["_top", "_anchor"];
private _p2 = ["p2"] call skd_fnc_player;
["p2", _p2, _anchor] call (_m3 get "otherOn");
[{ if ((player getVariable ["agh_climbState", "OFF"]) isNotEqualTo "OFF") then { [player] call agh_fnc_letGo } }, [], "p2"] call skd_fnc_cleanup;
["p2", { _this call ((call skd_lib_acceptance_m02) get "feetTo") }, [_top - 15, "up"]] call skd_fnc_on;
["p2", { isNil "acc_m02_goEh" }, "p2 climbs to 3 m", 30] call skd_fnc_waitUntil;
["p2", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
private _t0 = ["p2", { diag_tickTime }] call skd_fnc_on;
["p1", {
    params ["_u", "_a"];
    {
        private _f = _x;
        { _x remoteExecCall [_f, _u] } forEach [[_u], [_u, _a], [_u, "letGo"]];
    } forEach ["agh_fnc_clRelease", "agh_fnc_clAnswer", "agh_fnc_clAnim", "agh_fnc_clRopeAppeared"];
    [_u, "letGo"] remoteExecCall ["agh_fnc_srvLeave", 2];
    true
}, [_p2, _anchor]] call skd_fnc_on;
[3, "p2"] call (_m3 get "pass");
private _r = ["p2", { _this call ((call skd_lib_acceptance_m06) get "ridden") }, [_t0]] call skd_fnc_on;
private _s = ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, [_anchor]] call skd_fnc_on;
private _d = ["p2", { count ((_this select 0) getVariable ["agh_ropeDrawn", []]) }, [_anchor]] call skd_fnc_on;
["p2: [frames, frames off the rope, states, feet at the start, lowest, highest, last, long frames]; the server's holder; the points p2 draws the rope through", [_r, _s, _d]] call skd_fnc_evidence;
[_r select 1, "==", 0, "p2 is on the rope in every frame after p1's calls"] call skd_fnc_expect;
[_s, "==", _p2, "the server has p2 as the holder"] call skd_fnc_expect;
[_d, ">", 1, "p2 still draws the rope"] call skd_fnc_expect;
