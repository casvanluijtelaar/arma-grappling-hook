// @check US-011 US-019 US-026 A rope p1 puts up is seen and climbed by p2 of the other side; while p2 is on it p1 is refused to get on and to retrieve it and neither is moved; free again, p1 climbs it, and p2 takes it down
// @tags acceptance acceptance-m03 US-011 US-019 US-026 US-048 ROPE-04 RET-01 RET-02 FB-03 MP-01 MP-03 AUTH-06
// @setups dedicated-two-cba
// @timeout 180

private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
[[100, 125.6, _top]] call ((call skd_lib_acceptance_m02) get "cleanupAt");
([east] call (_m3 get "other")) params ["_who", "_other"];
private _p1 = ["p1"] call skd_fnc_player;
[{ call ((call skd_lib_acceptance_m02) get "unlisten") }, [], "p1"] call skd_fnc_cleanup;

["p2, of the east, sees the rope and gets on", {
    params ["_anchor", "_other", "_m3"];
    ["p2", { str side group player }, "==", "EAST", "p2 plays for the other side", 10] call skd_fnc_expectOn;
    ["p2", { ((_this select 0) getVariable ["agh_ropeDrawn", []]) isNotEqualTo [] }, "p2 draws the rope", 15, [_anchor]] call skd_fnc_waitUntil;
    private _seen = [_anchor, ["p2"]] call (_m3 get "seenAlike");
    [(_seen select 0) select 1, "<", 1, "p2 draws the rope within 1 m of the server's"] call skd_fnc_expect;
    ["p1", [104, 119, getTerrainHeightASL [104, 119]], 0] call skd_fnc_place;
    ["p2"] call (_m3 get "getOnFoot");
    ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", _other, "the server has p2 on the rope", 5, [_anchor]] call skd_fnc_expectOn;
}, [_anchor, _other, _m3]] call skd_fnc_step;

{
    [format ["p1 chooses %1 while p2 is on the rope", _x], {
        params ["_title", "_anchor", "_other", "_p1", "_m3"];
        private _b = _m3 get "BESIDE";
        ["p1", [_b select 0, _b select 1, getTerrainHeightASL _b], 0] call skd_fnc_place;
        private _before = [_anchor] call (_m3 get "srvState");
        ["p1", { call ((call skd_lib_acceptance_m02) get "listen"); [[player]] call ((call skd_lib_acceptance_m03) get "track") }] call skd_fnc_on;
        ["p2", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
        private _t0 = ["p2", { diag_tickTime }] call skd_fnc_on;
        ["p1", _p1, _title, 10] call skd_fnc_useAction;
        ["p1", { count acc_m02_refused > 0 }, "p1's machine is told", 10] call skd_fnc_tryWaitUntil;
        [2] call (_m3 get "pass");
        private _heard = ["p1", { acc_m02_refused apply { _x select 1 } }] call skd_fnc_on;
        private _track = (["p1", { call ((call skd_lib_acceptance_m03) get "trackStop") }] call skd_fnc_on) select 0;
        private _rode = ["p2", { _this call ((call skd_lib_acceptance_m06) get "ridden") }, [_t0]] call skd_fnc_on;
        private _after = [_anchor] call (_m3 get "srvState");
        [format ["%1: refusals; p1 [frames, attached, on a rope, states, moved m]; p2's frames; the rope before, after", _title], [_heard, _track, _rode, _before, _after]] call skd_fnc_evidence;
        [_heard, "==", [[_p1, "taken"]], "p1 is refused once, with taken: Someone is on this rope."] call skd_fnc_expect;
        [_track select [1, 3], "==", [false, false, ["OFF"]], "p1 is never on the rope"] call skd_fnc_expect;
        [_track select 4, "<", 0.3, "p1 is not moved"] call skd_fnc_expect;
        [_rode select 1, "==", 0, "p2 is on the rope in every frame"] call skd_fnc_expect;
        [_after, "==", _before, "the rope stays as it was, with p2 on it"] call skd_fnc_expect;
    }, [_x, _anchor, _other, _p1, _m3]] call skd_fnc_step;
} forEach ["Get on rope", "Retrieve rope"];

["once p2 is off, p1 climbs it and the rope stays", {
    params ["_who", "_anchor", "_other", "_p1", "_top", "_m3"];
    [_who, _other, _anchor] call (_m3 get "otherOff");
    ["p2", { call ((call skd_lib_acceptance_m00) get "landed") }, "p2 lands", 15] call skd_fnc_waitUntil;
    ["p2", [104, 119, getTerrainHeightASL [104, 119]], 0] call skd_fnc_place;
    [_top] call ((call skd_lib_acceptance_m00) get "getOnTop");
    ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", _p1, "the server has p1 on the rope", 5, [_anchor]] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" && { ((getPosASL player) select 2) > (_this select 0) - 0.5 } }, "p1 climbs over onto the top", 20, [_top]] call skd_fnc_waitUntil;
    ["server", { !isNull (_this select 0) && { isNull ((_this select 0) getVariable ["agh_holder", objNull]) } }, "==", true, "the rope stays, and is free", 5, [_anchor]] call skd_fnc_expectOn;
}, [_who, _anchor, _other, _p1, _top, _m3]] call skd_fnc_step;

["p2 takes the rope down", {
    params ["_other", "_m3"];
    private _f = _m3 get "FOOT";
    ["p2", [_f select 0, _f select 1, getTerrainHeightASL _f], 0] call skd_fnc_place;
    ["p2", { player removeMagazines "agh_hook_long"; true }] call skd_fnc_on;
    ["p2", _other, "Retrieve rope", 10] call skd_fnc_useAction;
    ["server", { allMissionObjects "agh_anchor" }, "==", [], "the rope is down", 10] call skd_fnc_expectOn;
    // With no room for it the hook lies at p2's feet (RET-01).
    ["p2", { "agh_hook_long" in magazines player || { ((nearestObjects [player, ["agh_hook_holder", "WeaponHolder", "GroundWeaponHolder", "WeaponHolderSimulated"], 2]) findIf { "agh_hook_long" in ((itemCargo _x) + (magazineCargo _x)) }) >= 0 } }, "==", true, "p2 has the hook, or it lies at its feet", 10] call skd_fnc_expectOn;
}, [_other, _m3]] call skd_fnc_step;
