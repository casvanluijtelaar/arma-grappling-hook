// @check US-052 After the mission removes all of the player's actions, or one of them, get on, retrieve, place hook and let go are offered again where they apply, each once, and work; with the commanding menu hidden every rope action and key works and none opens it
// @tags acceptance acceptance-m03 US-052 CTL-03 CTL-02
// @setups sp-cba
// @timeout 180
//
// US-052 criterion 1 and CTL-03 "when the mission has removed all actions from the player". The
// rope is up and p1 stands at its top, at the edge, where all three apply, carrying the short hook. A mission script on p1's
// machine runs removeAllActions player: "Get on rope", "Retrieve rope" and "Place hook (15 m)" are
// offered again, each title on p1's unit once; docs/multiplayer.md says the machine looks once a
// second, so each must be back within 3 s. Then it removes "Get on rope" alone (removeAction):
// back within 3 s, once. At the rope's foot p1 gets on from the menu; on the rope the mission removes all actions
// again: "Let go of the rope" is back within 3 s, once, and lets p1 go. Then p1 retrieves the
// rope from the menu.
// Criterion 2: a script hides the commanding menu in every frame and notes any it finds open, and p1
// uses every action and key on a rope (acceptance_m03, "everyKey").

private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
private _p1 = ["p1"] call skd_fnc_player;
["p1", [100, 125.6, _top], 180] call skd_fnc_place;
["p1", { player addMagazine "agh_hook_short"; "agh_hook_short" in magazines player }, "==", true, "p1 carries the short hook", 5] call skd_fnc_expectOn;
[{ player removeMagazines "agh_hook_short" }, [], "p1"] call skd_fnc_cleanup;

// (p1) How many of p1's actions carry each title, and since when the code ran.
private _count = {
    params ["_titles"];
    private _have = (actionIDs player) apply { (player actionParams _x) select 0 };
    _titles apply { private _t = _x; { _x isEqualTo _t } count _have }
};

{
    _x params ["_what", "_remove", "_titles"];
    [format ["the mission %1; the actions are offered again, each once", _what], {
        params ["_what", "_remove", "_titles", "_count"];
        ["p1", { call ((call skd_lib_acceptance_m00) get "standing") }, "p1 stands", 10] call skd_fnc_waitUntil;
        { ["p1", { [_this select 0] call ((call skd_lib_acceptance_m00) get "offered") }, format ["%1 is offered before", _x], 10, [_x]] call skd_fnc_waitUntil } forEach _titles;
        private _t0 = ["p1", _remove] call skd_fnc_on;
        private _gone = ["p1", _count, [_titles]] call skd_fnc_on;
        private _back = ["p1", {
            params ["_titles"];
            (_titles findIf { !([_x] call ((call skd_lib_acceptance_m00) get "offered")) }) < 0
        }, "every action is offered again", 3, [_titles]] call skd_fnc_tryWaitUntil;
        private _took = ["p1", { diag_tickTime - (_this select 0) }, [_t0]] call skd_fnc_on;
        [1.5] call ((call skd_lib_acceptance_m03) get "pass");
        private _n = ["p1", _count, [_titles]] call skd_fnc_on;
        [format ["%1: %2 counted right after, offered again within s, counted 1.5 s later", _what, _titles], [_gone, _back, _took, _n]] call skd_fnc_evidence;
        [_back, "==", true, format ["%1 offered again within 3 s", _titles]] call skd_fnc_expect;
        [_n, "==", _titles apply { 1 }, "each title is on p1's unit once"] call skd_fnc_expect;
    }, [_what, _remove, _titles, _count]] call skd_fnc_step;
} forEach [
    ["removes all actions", { removeAllActions player; diag_tickTime }, ["Get on rope", "Retrieve rope", "Place hook (15 m)"]],
    ["removes Get on rope", {
        private _i = (actionIDs player) findIf { ((player actionParams _x) select 0) isEqualTo "Get on rope" };
        player removeAction ((actionIDs player) select _i);
        diag_tickTime
    }, ["Get on rope", "Retrieve rope", "Place hook (15 m)"]]
];

