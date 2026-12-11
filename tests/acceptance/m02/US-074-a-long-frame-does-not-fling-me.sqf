// @check US-074 A half-second frame mid-swing moves p1 no further than 0.05 s of its swing and it swings on; at 20 frames a second the same push off goes as far and comes back as soon as at the machine's own rate; it stays on the rope and a watcher sees no jump
// @tags acceptance acceptance-m02 US-074 CLB-14 MP-06 PERF-03 M02-007
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240
//
// US-074 criteria 1 to 3 (spec/04-functional-requirements.md, section 1, "The climber's swing":
// a frame longer than 0.05 s counts as 0.05 s). p1 hangs with 6 m of rope above its hands.
// 1. It pushes off; 0.4 s later, swinging out, one frame on its machine is held 0.5 s (an
//    EachFrame handler that waits). Over that frame p1's feet move no further than its speed
//    before it times 0.05 s, with 0.03 m for the frame steps around it; it comes back onto the
//    wall and stays on the rope.
// 2. A push off at the machine's own frame rate, then one with every frame held to at least
//    0.05 s (20 frames a second): the second goes out as far as the first within 0.1 m and comes
//    back within 0.2 s of it, each read from the frame p1 starts PUSHING_OFF. The machines here run at 25 to 60 frames a second; 60 is the
//    user's to see in G7 where the machine reaches it.
// 3. On a dedicated server the server and hc1 draw the hitched swing with no change of a frame's
//    step over 0.1 m.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];
private _unit = ["p1"] call skd_fnc_player;
private _dedicated = ["server", { isDedicated }] call skd_fnc_on;
[_top - 6 - 1.6] call (_acc get "holdAt");

["a half-second frame mid-swing", {
    params ["_unit", "_dedicated"];
    private _watchers = if (_dedicated) then { ["server", "hc1"] } else { [] };
    { [_x, { [_this select 0] call ((call skd_lib_acceptance_m02) get "watch") }, [_unit]] call skd_fnc_on } forEach _watchers;
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_pushOff"] call skd_fnc_pressKey;
    ["p1", {
        params ["_t0"];
        acc_m02_hitchAt = _t0 + 0.4;
        acc_m02_hitch = [];
        addMissionEventHandler ["EachFrame", {
            if (diag_tickTime < acc_m02_hitchAt) exitWith {};
            removeMissionEventHandler ["EachFrame", _thisEventHandler];
            private _t = diag_tickTime;
            acc_m02_hitch = [_t];
            // A busy wait: unscheduled code may not suspend, and "for" has no loop limit.
            for "_i" from 0 to 1e9 do { if (diag_tickTime - _t >= 0.5) exitWith {} };
        }];
        true
    }, [_t0]] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 6 }, "the swing ends", 12, [_t0]] call skd_fnc_waitUntil;
    private _r = ["p1", {
        params ["_t0"];
        private _rows = [_t0] call ((call skd_lib_acceptance_m02) get "since");
        private _th = acc_m02_hitch select 0;
        private _i = _rows findIf { (_x select 0) > _th + 0.4 };
        if (_i < 3) exitWith { [] };
        private _a = _rows select (_i - 1); private _b = _rows select _i; private _p = _rows select (_i - 2);
        private _v = ((_a select 2) distance (_p select 2)) / (((_a select 0) - (_p select 0)) max 0.001);
        [(_b select 0) - (_a select 0), (_b select 2) distance (_a select 2), _v, count (_rows select { !(_x select 5) }), [_t0] call ((call skd_lib_acceptance_m02) get "swing")]
    }, [_t0]] call skd_fnc_on;
    ["the long frame: [its time, how far p1 moved in it, p1's speed before, frames off the rope, the swing]", _r] call skd_fnc_evidence;
    [count _r, ">", 0, "the log holds the long frame"] call skd_fnc_expect;
    _r params ["_dt", "_moved", "_v", "_off", "_s"];
    [_dt, ">=", 0.45, "one frame took half a second"] call skd_fnc_expect;
    [_moved, "<=", _v * 0.05 + 0.03, "in the long frame p1 moves no further than 0.05 s of its swing"] call skd_fnc_expect;
    [_s select 3, ">=", 0, "p1 swings on and comes back onto the wall"] call skd_fnc_expect;
    [_off, "==", 0, "p1 stays on the rope"] call skd_fnc_expect;
    if (_dedicated) then {
        private _w = _watchers apply { [_x, { call ((call skd_lib_acceptance_m02) get "watchStop") }] call skd_fnc_on };
        ["the watchers server, hc1: [largest change of a frame's step, largest step, moving frames, fps]", _w] call skd_fnc_evidence;
        { [(_x select 0), "<=", 0.1, format ["%1 draws the hitched swing without a jump", _watchers select _forEachIndex]] call skd_fnc_expect } forEach _w;
    };
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
}, [_unit, _dedicated]] call skd_fnc_step;

