// @check US-003-1 Fired from the ground at an edge within its rope's length, short or long, the hook catches, its rope hangs from the edge as any rope does, and the shooter is tied to it on foot where they stand within a second of the touch
// @tags acceptance acceptance-m17 US-003 GUN-01 GUN-02 GUN-06 ROPE-01 FB-01 M17-002
// @setups sp-cba
// @timeout 240
//
// US-003 criterion 1, with GUN-01, GUN-02, GUN-06, ROPE-01 for a holder on foot and FB-01's
// second. On the "wall" scene p1 stands on the ground south of the 9 m face with the gun in its
// handgun slot and fires at the face 0.3 m below the lip (docs/grapple-gun.md, "Firing"; the
// check aims for the mouse, tests/acceptance/docs/m17-suite.md):
// 1. the short hook from 10 m: the server decides a catch and puts the rope up on the lip,
//    source gun, item agh_gunhook_short, length agh_ropeLengthShort (ROPE-02, GUN-06), the rope
//    count one higher; p1 is its holder on foot, agh_onFoot true, ON_FOOT within 1 s of the
//    hook touching (spec/04, section 1, "The grapple gun as a check times it"), its feet within
//    0.3 m of where they were at the shot; p1's machine draws the rope from the lip straight to
//    its hip and the length left on the ground at its feet (ROPE-01).
// 2. the long hook from 12 m, the same with agh_gunhook_long and agh_ropeLengthLong.
// 3. the short hook from 13 m, which touches about 14 m from the muzzle, within its 15 m: p1 is
//    tied where it stands too, "standing where they stood" (GUN-02), its feet within 0.3 m.
// The key hint is the user's in G7 (hints are not readable from SQF).

private _m17 = call skd_lib_acceptance_m17;
[["agh_gunhook_short", "agh_gunhook_long", "agh_gunhook_short"]] call (_m17 get "begin");
(call (_m17 get "wall")) params ["_top", "_fy", "_g"];
private _unit = ["p1"] call skd_fnc_player;