["on the rope the mission removes all actions; let go is back and works", {
    params ["_p1", "_count", "_f"];
    ["p1", [_f select 0, _f select 1, getTerrainHeightASL _f], 0] call skd_fnc_place;
    ["p1", _p1, "Get on rope", 10] call skd_fnc_useAction;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "in", ["HOLDING", "AT_END"], "p1 holds the rope", 10] call skd_fnc_expectOn;
    ["p1", { ["Let go of the rope"] call ((call skd_lib_acceptance_m00) get "offered") }, "Let go of the rope is offered on the rope", 10] call skd_fnc_waitUntil;
    ["p1", { removeAllActions player; true }] call skd_fnc_on;
    private _back = ["p1", { ["Let go of the rope"] call ((call skd_lib_acceptance_m00) get "offered") }, "Let go of the rope is offered again", 3] call skd_fnc_tryWaitUntil;
    [1.5] call ((call skd_lib_acceptance_m03) get "pass");
    private _n = ["p1", _count, [["Let go of the rope"]]] call skd_fnc_on;
    ["Let go of the rope: offered again within 3 s, count 1.5 s later", [_back, _n]] call skd_fnc_evidence;
    [_back, "==", true, "Let go of the rope is offered again within 3 s"] call skd_fnc_expect;
    [_n, "==", [1], "Let go of the rope is on p1's unit once"] call skd_fnc_expect;
    ["p1", _p1, "Let go of the rope", 5] call skd_fnc_useAction;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "Let go of the rope lets p1 go", 3] call skd_fnc_expectOn;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
}, [_p1, _count, _m3 get "FOOT"]] call skd_fnc_step;

["p1 retrieves the rope from the menu", {
    params ["_p1", "_m3"];
    private _f = _m3 get "FOOT";
    ["p1", [_f select 0, _f select 1, getTerrainHeightASL _f], 0] call skd_fnc_place;
    ["p1", _p1, "Retrieve rope", 10] call skd_fnc_useAction;
    ["server", { allMissionObjects "agh_anchor" }, "==", [], "the server takes the rope down", 10] call skd_fnc_expectOn;
    ["p1", { "agh_hook_long" in magazines player }, "==", true, "p1 gets the long hook back", 10] call skd_fnc_expectOn;
}, [_p1, _m3]] call skd_fnc_step;

["every action and key with the commanding menu hidden", {
    params ["_m3"];
    (call (_m3 get "rope")) params ["_top", "_anchor"];
    [[100, 125.6, _top]] call ((call skd_lib_acceptance_m02) get "cleanupAt");
    ["p1", {
        acc_m03_menus = [];
        acc_m03_hideEh = addMissionEventHandler ["EachFrame", {
            if (commandingMenu isNotEqualTo "") then { acc_m03_menus pushBackUnique commandingMenu; showCommandingMenu "" };
        }];
        true
    }] call skd_fnc_on;
    [{ if (!isNil "acc_m03_hideEh") then { removeMissionEventHandler ["EachFrame", acc_m03_hideEh]; acc_m03_hideEh = nil } }, [], "p1"] call skd_fnc_cleanup;
    private _r = [_top, _anchor] call (_m3 get "everyKey");
    private _menus = ["p1", { acc_m03_menus }] call skd_fnc_on;
    ["[what, held, reading] for each action and key; commanding menus found open", [_r, _menus]] call skd_fnc_evidence;
    { [_x select 1, "==", true, _x select 0] call skd_fnc_expect } forEach _r;
    [count _r, "==", 11, "every action and key was tried"] call skd_fnc_expect;
    [_menus, "==", [], "no action or key opened a commanding menu"] call skd_fnc_expect;
}, [_m3]] call skd_fnc_step;
