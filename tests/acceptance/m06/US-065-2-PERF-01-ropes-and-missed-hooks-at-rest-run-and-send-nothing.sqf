// @check US-065-2 Ropes nobody is on, and a missed hook's loose rope once it lies still, add no per-frame handler or script on any machine and change nothing the server could send
// @tags acceptance acceptance-m06 US-065 PERF-01 PERF-03 ROPE-11 ROPE-08
// @setups sp-cba dedicated-hc-cba
// @timeout 150
//
// US-065 criterion 2 and PERF-01. Every machine is read with no rope up (acceptance_m06,
// "running": CBA's per-frame handlers, the mission's EachFrame, Draw3D and Draw2D handlers, the
// scheduled scripts of the mod), then p1 puts up three long ropes on M00's face and throws a short
// hook that misses, and once the hook is laid (agh_hook_laid) and p1 draws the ropes each machine
// is read again.
// 1. Each count is as before, on every machine, within 10 s: a handler may take a moment to end.
// 2. For 5 s from then, no variable of the mod changes on any of the anchors, the missed hook or
//    its loose end, on any machine, but what each machine draws for itself: nothing was sent of
//    them. What the engine itself sends of an object at rest a check cannot read (m06-suite.md).
// 3. What a rope is drawn with, on each machine with a player: near the first rope, which hangs
//    2 m from the next, at most 100 pieces of the game's rope model for the 30 m rope, and one
//    hook on its lip.

private _m6 = call skd_lib_acceptance_m06;
private _m3 = call skd_lib_acceptance_m03;
call (_m6 get "cleanup");
private _top = call ((call skd_lib_acceptance_m00) get "scene");
private _who = (call skd_fnc_machines);
if (!(["server", { isDedicated }] call skd_fnc_on)) then { _who = ["p1"] };
["p1", { call ((call skd_lib_acceptance_m00) get "standing") }, "p1 stands", 15] call skd_fnc_waitUntil;
["server", "agh_decided"] call skd_fnc_record;
private _before = _who apply { [_x, { call ((call skd_lib_acceptance_m06) get "running") }] call skd_fnc_on };

[_top, [97, 99, 101]] call (_m6 get "ropes");
["p1", [100, 95, getTerrainHeightASL [100, 95]], 180] call skd_fnc_place;
["p1", "agh_hook_short", [100, 80, getTerrainHeightASL [100, 80]]] call ((call skd_lib_acceptance_m01) get "throw");
["server", { (allMissionObjects "agh_hook_holder") findIf { _x getVariable ["agh_hook_laid", false] } >= 0 }, "the missed hook lies, laid", 20] call skd_fnc_waitUntil;

["nothing runs for them", {
    params ["_who", "_before"];
    {
        [_x, { (call ((call skd_lib_acceptance_m06) get "running")) isEqualTo (_this select 0) }, format ["%1 runs what it ran with no rope", _x], 10, [_before select _forEachIndex]] call skd_fnc_tryWaitUntil;
        private _now = [_x, { call ((call skd_lib_acceptance_m06) get "running") }] call skd_fnc_on;
        [format ["%1: [CBA per-frame handlers, EachFrame, Draw3D, Draw2D, the mod's scripts] with no rope, and with three ropes and a missed hook at rest", _x], [_before select _forEachIndex, _now]] call skd_fnc_evidence;
        [_now, "==", _before select _forEachIndex, format ["ropes and a missed hook at rest add nothing that runs on %1", _x]] call skd_fnc_expect;
    } forEach _who;
}, [_who, _before]] call skd_fnc_step;

["nothing of them is sent", {
    params ["_who"];
    {
        [_x, {
            acc_m06_objs = (allMissionObjects "agh_anchor") + (allMissionObjects "agh_hook_holder") + (allMissionObjects "agh_loose_end");
            acc_m06_vars = [acc_m06_objs] call ((call skd_lib_acceptance_m06) get "vars");
            acc_m06_changes = [];
            acc_m06_varsEh = addMissionEventHandler ["EachFrame", {
                private _v = [acc_m06_objs] call ((call skd_lib_acceptance_m06) get "vars");
                if (_v isNotEqualTo acc_m06_vars && { count acc_m06_changes < 20 }) then { acc_m06_changes pushBack [diag_tickTime, _v]; acc_m06_vars = _v };
            }];
            true
        }] call skd_fnc_on;
    } forEach _who;
    [5] call ((call skd_lib_acceptance_m03) get "pass");
    {
        private _c = [_x, { removeMissionEventHandler ["EachFrame", acc_m06_varsEh]; [count acc_m06_objs, acc_m06_vars, acc_m06_changes] }] call skd_fnc_on;
        [format ["%1: [objects of the mod's watched, their variables, changes in 5 s]", _x], _c] call skd_fnc_evidence;
        [_c select 0, ">=", 5, format ["%1 has three anchors, the missed hook and its loose end", _x]] call skd_fnc_expect;
        [_c select 2, "==", [], format ["nothing of them changes on %1", _x]] call skd_fnc_expect;
    } forEach _who;
}, [_who]] call skd_fnc_step;

["what a rope is drawn with", {
    private _n = ["p1", {
        private _near = (allSimpleObjects []) select { private _p = getPosASL _x; abs ((_p select 0) - 97) < 0.9 && { (_p select 1) < 127 } && { (_p select 1) > 90 } };
        private _hang = (nearestObjects [[97, 124, 9], ["RopeSegment"], 40]) select { abs (((getPosASL _x) select 0) - 97) < 0.9 };
        [
            count (_near select { "rope.p3d" in toLower ((getModelInfo _x) select 1) }),
            count _hang,
            (_near select { "agh" in toLower ((getModelInfo _x) select 1) }) apply { (getModelInfo _x) select 0 }
        ]
    }] call skd_fnc_on;
    ["the first rope on p1: [simple objects of the rope model, RopeSegment objects, the mod's models on the lip]", _n] call skd_fnc_evidence;
    [(_n select 0) + (_n select 1), "<=", 100, "a 30 m rope nobody is on is drawn with at most 100 pieces"] call skd_fnc_expect;
    [(_n select 0) + (_n select 1), ">", 30, "p1 draws the rope"] call skd_fnc_expect;
    [count (_n select 2), "==", 1, "one hook sits on its lip"] call skd_fnc_expect;
}] call skd_fnc_step;
