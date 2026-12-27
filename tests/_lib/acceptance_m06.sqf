// SPDX-License-Identifier: GPL-2.0-or-later
// The test developer's helpers of M06, compiled on every machine as skd_lib_acceptance_m06.
// `call skd_lib_acceptance_m06` returns a HashMap of code. Written from the contract alone:
// spec/07-tech-stack.md, section 6, docs/multiplayer.md, docs/placed-rope.md, docs/thrown-hook.md
// and the stories (tests/acceptance/docs/m06-suite.md says how the suite reads a frame's cost,
// stalls a machine and blocks a call).
//
// The scene is M00's (skd_lib_acceptance_m00): a face 18 m high at [100, 130], its south face the
// plane y = 124.75. "ropes" hangs long ropes along it, PERF-05's 20 at "XS". Keys marked (body) run in a
// check's body; (server) on the server; (any) on any machine.

private _m = createHashMap;

// Where PERF-05's 20 ropes hang along the face, 0.5 m apart, x 95.25 to 104.75.
_m set ["XS", [95.25, 95.75, 96.25, 96.75, 97.25, 97.75, 98.25, 98.75, 99.25, 99.75, 100.25, 100.75, 101.25, 101.75, 102.25, 102.75, 103.25, 103.75, 104.25, 104.75]];

// (body) The cleanups: on p1 the meter, the logs and the stalls end and p1 lets go; on the server
// the stalls end, the functions "block" and "time" took come back, and every rope, missed hook and
// loose rope goes, the missed hooks the ropes leave (ROPE-07) with them, watched for 3 s.
_m set ["cleanup", {
    {
        [{
            call ((call skd_lib_acceptance_m06) get "meterStop");
            call ((call skd_lib_acceptance_m06) get "stallStop");
            if (hasInterface) then {
                call ((call skd_lib_acceptance_m02) get "logStop");
                if ((player getVariable ["agh_climbState", "OFF"]) isNotEqualTo "OFF") then { [player] call agh_fnc_letGo };
            };
        }, [], _x] call skd_fnc_cleanup;
    } forEach (call ((call skd_lib_acceptance_m03) get "players"));
    [{
        call ((call skd_lib_acceptance_m06) get "stallStop");
        call ((call skd_lib_acceptance_m06) get "giveBack");
        call ((call skd_lib_acceptance_m06) get "clear");
    }, [], "server"] call skd_fnc_cleanup;
}];

// (server) Takes down every rope, and deletes every missed hook with its loose rope, those the
// broken ropes leave within 3 s among them, but none that falls from a rope put up since.
_m set ["clear", {
    private _at = (allMissionObjects "agh_anchor") apply { getPosASL _x };
    { deleteVehicle _x } forEach ((allMissionObjects "agh_anchor") + (allMissionObjects "agh_hook_holder"));
    if (_at isEqualTo []) exitWith { true };
    [_at] spawn {
        params ["_at"];
        private _t = diag_tickTime;
        waitUntil {
            {
                private _h = _x;
                if ((_at findIf { (_x distance2D _h) < 2.5 }) >= 0) then { deleteVehicle _h };
            } forEach (allMissionObjects "agh_hook_holder");
            diag_tickTime - _t > 3
        };
    };
    true
}];

// (body) p1 puts up long ropes on M00's face at the x of _xs (XS by default), one after the other
// by agh_fnc_placeHook from the top, as the place action does. Returns their anchors.
_m set ["ropes", {
    params ["_top", ["_xs", (call skd_lib_acceptance_m06) get "XS"]];
    {
        private _n = ["server", { count (allMissionObjects "agh_anchor") }] call skd_fnc_on;
        ["p1", {
            params ["_x", "_top"];
            player setVelocity [0, 0, 0];
            player setDir 180;
            player setPosASL [_x, 125.6, _top];
            call ((call skd_lib_acceptance_m00) get "kit")
        }, [_x, _top]] call skd_fnc_on;
        ["server", { params ["_u", "_x", "_top"]; ((getPosASL _u) distance [_x, 125.6, _top]) < 0.3 && { "agh_placed_long" in items _u } }, "the server has p1 at the lip with the hook", 5, [["p1"] call skd_fnc_player, _x, _top]] call skd_fnc_waitUntil;
        ["p1", { [player, "agh_placed_long"] call agh_fnc_placeHook; true }] call skd_fnc_on;
        ["server", { count (allMissionObjects "agh_anchor") > (_this select 0) }, format ["the rope at x %1 is up", _x], 5, [_n]] call skd_fnc_waitUntil;
    } forEach _xs;
    ["p1", { (allMissionObjects "agh_anchor") findIf { (_x getVariable ["agh_ropeDrawn", []]) isEqualTo [] } < 0 }, "p1 draws every rope", 15] call skd_fnc_waitUntil;
    ["server", { allMissionObjects "agh_anchor" }] call skd_fnc_on
}];

