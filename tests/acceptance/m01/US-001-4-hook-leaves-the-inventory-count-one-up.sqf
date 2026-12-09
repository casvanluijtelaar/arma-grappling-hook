// @check US-001-4 After a catch the hook has left the thrower's inventory and the server's rope count is one higher
// @tags acceptance acceptance-m01 US-001 THR-01 THR-02
// @setups sp-cba sp-cba-ace dedicated-two-cba dedicated-two-cba-ace
// @timeout 60
//
// US-001 criterion 4. p1 carries two short hooks and throws one at a container's lip. Once the
// server decides the catch, p1 carries one short hook, the thrown one is in no ground holder,
// and agh_ropeCount, the server's count of ropes up (spec/07-tech-stack.md, 6.4), is one higher
// than before the throw, on the server and as every player reads it; in dedicated-two-* p2 too.

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
["p1", { call ((call skd_lib_acceptance_m01) get "kit"); player addMagazine "agh_hook_short"; player addMagazine "agh_hook_short"; { _x isEqualTo "agh_hook_short" } count magazines player }, "==", 2, "p1 carries two short hooks", 5] call skd_fnc_expectOn;
private _players = call (_acc get "players");
private _before = ["server", { missionNamespace getVariable ["agh_ropeCount", 0] }] call skd_fnc_on;
["the rope count before the throw, on the server", _before] call skd_fnc_evidence;

private _r = ["agh_hook_short"] call (_acc get "catchAt");
_r params ["_anchor", "_shot", "_lip", "_obj", "_dec"];
[_dec select 2, "==", "catch", "the hook catches on the container's lip"] call skd_fnc_expect;

["the thrown hook has left p1's inventory", {
    ["p1", { { _x isEqualTo "agh_hook_short" } count magazines player }, "==", 1, "p1 carries one short hook after the throw", 5] call skd_fnc_expectOn;
    ["server", { allMissionObjects "agh_hook_holder" }, "==", [], "no missed hook lies anywhere", 5] call skd_fnc_expectOn;
}] call skd_fnc_step;

["the server's rope count is one higher, as every player reads it", {
    params ["_before", "_players"];
    ["server", { missionNamespace getVariable ["agh_ropeCount", 0] }, "==", _before + 1, "the server counts one rope more", 5] call skd_fnc_expectOn;
    [_players, { missionNamespace getVariable ["agh_ropeCount", 0] }, "==", _before + 1, "every player reads the rope count one higher", 5] call skd_fnc_expectEach;
}, [_before, _players]] call skd_fnc_step;
