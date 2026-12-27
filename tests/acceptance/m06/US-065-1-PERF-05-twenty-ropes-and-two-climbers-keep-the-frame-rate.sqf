// @check US-065-1 With 20 ropes up, the grapple gun's among them, and two players climbing, the server's and each client's average frame rate stay within 15 % of the same mission without ropes
// @tags acceptance acceptance-m06 US-065 PERF-05 PERF-01 PERF-02
// @setups dedicated-two-cba dedicated-two-cba-ace
// @timeout 420
//
// US-065 criterion 1, PERF-05 and the milestone's exit criteria. On M17's scene "wall", a face 9 m
// high, both players stand at its foot, 2 m apart, and each machine's frames are metered 10 s with
// no rope up (acceptance_m06, "meter", nothing held). p1 then puts up 19 long ropes along the lip
// and fires the gun's long hook at it for the 20th, both players get on a rope each, and each
// machine is metered 10 s while both climb up and down by turns of 5 s. Everything goes, and the
// machines are metered 10 s without ropes again, so a session that slows by itself is not laid
// to the ropes. Held on the server, p1 and p2: the frame rate with ropes is at least 85 % of the
// mean of the two without. Both climbers are on their ropes throughout and move over 1 m.
// The three games share one machine, so the absolute rates say nothing of a server of its own.

private _m6 = call skd_lib_acceptance_m06;
private _m17 = call skd_lib_acceptance_m17;
private _m3 = call skd_lib_acceptance_m03;
[["agh_gunhook_long"]] call (_m17 get "begin");
call (_m6 get "cleanup");
(call (_m17 get "wall")) params ["_top", "_fy", "_g"];
private _who = ["server", "p1", "p2"];
private _feet = [["p1", 98.75], ["p2", 100.75]];

// (body) Both players at the foot of the face.
private _stand = {
    { [_x select 0, [_x select 1, 123.5, _this], 0] call ((call skd_lib_acceptance_m17) get "putAt") } forEach [["p1", 98.75], ["p2", 100.75]];
};
// (body) The frame rate of each of _who over 10 s.
private _rates = {
    { [_x, { [0] call ((call skd_lib_acceptance_m06) get "meter") }] call skd_fnc_on } forEach _this;
    private _t = _this apply { [_x, { diag_tickTime }] call skd_fnc_on };
    [10, "server"] call ((call skd_lib_acceptance_m03) get "pass");
    private _r = [];
    {
        private _f = [_x, { _this call ((call skd_lib_acceptance_m06) get "mean") }, [_t select _forEachIndex, (_t select _forEachIndex) + 10]] call skd_fnc_on;
        _r pushBack (1000 / ((_f select 0) max 0.001));
    } forEach _this;
    { [_x, { call ((call skd_lib_acceptance_m06) get "meterStop") }] call skd_fnc_on } forEach _this;
    _r
};

_g call _stand;
private _before = _who call _rates;

["20 ropes go up, the gun's among them", {
    params ["_top", "_fy", "_g"];
    [[104.75, _fy - 10, _g], 0] call ((call skd_lib_acceptance_m17) get "standAt");
    call ((call skd_lib_acceptance_m17) get "load");
    [_top, _fy, 4.75] call ((call skd_lib_acceptance_m17) get "catch");
    ["p1", { player selectWeapon ""; player removeWeapon "agh_gun"; true }] call skd_fnc_on;
    [_top, ((call skd_lib_acceptance_m06) get "XS") select [0, 19]] call ((call skd_lib_acceptance_m06) get "ropes");
    ["server", { [count (allMissionObjects "agh_anchor"), { (_x getVariable ["agh_source", ""]) isEqualTo "gun" } count (allMissionObjects "agh_anchor")] }, "==", [20, 1], "20 ropes are up, one of them the gun's", 5] call skd_fnc_expectOn;
    ["p2", { (allMissionObjects "agh_anchor") findIf { (_x getVariable ["agh_ropeDrawn", []]) isEqualTo [] } < 0 && { count (allMissionObjects "agh_anchor") == 20 } }, "p2 draws every rope", 20] call skd_fnc_waitUntil;
}, [_top, _fy, _g]] call skd_fnc_step;