// (body) p1, healed, stands at the foot of the rope _anchor at _x along the face and gets on it by
// agh_fnc_getOn, as the action does for the rope it offers.
_m set ["getOn", {
    params ["_anchor", "_x"];
    ["p1", { call ((call skd_lib_acceptance_m00) get "heal"); call ((call skd_lib_acceptance_m02) get "rested") }] call skd_fnc_on;
    ["p1", [_x, 123.5, getTerrainHeightASL [_x, 123.5]], 0] call skd_fnc_place;
    ["p1", { call ((call skd_lib_acceptance_m00) get "standing") && { vectorMagnitude velocity player < 0.05 } }, "p1 stands still at the rope", 15] call skd_fnc_waitUntil;
    ["p1", { [player, _this select 0] call agh_fnc_getOn; true }, [_anchor]] call skd_fnc_on;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "in", ["HOLDING", "AT_END"], "p1 holds the rope", 10] call skd_fnc_expectOn;
}];

// (any) Keeps this machine busy until its tick is _until, within the frame. The engine ends an
// unscheduled while loop after 10,000 rounds, a few milliseconds, so this counts with for.
_m set ["busy", {
    params ["_until"];
    for "_i" from 1 to 100000 do {
        if (diag_tickTime >= _until) exitWith {};
        for "_j" from 1 to 200 do {};
    };
    true
}];

// (any) Starts metering this machine's frames: in acc_m06_ticks the tick of each frame, at most
// 20000. With _hold above 0, s, each frame is held that long by a handler of the check's own, so a
// display that caps the frame rate hides no cost: a frame's time is then the hold and the frame's
// own work.
_m set ["meter", {
    params [["_hold", 0]];
    call ((call skd_lib_acceptance_m06) get "meterStop");
    acc_m06_ticks = [];
    acc_m06_hold = _hold;
    acc_m06_busy = (call skd_lib_acceptance_m06) get "busy";
    acc_m06_meterEh = addMissionEventHandler ["EachFrame", {
        private _t = diag_tickTime;
        if (count acc_m06_ticks < 20000) then { acc_m06_ticks pushBack _t };
        if (acc_m06_hold > 0) then { [_t + acc_m06_hold] call acc_m06_busy };
    }];
    true
}];
_m set ["meterStop", {
    if (!isNil "acc_m06_meterEh") then { removeMissionEventHandler ["EachFrame", acc_m06_meterEh] };
    acc_m06_meterEh = nil;
    true
}];

// (any) The mean frame between the ticks _t0 and _t1, ms, and the frames counted: [ms, frames].
_m set ["mean", {
    params ["_t0", ["_t1", 1e12]];
    private _r = acc_m06_ticks select { _x >= _t0 && { _x <= _t1 } };
    if (count _r < 2) exitWith { [-1, count _r] };
    [1000 * ((_r select (count _r - 1)) - (_r select 0)) / (count _r - 1), count _r - 1]
}];

// (any) The frames between the ticks _t0 and _t1, ms: [the median frame, the mean of the _k longest
// frames, the longest, frames counted, the 12 longest, the mean of the middle three quarters]. What
// runs in every frame shows in the mean of the middle frames, which leaves out the eighth longest and
// the eighth shortest and reads finer than the clock's step of about 1 ms, where a median is a whole
// step; what runs now and then, _k times in that span, shows in the longest frames.
_m set ["spread", {
    params ["_t0", "_t1", "_k"];
    private _r = acc_m06_ticks select { _x >= _t0 && { _x <= _t1 } };
    private _d = [];
    for "_i" from 1 to (count _r - 1) do { _d pushBack (1000 * ((_r select _i) - (_r select (_i - 1)))) };
    if (count _d < _k + 2) exitWith { [-1, -1, -1, count _d] };
    _d sort false;
    private _sum = 0;
    for "_i" from 0 to (_k - 1) do { _sum = _sum + (_d select _i) };
    private _cut = floor ((count _d) / 8);
    private _mid = _d select [_cut, (count _d) - 2 * _cut];
    private _all = 0;
    { _all = _all + _x } forEach _mid;
    [_d select (floor ((count _d) / 2)), _sum / _k, _d select 0, count _d, _d select [0, 12], _all / (count _mid)]
}];