["the same push off at the machine's rate and at 20 frames a second", {
    private _acc = call skd_lib_acceptance_m02;
    // Each push off is read from the frame p1 starts PUSHING_OFF, not from the check's press,
    // whose way to p1's machine takes as long as the session's traffic makes it
    // (tests/acceptance/docs/m02-suite.md, "Climbing and reading a swing"). Returns
    // [s from the press to the push off, "swing" from the push off over 6 s].
    private _fromPush = {
        params ["_t"];
        ["p1", {
            params ["_t"];
            private _rows = [_t] call ((call skd_lib_acceptance_m02) get "since");
            private _i = _rows findIf { (_x select 1) isEqualTo "PUSHING_OFF" };
            if (_i < 0) exitWith { [-1, [0, 0, 0, -1]] };
            private _tp = (_rows select _i) select 0;
            [_tp - _t, [_tp, _tp + 6] call ((call skd_lib_acceptance_m02) get "swing")]
        }, [_t]] call skd_fnc_on
    };
    ([[], 6] call (_acc get "push")) params ["_t0"];
    ([_t0] call _fromPush) params ["_late0", "_own"];
    private _fps0 = ["p1", { private _r = [_this select 0] call ((call skd_lib_acceptance_m02) get "since"); (count _r) / ((((_r select (count _r - 1)) select 0) - ((_r select 0) select 0)) max 0.001) }, [_t0]] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
    ["p1", {
        acc_m02_capEh = addMissionEventHandler ["EachFrame", {
            private _t = missionNamespace getVariable ["acc_m02_capLast", diag_tickTime];
            for "_i" from 0 to 1e9 do { if (diag_tickTime - _t >= 0.05) exitWith {} };
            acc_m02_capLast = diag_tickTime;
        }];
        true
    }] call skd_fnc_on;
    [{ if (!isNil "acc_m02_capEh") then { removeMissionEventHandler ["EachFrame", acc_m02_capEh]; acc_m02_capEh = nil } }, [], "p1"] call skd_fnc_cleanup;
    ([[], 6] call (_acc get "push")) params ["_t1"];
    ([_t1] call _fromPush) params ["_late1", "_capped"];
    private _fps1 = ["p1", { private _r = [_this select 0] call ((call skd_lib_acceptance_m02) get "since"); removeMissionEventHandler ["EachFrame", acc_m02_capEh]; acc_m02_capEh = nil; (count _r) / ((((_r select (count _r - 1)) select 0) - ((_r select 0) select 0)) max 0.001) }, [_t1]] call skd_fnc_on;
    ["s from the press to PUSHING_OFF: at the machine's rate; held to 20", [_late0, _late1]] call skd_fnc_evidence;
    ["push off [.., farthest out, s to it, s back, ..] from its start, and frames a second: at the machine's rate; held to 20", [_own, _fps0, _capped, _fps1]] call skd_fnc_evidence;
    [_late0 >= 0 && { _late1 >= 0 }, "==", true, "both push offs start"] call skd_fnc_expect;
    [_fps1, "<=", 21, "the second push off ran at 20 frames a second"] call skd_fnc_expect;
    [abs ((_capped select 1) - (_own select 1)), "<=", 0.1, "at 20 frames a second p1 goes out as far"] call skd_fnc_expect;
    [abs ((_capped select 3) - (_own select 3)), "<=", 0.2, "at 20 frames a second p1 comes back as soon"] call skd_fnc_expect;
}] call skd_fnc_step;
