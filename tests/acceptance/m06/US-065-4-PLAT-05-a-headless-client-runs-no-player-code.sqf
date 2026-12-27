// @check US-065-4 While p1 throws a hook that misses, puts a rope up and climbs it, the headless client runs no more than before, draws no hook and no rope, has no action or key of the mod and raises none of its player events
// @tags acceptance acceptance-m06 US-065 PLAT-05 PLAT-01
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// US-065 criterion 4 and PLAT-05. That its requests are dropped is held by
// acceptance/m03/AUTH-02-a-headless-client-s-requests-are-dropped. hc1 is read before p1 does
// anything and at each moment after: what it runs (acceptance_m06, "running"), the objects a
// machine with a player draws for itself (agh_hook_flying; simple objects of the game's rope model
// or the bare hook; RopeSegment), and the points of agh_ropeDrawn. The events spec/07-tech-stack.md,
// section 6.6, raises on "every machine with a player", agh_ropeUp, agh_ropeDown and
// agh_holderChanged, are recorded on hc1 throughout, and on p1, where they are raised.

private _m6 = call skd_lib_acceptance_m06;
private _m3 = call skd_lib_acceptance_m03;
call (_m6 get "cleanup");
private _read = {
    ["hc1", {
        [
            call ((call skd_lib_acceptance_m06) get "running"),
            count (allMissionObjects "agh_hook_flying"),
            { private _p = toLower ((getModelInfo _x) select 1); "rope.p3d" in _p || { "hook_bare" in _p } } count (allSimpleObjects []),
            { (_x getVariable ["agh_ropeDrawn", []]) isNotEqualTo [] } count (allMissionObjects "agh_anchor")
        ]
    }] call skd_fnc_on
};
["server", "agh_decided"] call skd_fnc_record;
private _events = ["agh_ropeUp", "agh_ropeDown", "agh_holderChanged"];
{ private _e = _x; { [_x, _e] call skd_fnc_record } forEach ["hc1", "p1"] } forEach _events;
private _before = call _read;

// hc1 counts, in each frame, the hooks in flight it has.
["hc1", { acc_m06_flown = 0; acc_m06_flownEh = addMissionEventHandler ["EachFrame", { acc_m06_flown = acc_m06_flown max (count (nearestObjects [[100, 85, 0], ["agh_hook_flying"], 60])) }]; true }] call skd_fnc_on;
[{ if (!isNil "acc_m06_flownEh") then { removeMissionEventHandler ["EachFrame", acc_m06_flownEh]; acc_m06_flownEh = nil } }, [], "hc1"] call skd_fnc_cleanup;
["p1", [100, 95, getTerrainHeightASL [100, 95]], 180] call skd_fnc_place;
["p1", "agh_hook_short", [100, 80, getTerrainHeightASL [100, 80]]] call ((call skd_lib_acceptance_m01) get "throw");
["server", { (allMissionObjects "agh_hook_holder") findIf { _x getVariable ["agh_hook_laid", false] } >= 0 }, "the missed hook lies, laid", 20] call skd_fnc_waitUntil;
private _flown = ["hc1", { removeMissionEventHandler ["EachFrame", acc_m06_flownEh]; acc_m06_flownEh = nil; acc_m06_flown }] call skd_fnc_on;
private _missed = call _read;

(call (_m3 get "rope")) params ["_top", "_anchor"];
[] call (_m3 get "getOnFoot");
["p1", { [player, "up"] call agh_fnc_setClimbInput; true }] call skd_fnc_on;
[3] call (_m3 get "pass");
private _climbing = call _read;
["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;

private _raised = ["hc1", "p1"] apply { private _w = _x; _events apply { count ([_w, _x] call skd_fnc_events) } };
private _has = ["hc1", {
    [
        hasInterface,
        if (isNull player) then { [] } else { ((actionIDs player) apply { (player actionParams _x) select 0 }) select { _x in ["Place hook (15 m)", "Place hook (30 m)", "Get on rope", "Retrieve rope", "Let go of the rope"] } },
        !isNil { ["Grappling hooks", "agh_letGo"] call CBA_fnc_getKeybind }
    ]
}] call skd_fnc_on;
["hc1: [what it runs, hooks in flight, rope and hook models drawn, ropes drawn] before, after a miss, while p1 climbs; hooks in flight it had meanwhile; [agh_ropeUp, agh_ropeDown, agh_holderChanged] raised on hc1 and p1; [an interface, the mod's actions, its keys]", [_before, _missed, _climbing, _flown, _raised, _has]] call skd_fnc_evidence;
[_before select [1, 3], "==", [0, 0, 0], "hc1 draws nothing of the mod before"] call skd_fnc_expect;
[_missed, "==", _before, "hc1 runs and draws no more after a hook that missed"] call skd_fnc_expect;
[_climbing, "==", _before, "hc1 runs and draws no more while p1 climbs"] call skd_fnc_expect;
[_flown, "==", 0, "hc1 draws no hook in flight"] call skd_fnc_expect;
[_raised select 0, "==", [0, 0, 0], "none of the players' events is raised on hc1"] call skd_fnc_expect;
[(_raised select 1) select 0, ">", 0, "agh_ropeUp is raised on p1"] call skd_fnc_expect;
[_has, "==", [false, [], false], "hc1 has no interface, no action and no key of the mod"] call skd_fnc_expect;
