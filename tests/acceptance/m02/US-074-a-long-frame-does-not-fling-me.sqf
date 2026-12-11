// @check US-074 On a dedicated server the server and hc1 draw a swing whose climber's game holds one frame half a second without a jump
// @tags acceptance US-074 MP-06 M02-007 DEF-08
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120
//
// US-074 criterion 3 and MP-06 from the machines this machine runs (a second player waits on
// DEF-07). It waits on DEF-08 (plan/deferred/08-a-held-frame-just-over-the-jump-bar.md), so it
// carries DEF-08 and not acceptance-m02: G6 leaves it out, and `--tag DEF-08` runs it for DEF-08's
// acceptance criterion 1 (spec/07-tech-stack.md, section 6.7, "The filter"). Criteria 1 and 2 are
// acceptance/m02/US-074-1-2-a-long-frame-moves-me-no-further.
// p1 hangs with 6 m of rope above its hands and pushes off; 0.4 s later, swinging out, one frame
// on its machine is held 0.5 s (an EachFrame handler that waits). The server and hc1 draw the
// hitched swing with no change of a frame's step over 0.1 m, SPK-08's "without jumps"
// (tests/acceptance/docs/m02-suite.md, "Climbing and reading a swing").

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];
private _unit = ["p1"] call skd_fnc_player;
[_top - 6 - 1.6] call (_acc get "holdAt");

["a half-second frame mid-swing, as the server and hc1 draw it", {
    params ["_unit"];
    private _watchers = ["server", "hc1"];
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
        [((_rows select _i) select 0) - ((_rows select (_i - 1)) select 0), count (_rows select { !(_x select 5) })]
    }, [_t0]] call skd_fnc_on;
    ["the long frame on p1: [its time, frames off the rope]", _r] call skd_fnc_evidence;
    [count _r, ">", 0, "the log holds the long frame"] call skd_fnc_expect;
    [_r select 0, ">=", 0.45, "one frame took half a second"] call skd_fnc_expect;
    private _w = _watchers apply { [_x, { call ((call skd_lib_acceptance_m02) get "watchStop") }] call skd_fnc_on };
    ["the watchers server, hc1: [largest change of a frame's step, largest step, moving frames, fps]", _w] call skd_fnc_evidence;
    { [(_x select 0), "<=", 0.1, format ["%1 draws the hitched swing without a jump", _watchers select _forEachIndex]] call skd_fnc_expect } forEach _w;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
}, [_unit]] call skd_fnc_step;
