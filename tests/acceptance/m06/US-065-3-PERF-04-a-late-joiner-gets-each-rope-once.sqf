// @check US-065-3 A player who joins with ropes up gets each once, with its state, nothing of a rope that was taken down, and no other player hears of a rope again
// @tags acceptance acceptance-m06 US-065 PERF-04 PERF-03 PLAT-08
// @setups dedicated-late-cba dedicated-late-cba-ace
// @timeout 300
//
// US-065 criterion 3, "a joining player receives each rope as one entry", and PERF-04: "with its
// state; there is no broadcast of all ropes at once, and a removed rope leaves nothing in the join
// queue". p1 puts up three long ropes on M00's face at x 97, 100 and 103, takes the middle one down
// again, and p2 joins. Then p2 reads two ropes, each in the state the server has it in (M03's
// "state"), draws each once, no more than 100 pieces of the game's rope model within 0.9 m of its
// line and one hook on its lip, and draws nothing where the middle one hung. On p1 no agh_ropeUp is
// raised from the moment before p2 joins until it has drawn the ropes. The join queue itself no
// command reads, so it is held by what a joining player gets.

private _m6 = call skd_lib_acceptance_m06;
private _m3 = call skd_lib_acceptance_m03;
if ("p2" in (call skd_fnc_machines)) then { ["p2"] call skd_fnc_leave };
call (_m6 get "cleanup");
private _top = call ((call skd_lib_acceptance_m00) get "scene");
[_top, [97, 100, 103]] call (_m6 get "ropes");
["p1", {
    private _a = (allMissionObjects "agh_anchor") select { abs (((getPosASL _x) select 0) - 100) < 1 };
    player setPosASL [100, 123.5, getTerrainHeightASL [100, 123.5]];
    [player, _a select 0] call agh_fnc_retrieve;
    true
}] call skd_fnc_on;
["server", { count (allMissionObjects "agh_anchor") }, "==", 2, "p1 takes the middle rope down", 10] call skd_fnc_expectOn;
["p1", "agh_ropeUp"] call skd_fnc_record;
private _heard = count (["p1", "agh_ropeUp"] call skd_fnc_events);

["p2"] call skd_fnc_join;
["p2", { count (allMissionObjects "agh_anchor") >= 2 && { (allMissionObjects "agh_anchor") findIf { (_x getVariable ["agh_ropeDrawn", []]) isEqualTo [] } < 0 } }, "p2 draws the ropes after it joins", 30] call skd_fnc_waitUntil;

["p2 has each rope once, as the server has it", {
    params ["_m3"];
    private _anchors = ["server", { allMissionObjects "agh_anchor" }] call skd_fnc_on;
    [["p2", { count (allMissionObjects "agh_anchor") }] call skd_fnc_on, "==", 2, "p2 has two ropes"] call skd_fnc_expect;
    {
        private _s = [_x] call (_m3 get "srvState");
        ["p2", { _this call ((call skd_lib_acceptance_m03) get "state") }, "==", _s, "p2 reads the rope as the server has it", 5, [_x]] call skd_fnc_expectOn;
    } forEach _anchors;
    private _d = ["p2", {
        [97, 100, 103] apply {
            private _x0 = _x;
            private _near = (allSimpleObjects []) select { private _p = getPosASL _x; abs ((_p select 0) - _x0) < 0.9 && { (_p select 1) > 110 } && { (_p select 1) < 127 } };
            [{ "rope.p3d" in toLower ((getModelInfo _x) select 1) } count _near, { "hook_bare" in toLower ((getModelInfo _x) select 0) } count _near]
        }
    }] call skd_fnc_on;
    ["p2 near x 97, 100 and 103: [pieces of rope, hooks on the lip]", _d] call skd_fnc_evidence;
    {
        [(_x select 0) > 30 && { (_x select 0) <= 100 }, "==", true, format ["p2 draws the rope once, %1 pieces", _x select 0]] call skd_fnc_expect;
        [_x select 1, "==", 1, "p2 draws one hook on its lip"] call skd_fnc_expect;
    } forEach [_d select 0, _d select 2];
    [_d select 1, "==", [0, 0], "p2 draws nothing of the rope that was taken down"] call skd_fnc_expect;
}, [_m3]] call skd_fnc_step;

private _again = (["p1", "agh_ropeUp"] call skd_fnc_events) select [_heard, 100];
["agh_ropeUp on p1 from p2's join on", _again apply { _x get "args" }] call skd_fnc_evidence;
[_again, "==", [], "no rope is announced to p1 again as p2 joins"] call skd_fnc_expect;
