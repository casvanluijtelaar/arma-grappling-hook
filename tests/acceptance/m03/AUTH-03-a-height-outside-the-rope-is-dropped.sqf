// @check AUTH-03 A holder's report of a height outside the rope, or not a finite number, is dropped: the length above the hands the server shares does not move, and the holder stays on
// @tags acceptance acceptance-m03 AUTH-03 AUTH-06 US-034
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120
//
// AUTH-03: the server checks "that a height on the rope a holder reports lies within the rope,
// from its lowest point to its top", and "a request that fails is dropped"; docs/milestones/m03.md
// reads it: a height more than 0.05 m outside the rope, or not a finite number, is dropped and
// logged once. p1 holds the rope 5 m up, at rest. p1's own machine, as a modified client, sends
// agh_fnc_srvHeight [p1, h] for h 1000, the rope's length plus 1, -50 and -1 (outside), and an
// infinite and a NaN height. After each, 1 s later, the server's agh_rope_above is where it was
// (not clamped to the top or the bottom), and p1 still holds the rope. That each is logged once
// is read from the server's log (coverage).

private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
private _p1 = ["p1"] call skd_fnc_player;
[] call (_m3 get "getOnFoot");
["held at", [5] call ((call skd_lib_acceptance_m00) get "climbTo")] call skd_fnc_evidence;
["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
[1] call (_m3 get "pass");

["heights outside the rope are dropped", {
    params ["_anchor", "_p1", "_m3"];
    private _len = ["server", { (_this select 0) getVariable ["agh_length", -1] }, [_anchor]] call skd_fnc_on;
    private _was = ["server", { (_this select 0) getVariable ["agh_rope_above", -1] }, [_anchor]] call skd_fnc_on;
    ["the rope's length, and agh_rope_above at rest before", [_len, _was]] call skd_fnc_evidence;
    [_was > 0 && { _was < _len }, "==", true, "the server has a length above the hands within the rope before"] call skd_fnc_expect;
    {
        private _h = _x;
        ["p1", {
            params ["_h"];
            private _v = switch (_h) do { case "inf": { 1e39 }; case "nan": { sqrt -1 }; default { _h } };
            [player, _v] remoteExecCall ["agh_fnc_srvHeight", 2];
            true
        }, [_h]] call skd_fnc_on;
        [1] call (_m3 get "pass");
        private _now = ["server", { (_this select 0) getVariable ["agh_rope_above", -1] }, [_anchor]] call skd_fnc_on;
        [format ["agh_rope_above after srvHeight %1", _h], _now] call skd_fnc_evidence;
        [abs (_now - _was), "<", 0.3, format ["after srvHeight %1 the server's length above the hands stays where p1 is, %2 m", _h, _was]] call skd_fnc_expect;
    } forEach [1000, _len + 1, -50, -1, "inf", "nan"];
    ["p1", { [player getVariable ["agh_climbState", "OFF"], !isNull (player getVariable ["agh_onRope", objNull])] }, "==", ["HOLDING", true], "p1 still holds the rope", 2] call skd_fnc_expectOn;
    ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", _p1, "the server keeps p1 as the holder", 2, [_anchor]] call skd_fnc_expectOn;
}, [_anchor, _p1, _m3]] call skd_fnc_step;