private _shoot = {
    params ["_mag", "_dist", "_top", "_fy", "_unit", "_label"];
    private _m17 = call skd_lib_acceptance_m17;
    // Every hook but the one to fire waits in the inventory as a placed hook would not: the
    // reload takes the first hook carried, so the others go and come back after.
    ["p1", {
        params ["_mag"];
        acc_m17_kept = (magazines player) select { _x in ["agh_gunhook_short", "agh_gunhook_long"] && { _x isNotEqualTo _mag } };
        { player removeMagazine _x } forEach acc_m17_kept;
        true
    }, [_mag]] call skd_fnc_on;
    [[100, _fy - _dist, getTerrainHeightASL [100, _fy - _dist]], 0] call (_m17 get "standAt");
    ([] call (_m17 get "load")) params [["_in", ""]];
    [_in, "==", _mag, format ["the gun holds the %1 (%2)", _mag, _label]] call skd_fnc_expect;
    ["p1", { { player addMagazine _x } forEach acc_m17_kept; true }] call skd_fnc_on;
    private _count = ["server", { missionNamespace getVariable ["agh_ropeCount", -1] }] call skd_fnc_on;
    ["p1", {
        acc_m17_footAt = -1;
        if (!isNil "acc_m17_watchEh") then { removeMissionEventHandler ["EachFrame", acc_m17_watchEh] };
        acc_m17_watchEh = addMissionEventHandler ["EachFrame", {
            if (acc_m17_footAt < 0 && { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "ON_FOOT" }) then { acc_m17_footAt = diag_tickTime; removeMissionEventHandler ["EachFrame", _thisEventHandler]; acc_m17_watchEh = nil };
        }];
        true
    }] call skd_fnc_on;
    ([_top, _fy] call (_m17 get "catch")) params ["_a", "_shot", "_dec", "_feet"];
    (_shot select 0) params ["", "_origin", "", "_firedMag", "_weapon"];
    [[_weapon, _firedMag], "==", ["agh_gun", _mag], format ["the hook leaves the gun, the %1 it held (%2)", _mag, _label]] call skd_fnc_expect;
    ["p1", { acc_m17_footAt >= 0 }, format ["p1 is ON_FOOT (%1)", _label], 5] call skd_fnc_tryWaitUntil;
    private _at = ["p1", { acc_m17_footAt }] call skd_fnc_on;
    private _touch = (_shot select 1) param [0, -1];
    [format ["%1: the hook touched at, p1 ON_FOOT at (p1's ticks); the muzzle to the touch, m", _label], [_touch, _at, if ((_shot select 1) isEqualTo []) then { -1 } else { _origin distance ((_shot select 1) select 2) }]] call skd_fnc_evidence;
    [_at >= 0 && { _touch >= 0 } && { (_at - _touch) <= 1 }, "==", true, format ["p1 is tied on foot within 1 s of the hook touching (%1): %2 s", _label, _at - _touch]] call skd_fnc_expect;
    private _len = ["server", { [agh_ropeLengthShort, agh_ropeLengthLong] select ((_this select 0) isEqualTo "agh_gunhook_long") }, [_mag]] call skd_fnc_on;
    private _s = ["server", {
        params ["_a"];
        [_a getVariable ["agh_source", ""], _a getVariable ["agh_item", ""], _a getVariable ["agh_length", -1], _a getVariable ["agh_holder", objNull], _a getVariable ["agh_onFoot", false], getPosASL _a, missionNamespace getVariable ["agh_ropeCount", -1]]
    }, [_a]] call skd_fnc_on;
    [format ["%1: the rope on the server [source, item, length, holder, on foot, anchor ASL, rope count]", _label], _s] call skd_fnc_evidence;
    [_s select [0, 2], "==", ["gun", _mag], format ["the rope's source is gun and its item the %1 (%2)", _mag, _label]] call skd_fnc_expect;
    [abs ((_s select 2) - _len), "<", 0.01, format ["the rope is as long as the %1's rope, %2 m (%3)", _mag, _len, _label]] call skd_fnc_expect;
    [_s select [3, 2], "==", [_unit, true], format ["p1 holds the rope on foot (%1)", _label]] call skd_fnc_expect;
    [abs (((_s select 5) select 1) - _fy) < 0.5 && { abs (((_s select 5) select 2) - _top) < 0.5 }, "==", true, format ["the rope hangs from the lip (%1)", _label]] call skd_fnc_expect;
    [_s select 6, "==", _count + 1, format ["the rope count is one higher (%1)", _label]] call skd_fnc_expect;
    ["p1", { [player getVariable ["agh_climbState", "OFF"], player getVariable ["agh_onRope", objNull]] }, "==", ["ON_FOOT", _a], format ["p1's machine has p1 ON_FOOT on the rope (%1)", _label], 3, [_a]] call skd_fnc_expectOn;
    // The rope is drawn once p1's machine has posed it; it is read after p1 has stood a moment.
    ["p1", { call ((call skd_lib_acceptance_m00) get "standing") && { vectorMagnitude velocity player < 0.05 } }, format ["p1 stands still tied (%1)", _label], 10] call skd_fnc_waitUntil;
    private _now = ["p1", { getPosASL player }] call skd_fnc_on;
    [format ["%1: p1's feet at the shot and tied", _label], [_feet, _now]] call skd_fnc_evidence;
    [(_now select [0, 2]) distance2D (_feet select [0, 2]), "<", 0.3, format ["p1 is tied where it stood when it fired (%1)", _label]] call skd_fnc_expect;
    private _bad = ["p1", { _this call ((call skd_lib_acceptance_m17) get "toHip") }, [_a, _unit]] call skd_fnc_on;
    [format ["%1: the rope p1's machine draws", _label], ["p1", { (_this select 0) getVariable ["agh_ropeDrawn", []] }, [_a]] call skd_fnc_on] call skd_fnc_evidence;
    [_bad, "==", [], format ["p1's machine draws the rope from the lip straight to p1's hip, the rest on the ground at its feet (%1)", _label]] call skd_fnc_expect;
    // Off the rope again for the next shot: p1 lets go and the rope is taken down.
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 3, [_a]] call skd_fnc_waitUntil;
    call ((call skd_lib_acceptance_m00) get "takeDown");
};

["the short hook from 10 m", _shoot, ["agh_gunhook_short", 10, _top, _fy, _unit, "short, 10 m"]] call skd_fnc_step;
["the long hook from 12 m", _shoot, ["agh_gunhook_long", 12, _top, _fy, _unit, "long, 12 m"]] call skd_fnc_step;
["the short hook from 13 m, near its rope's reach", _shoot, ["agh_gunhook_short", 13, _top, _fy, _unit, "short, 13 m"]] call skd_fnc_step;