// (body) The mean frame of _who over the next _secs s, metered already: [ms, frames].
_m set ["over", {
    params ["_secs", ["_who", "p1"]];
    private _t = [_who, { diag_tickTime }] call skd_fnc_on;
    [_who, { diag_tickTime > (_this select 0) + (_this select 1) }, format ["%1 s of frames pass on %2", _secs, _who], _secs + 15, [_t, _secs]] call skd_fnc_waitUntil;
    [_who, { _this call ((call skd_lib_acceptance_m06) get "mean") }, [_t, _t + _secs]] call skd_fnc_on
}];

// (any) Holds one frame of this machine _long s in every _every s, from now on: a server under
// load, or a game that stutters. acc_m06_stalls counts the frames it held at least that long.
_m set ["stall", {
    params [["_long", 0.3], ["_every", 1]];
    call ((call skd_lib_acceptance_m06) get "stallStop");
    acc_m06_stalls = 0;
    acc_m06_busy = (call skd_lib_acceptance_m06) get "busy";
    acc_m06_stallNext = diag_tickTime + _every;
    acc_m06_stallEh = addMissionEventHandler ["EachFrame", {
        _thisArgs params ["_long", "_every"];
        private _t = diag_tickTime;
        if (_t < acc_m06_stallNext) exitWith {};
        [_t + _long] call acc_m06_busy;
        if (diag_tickTime - _t >= 0.95 * _long) then { acc_m06_stalls = acc_m06_stalls + 1 };
        acc_m06_stallNext = diag_tickTime + _every;
    }, [_long, _every]];
    true
}];
_m set ["stallStop", {
    if (!isNil "acc_m06_stallEh") then { removeMissionEventHandler ["EachFrame", acc_m06_stallEh] };
    acc_m06_stallEh = nil;
    missionNamespace getVariable ["acc_m06_stalls", 0]
}];

// (server) Blocks the remote calls of the functions _names: on this machine each does nothing but
// count the call in acc_m06_blocked, as a call a whitelist or BattlEye stops never runs here. The
// function comes back with "giveBack". Returns whether every one is blocked.
_m set ["block", {
    params ["_names"];
    if (isNil "acc_m06_taken") then { acc_m06_taken = createHashMap };
    acc_m06_blocked = createHashMap;
    {
        if !(_x in acc_m06_taken) then { acc_m06_taken set [_x, missionNamespace getVariable _x] };
        acc_m06_blocked set [_x, 0];
        missionNamespace setVariable [_x, compile format ["acc_m06_blocked set ['%1', (acc_m06_blocked get '%1') + 1]; nil", _x]];
    } forEach _names;
    (_names findIf { (str (missionNamespace getVariable _x)) isEqualTo (str (acc_m06_taken get _x)) }) < 0
}];

