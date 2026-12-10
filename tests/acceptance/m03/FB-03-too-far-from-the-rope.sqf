// @check FB-03 A player too far from the rope who asks to get on or retrieve it is refused with outOfReach, and neither action is offered there
// @tags acceptance acceptance-m03 FB-03 RET-01 CTL-02 AUTH-01
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120
//
// FB-03's "out of reach" refusal, M03's exit criterion "the out of reach hint shows". p1 stands
// 4.9 m south of the rope's line, beyond the reach of 2.0 m (spec/04-functional-requirements.md,
// section 1). Neither "Get on rope" nor "Retrieve rope" is offered there (CTL-02). p1's machine
// then asks with the client functions the actions call, agh_fnc_getOn and agh_fnc_retrieve, as a
// player's own machine may: each is refused with agh_refused [p1, "outOfReach"], whose hint is
// "Too far from the rope." (its text is the user's in G7); p1 is not moved onto the rope, and the
// rope stays up and free.

private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
private _p1 = ["p1"] call skd_fnc_player;
["p1", { call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;
[{ call ((call skd_lib_acceptance_m02) get "unlisten") }, [], "p1"] call skd_fnc_cleanup;
["p1", [100, 119.5, getTerrainHeightASL [100, 119.5]], 0] call skd_fnc_place;

["neither action is offered 4.9 m from the rope", {
    [2] call ((call skd_lib_acceptance_m03) get "pass");
    private _now = ["p1", { ["Get on rope", "Retrieve rope"] select { [_x] call ((call skd_lib_acceptance_m00) get "offered") } }] call skd_fnc_on;
    [_now, "==", [], "neither Get on rope nor Retrieve rope is offered 4.9 m from the rope"] call skd_fnc_expect;
}] call skd_fnc_step;

{
    _x params ["_what", "_fn"];
    [format ["%1 from 4.9 m away is refused with outOfReach", _what], {
        params ["_what", "_fn", "_anchor", "_p1", "_m3"];
        private _before = [_anchor] call (_m3 get "srvState");
        ["p1", { call ((call skd_lib_acceptance_m02) get "listen"); [player, _this select 0] call (missionNamespace getVariable (_this select 1)); true }, [_anchor, _fn]] call skd_fnc_on;
        private _refused = ["p1", { count acc_m02_refused > 0 }, "p1's machine raises agh_refused", 10] call skd_fnc_tryWaitUntil;
        [2] call (_m3 get "pass");
        private _heard = ["p1", { acc_m02_refused apply { _x select 1 } }] call skd_fnc_on;
        private _after = [_anchor] call (_m3 get "srvState");
        [format ["%1: agh_refused on p1; the server's rope before and after", _what], [_heard, _before, _after]] call skd_fnc_evidence;
        [_refused, "==", true, "p1's machine raises agh_refused"] call skd_fnc_expect;
        [_heard, "==", [[_p1, "outOfReach"]], "agh_refused [p1, outOfReach] is raised once: the hint Too far from the rope."] call skd_fnc_expect;
        [_after, "==", _before, "the rope stays up and free"] call skd_fnc_expect;
        ["p1", { [player getVariable ["agh_climbState", "OFF"], isNull attachedTo player] }, "==", ["OFF", true], "p1 is not on the rope", 2] call skd_fnc_expectOn;
    }, [_what, _fn, _anchor, _p1, _m3]] call skd_fnc_step;
} forEach [["Get on", "agh_fnc_getOn"], ["Retrieve", "agh_fnc_retrieve"]];
