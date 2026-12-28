// @check US-050 A rope whose anchor is deleted or destroyed under p1 drops it as a let go, goes with its actions and its count, stays down, and leaves its hook at the foot of the face for anyone to take
// @tags acceptance acceptance-m03 US-050 ROPE-07 M03-001
// @setups sp-cba
// @timeout 120
//
// US-050 criteria 1 to 3.

private _m3 = call skd_lib_acceptance_m03;
private _m14 = call skd_lib_acceptance_m14;
[] call (_m14 get "begin");
private _top = call ((call skd_lib_acceptance_m00) get "scene");

{
    [format ["the anchor is %1", _x select 0], {
        params ["_what", "_code", "_top"];
        private _m14 = call skd_lib_acceptance_m14;
        private _g = _top - 18;
        private _a = [[100, 125.6, _top], 180] call (_m14 get "place");
        [_a, 100] call ((call skd_lib_acceptance_m06) get "getOn");
        [_g + 2] call ((call skd_lib_acceptance_m02) get "holdAt");
        private _n = ["server", { missionNamespace getVariable ["agh_ropeCount", 0] }] call skd_fnc_on;
        ["server", _code, [_a]] call skd_fnc_on;
        ["p1", { [player getVariable ["agh_climbState", "OFF"], isNull (player getVariable ["agh_onRope", objNull])] }, "==", ["OFF", true], "p1 falls off the rope", 3] call skd_fnc_expectOn;
        ["p1", { call ((call skd_lib_acceptance_m00) get "landed") && { ((getPosASL player) select 2) < (_this select 0) + 0.3 } }, "p1 lands", 10, [_g]] call skd_fnc_waitUntil;
        ["server", { [allMissionObjects "agh_anchor", missionNamespace getVariable ["agh_ropeCount", 0]] }, "==", [[], _n - 1], "the rope is gone, and the count one lower", 5] call skd_fnc_expectOn;
        ["p1", { ["Get on rope", "Retrieve rope"] select { [_x] call ((call skd_lib_acceptance_m00) get "offered") } }, "==", [], "its actions are gone", 3] call skd_fnc_expectOn;
        ["server", { count (allMissionObjects "agh_hook_holder") == 1 && { vectorMagnitude velocity ((allMissionObjects "agh_hook_holder") select 0) < 0.05 } }, "its hook lies still", 10] call skd_fnc_waitUntil;
        [3] call ((call skd_lib_acceptance_m03) get "pass");
        private _h = ["server", { private _h = (allMissionObjects "agh_hook_holder") select 0; [getPosASL _h, (itemCargo _h) + (magazineCargo _h), count (allMissionObjects "agh_anchor")] }] call skd_fnc_on;
        ["the hook: [place, what is in it, ropes up]", _h] call skd_fnc_evidence;
        [_h select 1, "==", ["agh_placed_long"], "it is the hook p1 placed, there to take"] call skd_fnc_expect;
        [(_h select 0) select 1, "<", 124.75, "it lies out from the wall, in reach"] call skd_fnc_expect;
        [(_h select 0) distance [100, 124.35, _g], "<", 2, "it lies at the anchor's foot"] call skd_fnc_expect;
        [_h select 2, "==", 0, "the rope stays down"] call skd_fnc_expect;
        call (_m14 get "clean");
    }, _x + [_top]] call skd_fnc_step;
} forEach [["deleted", { deleteVehicle (_this select 0); true }], ["destroyed", { (_this select 0) setDamage 1; true }]];