// (any) Times each run of the function _name on this machine: acc_m06_times holds [name, ms,
// what agh_decided said meanwhile, ms until it said it or -1]. The function itself runs as it is, in the same call. It comes
// back with "giveBack". With _runs above 1, for a function that only answers and changes nothing,
// it runs that many times in the call and its ms are the mean of them: the game's clock moves in
// steps of about 1 ms, too coarse for one run.
_m set ["time", {
    params ["_name", ["_runs", 1]];
    if (isNil "acc_m06_taken") then { acc_m06_taken = createHashMap };
    if (isNil "acc_m06_times") then { acc_m06_times = [] };
    if (isNil "acc_m06_decidedEh") then {
        acc_m06_decided = [];
        acc_m06_decidedEh = ["agh_decided", { if (count _this > 0) then { acc_m06_decided = _this; acc_m06_decidedAt = diag_tickTime } }] call CBA_fnc_addEventHandler;
    };
    if !(_name in acc_m06_taken) then { acc_m06_taken set [_name, missionNamespace getVariable _name] };
    missionNamespace setVariable [_name, compile format ["
        acc_m06_decided = []; acc_m06_decidedAt = -1;
        private _acc_t = diag_tickTime;
        for '_acc_i' from 2 to %2 do { (+_this) call (acc_m06_taken get '%1') };
        private _acc_r = _this call (acc_m06_taken get '%1');
        acc_m06_times pushBack ['%1', 1000 * (diag_tickTime - _acc_t) / %2, +acc_m06_decided, if (acc_m06_decidedAt < 0) then { -1 } else { 1000 * (acc_m06_decidedAt - _acc_t) }];
        if (isNil '_acc_r') then { nil } else { _acc_r }
    ", _name, _runs]];
    true
}];

// (server) Puts back every function "block" and "time" took.
_m set ["giveBack", {
    if (!isNil "acc_m06_taken") then { { missionNamespace setVariable [_x, _y] } forEach acc_m06_taken };
    acc_m06_taken = nil;
    acc_m06_times = nil;
    if (!isNil "acc_m06_decidedEh") then { ["agh_decided", acc_m06_decidedEh] call CBA_fnc_removeEventHandler; acc_m06_decidedEh = nil };
    true
}];

// (any) What runs each frame, or waits to, on this machine: [the per-frame handlers of CBA, the
// mission's EachFrame, Draw3D and Draw2D handlers, the scheduled scripts whose name or file is the
// mod's].
_m set ["running", {
    private _all = diag_allMissionEventHandlers;
    private _n = { private _i = _all find _this; if (_i < 0) then { 0 } else { _all select (_i + 1) } };
    [
        count (CBA_common_perFrameHandlerArray select { !isNil "_x" && { _x isNotEqualTo [] } }),
        "EachFrame" call _n,
        "Draw3D" call _n,
        "Draw2D" call _n,
        diag_activeSQFScripts select { "agh" in toLower ((_x select 0) + (_x select 1)) } apply { _x select 0 }
    ]
}];

// (any) Every variable of the mod on the objects _objs, as text, but what each machine draws for
// itself (agh_ropeDrawn): what the mod could have sent about them.
_m set ["vars", {
    params ["_objs"];
    _objs apply {
        private _o = _x;
        private _v = (allVariables _o) select { ("agh_" in _x) && { _x isNotEqualTo "agh_ropedrawn" } };
        _v sort true;
        str (_v apply { [_x, _o getVariable _x] })
    }
}];

// (p1) From M02's log since tick _t0: [frames, frames off the rope, the climb states seen, feet
// at the start, the lowest, the highest and the last feet, m ASL, frames of 0.25 s or longer].
_m set ["ridden", {
    params ["_t0"];
    private _r = [_t0] call ((call skd_lib_acceptance_m02) get "since");
    private _z = _r apply { (_x select 2) select 2 };
    private _s = _r apply { _x select 1 };
    private _long = 0;
    for "_i" from 1 to (count _r - 1) do { if (((_r select _i) select 0) - ((_r select (_i - 1)) select 0) >= 0.25) then { _long = _long + 1 } };
    [count _r, { !(_x select 5) || { (_x select 1) isEqualTo "OFF" } } count _r, _s arrayIntersect _s, _z select 0, selectMin _z, selectMax _z, _z select (count _z - 1), _long]
}];

// (body) p1, on the rope, climbs up _up s with the climb key and down _down s, both logged.
// Returns "ridden".
_m set ["upAndDown", {
    params ["_up", "_down"];
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    {
        _x params ["_key", "_secs"];
        private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
        ["p1", { diag_tickTime > (_this select 0) + (_this select 1) }, format ["%1 is held %2 s", _key, _secs], _secs + 15, [_t, _secs]] call skd_fnc_waitUntil;
        ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
    } forEach [["agh_climbUp", _up], ["agh_climbDown", _down]];
    private _r = ["p1", { _this call ((call skd_lib_acceptance_m06) get "ridden") }, [_t0]] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m02) get "logStop") }] call skd_fnc_on;
    _r
}];

_m
