// @check US-019 A player who chooses Get on rope at a rope another is on is refused with taken and not moved, and gets on once the other is off
// @tags acceptance acceptance-m03 US-019 ROPE-04 FB-03 CTL-03 AUTH-06 RET-01
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace dedicated-two-cba dedicated-two-cba-ace
// @timeout 150
//
// US-019 criteria 1 and 2. The other (p2, or a soldier local to p1's machine where p1 is the only
// player: tests/acceptance/docs/m03-suite.md) gets on the rope at its foot. p1, beside it in
// reach, is offered "Get on rope" at the held rope (RET-01, CTL-02) and chooses it: p1's machine
// raises agh_refused [p1, "taken"] once, the reason whose hint is "Someone is on this rope."
// (FB-03; the hint's text is the user's in G7), and p1 is never moved: every frame from the choice
// until 3 s after the refusal p1 is attached to nothing, has agh_onRope null and climb state OFF,
// and stays within 0.3 m of where it stood (AUTH-06). The server keeps the other as the holder.
// The other lets go; p1 chooses Get on rope again and gets on.

private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
([] call (_m3 get "other")) params ["_who", "_other"];
private _p1 = ["p1"] call skd_fnc_player;
["p1", { call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;
[{ call ((call skd_lib_acceptance_m02) get "unlisten") }, [], "p1"] call skd_fnc_cleanup;

[_who, _other, _anchor] call (_m3 get "otherOn");

["p1 chooses Get on rope at the rope the other holds and is refused, not moved", {
    params ["_anchor", "_other", "_p1", "_m3"];
    private _b = _m3 get "BESIDE";
    ["p1", [_b select 0, _b select 1, getTerrainHeightASL _b], 0] call skd_fnc_place;
    ["p1", { ["Get on rope"] call ((call skd_lib_acceptance_m00) get "offered") }, "Get on rope is offered at the held rope", 10] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m02) get "listen"); [[player]] call ((call skd_lib_acceptance_m03) get "track") }] call skd_fnc_on;
    ["p1", _p1, "Get on rope", 10] call skd_fnc_useAction;
    private _refused = ["p1", { count acc_m02_refused > 0 }, "p1's machine raises agh_refused", 10] call skd_fnc_tryWaitUntil;
    [3] call (_m3 get "pass");
    private _heard = ["p1", { acc_m02_refused apply { _x select 1 } }] call skd_fnc_on;
    private _track = ["p1", { call ((call skd_lib_acceptance_m03) get "trackStop") }] call skd_fnc_on;
    private _srv = [_anchor] call (_m3 get "srvState");
    ["agh_refused raised on p1; p1 each frame [frames, ever attached, ever agh_onRope, climb states, farthest moved m]; the server's rope", [_heard, _track, _srv]] call skd_fnc_evidence;
    [_refused, "==", true, "p1's machine raises agh_refused"] call skd_fnc_expect;
    [_heard, "==", [[_p1, "taken"]], "agh_refused [p1, taken] is raised once: the hint Someone is on this rope."] call skd_fnc_expect;
    ((_track select 0) select [1, 3]) params ["_att", "_on", "_states"];
    [[_att, _on, _states], "==", [false, false, ["OFF"]], "p1 is never attached, never has agh_onRope and stays OFF"] call skd_fnc_expect;
    [(_track select 0) select 4, "<", 0.3, "p1 is never moved from where it stood"] call skd_fnc_expect;
    [_srv select 1, "==", _other, "the server keeps the other as the rope's holder"] call skd_fnc_expect;
}, [_anchor, _other, _p1, _m3]] call skd_fnc_step;

["once the other is off, p1 gets on", {
    params ["_who", "_other", "_anchor", "_p1"];
    [_who, _other, _anchor] call ((call skd_lib_acceptance_m03) get "otherOff");
    ["p1", _p1, "Get on rope", 10] call skd_fnc_useAction;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "in", ["HOLDING", "AT_END"], "p1 holds the rope", 10] call skd_fnc_expectOn;
    ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", _p1, "the server has p1 as the holder", 5, [_anchor]] call skd_fnc_expectOn;
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "p1 lets go", 10, [_anchor]] call skd_fnc_waitUntil;
}, [_who, _other, _anchor, _p1]] call skd_fnc_step;
