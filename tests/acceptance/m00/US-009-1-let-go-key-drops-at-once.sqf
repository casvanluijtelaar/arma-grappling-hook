// @check US-009-1 On a rope at any height, pressing let go drops the player at once
// @tags acceptance acceptance-m00 US-009 CLB-02 CTL-01
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace dedicated-two-cba dedicated-two-cba-ace
// @timeout 180
//
// p1 lets go with the let go key (Ctrl+X, CTL-01) three times: holding at the rope's top, while
// climbing down mid-rope, and holding still 4 m up. Each time, within 0.5 s of the press, p1's
// own machine has it off the rope and falling, the server frees the rope, and every machine with
// a player, p2 watching on a dedicated server included, reads the rope free and sees
// agh_holderChanged [anchor, p1] and then [anchor, objNull]. The fall's damage is read, not
// dealt, so p1 lives (tests/acceptance/docs/m00-suite.md).

private _acc = call skd_lib_acceptance_m00;
private _players = (call skd_fnc_machines) select { (_x select [0, 1]) isEqualTo "p" };
private _unit = ["p1"] call skd_fnc_player;

call (_acc get "cleanup");
private _top = call (_acc get "scene");
private _anchor = [_top] call (_acc get "putUp");
[_players, "agh_holderChanged"] call skd_fnc_record;
["p1", { call ((call skd_lib_acceptance_m00) get "recStart") }] call skd_fnc_on;

["at the rope's top", {
    params ["_acc", "_top", "_anchor", "_players"];
    [_top] call (_acc get "getOnTop");
    ["key", _anchor, _players] call (_acc get "letGoAtOnce");
}, [_acc, _top, _anchor, _players]] call skd_fnc_step;

["while climbing down mid-rope", {
    params ["_acc", "_top", "_anchor", "_players"];
    [_top] call (_acc get "getOnTop");
    ["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
    ["p1", { ((getPosASL player) select 2) - getTerrainHeightASL getPosASL player <= 14 }, "p1 climbs down to 14 m", 30] call skd_fnc_waitUntil;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "CLIMBING_DOWN", "p1 is climbing down", 2] call skd_fnc_expectOn;
    ["key", _anchor, _players] call (_acc get "letGoAtOnce");
    ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
}, [_acc, _top, _anchor, _players]] call skd_fnc_step;

["holding still 4 m up", {
    params ["_acc", "_anchor", "_players"];
    call (_acc get "getOnBelow");
    ["held at", [4] call (_acc get "climbTo")] call skd_fnc_evidence;
    ["key", _anchor, _players] call (_acc get "letGoAtOnce");
}, [_acc, _anchor, _players]] call skd_fnc_step;

["every machine with a player saw the rope taken and freed three times", {
    params ["_players", "_anchor", "_unit"];
    private _want = [];
    for "_i" from 1 to 3 do { _want append [[_anchor, _unit], [_anchor, objNull]] };
    {
        private _ev = ([_x, "agh_holderChanged"] call skd_fnc_events) apply { _x get "args" };
        [_ev, "==", _want, format ["%1 saw agh_holderChanged [anchor, p1] then [anchor, objNull], three times", _x]] call skd_fnc_expect;
    } forEach _players;
}, [_players, _anchor, _unit]] call skd_fnc_step;

["p1", { call ((call skd_lib_acceptance_m00) get "recStop") }] call skd_fnc_on;
call (_acc get "takeDown");