["both players climb", {
    params ["_g", "_who", "_rates", "_stand", "_before"];
    _g call _stand;
    {
        _x params ["_p", "_x0"];
        [_p, {
            params ["_x0"];
            private _a = (allMissionObjects "agh_anchor") apply { [abs (((getPosASL _x) select 0) - _x0), _x] };
            _a sort true;
            [player, (_a select 0) select 1] call agh_fnc_getOn;
            true
        }, [_x0]] call skd_fnc_on;
        [_p, { player getVariable ["agh_climbState", "OFF"] }, "in", ["HOLDING", "AT_END"], format ["%1 holds a rope", _p], 10] call skd_fnc_expectOn;
        [_p, {
            call ((call skd_lib_acceptance_m02) get "log");
            acc_m06_turn = diag_tickTime;
            acc_m06_up = true;
            [player, "up"] call agh_fnc_setClimbInput;
            acc_m06_climbEh = addMissionEventHandler ["EachFrame", {
                if (diag_tickTime - acc_m06_turn > 5) then { acc_m06_turn = diag_tickTime; acc_m06_up = !acc_m06_up; [player, ["down", "up"] select acc_m06_up] call agh_fnc_setClimbInput };
            }];
            true
        }] call skd_fnc_on;
        [{ if (!isNil "acc_m06_climbEh") then { removeMissionEventHandler ["EachFrame", acc_m06_climbEh]; acc_m06_climbEh = nil } }, [], _p] call skd_fnc_cleanup;
    } forEach [["p1", 98.75], ["p2", 100.75]];
    private _with = _who call _rates;
    private _rode = ["p1", "p2"] apply { [_x, { removeMissionEventHandler ["EachFrame", acc_m06_climbEh]; acc_m06_climbEh = nil; private _r = [0] call ((call skd_lib_acceptance_m06) get "ridden"); [player] call agh_fnc_letGo; _r }] call skd_fnc_on };
    { [_x, { call ((call skd_lib_acceptance_m00) get "landed") }, format ["%1 lands", _x], 15] call skd_fnc_waitUntil } forEach ["p1", "p2"];
    ["server", { call ((call skd_lib_acceptance_m06) get "clear") }] call skd_fnc_on;
    [_who, { (allMissionObjects "agh_anchor") isEqualTo [] }, "==", true, "every rope is gone", 10] call skd_fnc_expectEach;
    [4, "server"] call ((call skd_lib_acceptance_m03) get "pass");
    _g call _stand;
    private _after = _who call _rates;
    ["frames a second on [server, p1, p2]: without ropes, with 20 and two climbing, without again; p1's and p2's climb [frames, frames off the rope, states, feet at the start, lowest, highest, last, long frames]", [_before, _with, _after, _rode]] call skd_fnc_evidence;
    {
        [_x select 1, "==", 0, format ["%1 is on its rope in every frame", ["p1", "p2"] select _forEachIndex]] call skd_fnc_expect;
        [(_x select 5) - (_x select 4), ">", 1, format ["%1 climbs", ["p1", "p2"] select _forEachIndex]] call skd_fnc_expect;
    } forEach _rode;
    {
        private _none = ((_before select _forEachIndex) + (_after select _forEachIndex)) / 2;
        [(_with select _forEachIndex) / _none, ">=", 0.85, format ["%1's frame rate with 20 ropes and two climbing is within 15 %2 of without, %3 against %4", _x, "%", _with select _forEachIndex, _none]] call skd_fnc_expect;
    } forEach _who;
}, [_g, _who, _rates, _stand, _before]] call skd_fnc_step;
