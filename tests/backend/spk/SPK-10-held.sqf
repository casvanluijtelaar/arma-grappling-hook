// @check SPK-10 The held rope: a climber on ropes of 15 m and 30 m down a straight face climbs, slides, walks the wall, pushes off, holds still and lets go, and the rope swings below the hip, settles and costs what PERF-02 allows
// @tags backend backend-m17 backend-rope SPK-10 ROPE-09 ROPE-10 MP-01 PERF-01 PERF-02
// @setups sp-cba dedicated-hc-cba
// @timeout 600

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// SPK-10 step 3 (plan/implementation-plan.md, section 4), on the stack of skd_lib_backend_rope's scene: p1 is
// the climber, driven by agh_fnc_setClimbInput, agh_fnc_setSideInput and agh_fnc_pushOff on its own machine.
// Each machine that steps the rope (C4) is read: what its entry costs a frame, whether the rope below the hip
// passes through the stack or the ground, how long it takes to be still once the climber rests or leaves, and
// on a dedicated server how far the client's rope lies from the server's (MP-01, half its bar). Every bar
// missed is kept and the last step fails on each, so one run reads all of them.

call skd_lib_backend_rope;
call skd_lib_backend_spk10;
call (bk_rope get "cleanup");
// The rope's physics is off in the build until the user settles SPK-10's fallbacks; this check turns it on
// on every machine and off again however it ends.
{
    [_x, { agh_physLive = true; true }] call skd_fnc_on;
    [{ agh_physLive = false }, [], _x] call skd_fnc_cleanup;
} forEach (call skd_fnc_machines);
private _dedicated = (call skd_fnc_setup) get "mode" == "dedicated";
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _steppers = ["p1"] + (["server"] select { _dedicated });
["all", "agh_refused"] call skd_fnc_record;
bk_missed = [];
private _soft = {
    params ["_got", "_op", "_want", "_what"];
    private _ok = switch (_op) do {
        case "==": { _got isEqualTo _want };
        case "<=": { _got <= _want };
        case "<": { _got < _want };
        default { false };
    };
    if (!_ok) then { bk_missed pushBack [bk_case, _what, _got, _op, _want] };
};

// [anchor] on a machine: [ms a frame on average and at most since the last call, frames, awake, the points].
private _read = {
    params ["_a"];
    private _e = agh_sim get (netId _a);
    if (isNil "_e") exitWith { [-1, -1, 0, false, []] };
    private _out = [(_e get "ms") / ((_e get "frames") max 1), _e get "msMost", _e get "frames", _e get "awake", +((_e get "rope") get "pos")];
    _e set ["ms", 0];
    _e set ["msMost", 0];
    _e set ["frames", 0];
    _out
};

