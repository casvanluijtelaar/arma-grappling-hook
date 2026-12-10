// @check US-026 A player who chooses Retrieve rope at a rope another is on is refused with taken and the rope stays with them on it; once they are off, the player retrieves it
// @tags acceptance acceptance-m03 US-026 RET-02 RET-01 FB-03 AUTH-09
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace dedicated-two-cba dedicated-two-cba-ace
// @timeout 150
//
// US-026 criteria 1 and 2, RET-02. The other gets on the rope at its foot. p1, beside it, is
// offered "Retrieve rope" at the held rope (RET-01) and chooses it: p1's machine raises
// agh_refused [p1, "taken"] once (the hint "Someone is on this rope.", G7 for its text), and 3 s
// later the rope is up with its state unchanged on the server, the other still holds it on its own
// machine, and every player reads the other as the holder. The other lets go; p1 retrieves the
// rope from the menu: the server has it down, the count one lower, and p1 carries the long hook.

private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
([] call (_m3 get "other")) params ["_who", "_other"];
private _p1 = ["p1"] call skd_fnc_player;
private _players = call (_m3 get "players");
["p1", { call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;
[{ call ((call skd_lib_acceptance_m02) get "unlisten") }, [], "p1"] call skd_fnc_cleanup;

[_who, _other, _anchor] call (_m3 get "otherOn");

["p1 chooses Retrieve rope at the rope the other holds and is refused; the rope stays with the other on it", {
    params ["_anchor", "_who", "_other", "_p1", "_players", "_m3"];
    private _b = _m3 get "BESIDE";
    ["p1", [_b select 0, _b select 1, getTerrainHeightASL _b], 0] call skd_fnc_place;
    ["p1", { ["Retrieve rope"] call ((call skd_lib_acceptance_m00) get "offered") }, "Retrieve rope is offered at the held rope", 10] call skd_fnc_waitUntil;
    ["p1", { "agh_placed_long" in items player }, "==", false, "p1 carries no long hook before", 5] call skd_fnc_expectOn;
    private _before = [_anchor] call (_m3 get "srvState");
    ["p1", { call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;
    ["p1", _p1, "Retrieve rope", 10] call skd_fnc_useAction;
    private _refused = ["p1", { count acc_m02_refused > 0 }, "p1's machine raises agh_refused", 10] call skd_fnc_tryWaitUntil;
    [3] call (_m3 get "pass");
    private _heard = ["p1", { acc_m02_refused apply { _x select 1 } }] call skd_fnc_on;
    private _after = [_anchor] call (_m3 get "srvState");
    private _still = [_who, { (_this select 0) getVariable ["agh_climbState", "OFF"] }, [_other]] call skd_fnc_on;
    private _seen = _players apply { [_x, { (_this select 0) getVariable ["agh_holder", objNull] }, [_anchor]] call skd_fnc_on };
    ["agh_refused on p1; the server's rope before and after; the other's climb state; the holder each player reads", [_heard, _before, _after, _still, _seen]] call skd_fnc_evidence;
    [_refused, "==", true, "p1's machine raises agh_refused"] call skd_fnc_expect;
    [_heard, "==", [[_p1, "taken"]], "agh_refused [p1, taken] is raised once: the hint Someone is on this rope."] call skd_fnc_expect;
    [_after, "==", _before, "the rope stays, its state on the server unchanged"] call skd_fnc_expect;
    [_still, "!=", "OFF", "the other is still on the rope on its own machine"] call skd_fnc_expect;
    { [_x, "==", _other, format ["%1 reads the other as the holder", _players select _forEachIndex]] call skd_fnc_expect } forEach _seen;
    ["p1", { "agh_placed_long" in items player }, "==", false, "p1 gets no hook from the refused retrieve", 2] call skd_fnc_expectOn;
}, [_anchor, _who, _other, _p1, _players, _m3]] call skd_fnc_step;

["once the other is off, p1 retrieves the rope", {
    params ["_who", "_other", "_anchor", "_p1"];
    [_who, _other, _anchor] call ((call skd_lib_acceptance_m03) get "otherOff");
    private _n = ["server", { missionNamespace getVariable ["agh_ropeCount", -1] }] call skd_fnc_on;
    ["p1", _p1, "Retrieve rope", 10] call skd_fnc_useAction;
    ["server", { isNull (_this select 0) || { (allMissionObjects "agh_anchor") isEqualTo [] } }, "the server takes the rope down", 10, [_anchor]] call skd_fnc_waitUntil;
    ["server", { missionNamespace getVariable ["agh_ropeCount", -1] }, "==", _n - 1, "the rope count is one lower", 5] call skd_fnc_expectOn;
    ["p1", { "agh_placed_long" in items player }, "==", true, "p1 carries the long hook the rope came from", 10] call skd_fnc_expectOn;
}, [_who, _other, _anchor, _p1]] call skd_fnc_step;