{
    _x params ["_item", "_label"];
    private _a = ["p1", _item, _scene get "onTopA", 180] call (bk_rope get "place");
    private _len = _a getVariable ["agh_length", 0];
    private _stage = {
        params ["_what", "_code"];
        bk_case = format ["%1: %2", _label, _what];
        { [_x, _read, [_a]] call skd_fnc_on } forEach _steppers;
        ["p1", _code, [_p1, _a], 60] call skd_fnc_on;
        private _all = createHashMap;
        {
            private _r = [_x, _read, [_a]] call skd_fnc_on;
            _all set [_x, _r];
            [format ["%1, %2: ms a frame on average, the dearest frame, frames, awake", bk_case, _x], _r select [0, 4]] call skd_fnc_evidence;
            if ((_r select 2) > 0) then {
                [_r select 0, "<", 1.30, format ["a held rope costs %1 under 1.30 ms a frame (PERF-02)", _x]] call _soft;
            };
        } forEach _steppers;
        _all
    };
    [format ["%1: p1 gets on at the top, climbs down 6 m and up 2 m", _label], {
        ["p1", { _this call (call skd_lib_backend_rope get "give") }, [_p1, []]] call skd_fnc_on;
        // From the top: the 15 m rope hangs clear of the ground below the 18.5 m stack.
        ["p1", _scene get "onTopA", 180] call skd_fnc_place;
        ["p1", { _this call agh_fnc_getOn; true }, [_p1, _a]] call skd_fnc_on;
        private _st = ["p1", { params ["_u"]; private _t = diag_tickTime; waitUntil { (_u getVariable ["agh_climbState", "OFF"]) in ["HOLDING", "AT_TOP"] || { diag_tickTime - _t > 10 } }; _u getVariable ["agh_climbState", "OFF"] }, [_p1], 20] call skd_fnc_on;
        ["p1's state after getting on, the refusals", [_st, (["p1", "agh_refused"] call skd_fnc_events) apply { _x get "args" }]] call skd_fnc_evidence;
        [_st in ["HOLDING", "AT_TOP"], "==", true, "p1 holds the rope"] call skd_fnc_expect;
        ["climbing down 6 m", { params ["_u"]; [_u, "down", 6, 20] call (call skd_lib_backend_rope get "climb") }] call _stage;
        ["climbing up 2 m", { params ["_u"]; [_u, "up", 2, 20] call (call skd_lib_backend_rope get "climb") }] call _stage;
    }] call skd_fnc_step;
    [format ["%1: walking the wall, sliding at 3 m/s, pushing off", _label], {
        ["walking the wall for 3 s", { params ["_u"]; [_u, "left"] call agh_fnc_setSideInput; private _g = time; waitUntil { time - _g > 3 }; [_u, "none"] call agh_fnc_setSideInput }] call _stage;
        ["sliding 3 m", { params ["_u"]; [_u, "slide", 3, 10] call (call skd_lib_backend_rope get "climb") }] call _stage;
        ["pushing off", { params ["_u"]; [_u] call agh_fnc_pushOff; private _g = time; waitUntil { time - _g > 3 } }] call _stage;
    }] call skd_fnc_step;
    [format ["%1: holding still, the rope settles within 5 s and lies clear", _label], {
        private _all = ["holding still for 6 s", { params ["_u"]; private _g = time; waitUntil { time - _g > 6 } }] call _stage;
        {
            private _r = _y;
            [_r select 3, "==", false, format ["the rope is still on %1 within 6 s of the climber resting", _x]] call _soft;
            private _hip = ["p1", { private _e = agh_sim get (netId (_this select 0)); if (isNil "_e") then { -1 } else { _e get "hip" } }, [_a]] call skd_fnc_on;
            private _below = (_r select 4) select [(_hip max 0)];
            private _l = [_below, _p1] call (bk_spk10 get "lying");
            [format ["%1, %2: the rope below the hip, [most under a surface, hanging, through, under the ground]", bk_case, _x], _l] call skd_fnc_evidence;
            [_l select 2, "==", 0, format ["below the hip the rope never passes through the stack (%1)", _x]] call _soft;
            [_l select 3, "==", 0, format ["below the hip no point under the ground (%1)", _x]] call _soft;
        } forEach _all;
        if (_dedicated) then {
            private _c = (_all get "p1") select 4;
            private _s = (_all get "server") select 4;
            private _gap = 0;
            { _gap = _gap max (_x distance (_s select _forEachIndex)) } forEach (_c select [0, count _s]);
            [format ["%1: the furthest any point of p1's rope lies from the server's (m)", _label], _gap] call skd_fnc_evidence;
            [_gap, "<=", 0.5, "every point of the client's rope within 0.5 m of the server's (MP-01, half its bar)"] call _soft;
        };
    }] call skd_fnc_step;
    [format ["%1: letting go, the rope settles within 5 s and stops its per-frame script", _label], {
        ["p1", { _this call (call skd_lib_backend_rope get "keepAlive"); _this call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
        {
            private _t = [_x, {
                params ["_a"];
                private _g = time;
                waitUntil { private _e = agh_sim get (netId _a); isNil "_e" || { !(_e get "awake") } || { time - _g > 15 } };
                [time - _g, agh_sim_eh]
            }, [_a], 30] call skd_fnc_on;
            bk_case = format ["%1: letting go", _label];
            [format ["%1, %2: s until still, the per-frame handler then (-1: none)", bk_case, _x], _t] call skd_fnc_evidence;
            [_t select 0, "<=", 5, format ["still within 5 s of the climber leaving (%1)", _x]] call _soft;
        } forEach _steppers;
        ["p1", { params ["_u"]; private _t = diag_tickTime; waitUntil { isTouchingGround _u || { diag_tickTime - _t > 10 } }; true }, [_p1], 20] call skd_fnc_on;
        ["server", { [_this select 0, "retrieved"] call agh_fnc_ropeRemove; true }, [_a]] call skd_fnc_on;
        ["p1", { _this call (call skd_lib_backend_rope get "heal"); true }, [_p1]] call skd_fnc_on;
    }] call skd_fnc_step;
} forEach [["agh_placed_short", "15 m"], ["agh_placed_long", "30 m"]];

["the bars SPK-10 step 3 sets", {
    ["the bars missed: case, bar, reading", bk_missed] call skd_fnc_evidence;
    [count bk_missed, "==", 0, "the held rope meets every bar of SPK-10 step 3"] call skd_fnc_expect;
}] call skd_fnc_step;
