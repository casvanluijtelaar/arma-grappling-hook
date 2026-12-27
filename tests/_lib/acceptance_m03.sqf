// SPDX-License-Identifier: GPL-2.0-or-later
// The test developer's helpers of M03, compiled on every machine as skd_lib_acceptance_m03.
// `call skd_lib_acceptance_m03` returns a HashMap of code. Written from the contract alone:
// spec/07-tech-stack.md, section 6, docs/multiplayer.md, docs/placed-rope.md, docs/climbing.md
// and the stories (tests/acceptance/docs/m03-suite.md says how the suite shares a rope).
//
// The scene is M00's (skd_lib_acceptance_m00): two VR blocks stacked into a face 18 m high at
// [100, 130], its south face the plane y = 124.75, the rope's line 0.4 m out from the lip.
// "The other" is whoever shares the rope with p1: p2 where a second player is in the game, else
// a soldier made on p1's machine, local to it, as a second player's unit is local to theirs.
// Keys marked (body) run in a check's body; (any) on any machine.

private _m = createHashMap;

// Where the other stands at the rope's foot, and where p1 stands beside it, both in reach.
_m set ["FOOT", [100, 123.5]];
_m set ["BESIDE", [101.2, 123.4]];

// (body) The players in the game: ["p1"], or ["p1", "p2"].
_m set ["players", { (call skd_fnc_machines) select { (_x select [0, 1]) isEqualTo "p" } }];

// (body) The machines that watch without a player: ["server", "hc1"] on a dedicated server with
// a headless client, ["server"] on one without, [] in singleplayer.
_m set ["watchers", {
    if !(["server", { isDedicated }] call skd_fnc_on) exitWith { [] };
    ["server"] + ((call skd_fnc_machines) select { (_x select [0, 2]) isEqualTo "hc" })
}];

// (body) The other, of side _side: [machine, unit]. With p2 in the game, p2 (switched to _side
// when it is not west). Else a soldier made on p1's machine with its AI off, standing at FOOT,
// and the cleanup on p1 that lets it go and deletes it.
_m set ["other", {
    params [["_side", west]];
    if ("p2" in (call skd_fnc_machines)) exitWith {
        if (_side isNotEqualTo west) then {
            ["p2", { [player] joinSilent (createGroup [[west, east, independent] select (_this select 0), true]); str side group player }, [[west, east, independent] find _side]] call skd_fnc_on;
            [{ [player] joinSilent (createGroup [west, true]) }, [], "p2"] call skd_fnc_cleanup;
        };
        ["p2", ["p2"] call skd_fnc_player]
    };
    private _u = ["p1", {
        params ["_i", "_at"];
        // A side does not travel between machines as itself, so its index in [west, east,
        // independent] does.
        private _side = [west, east, independent] select _i;
        private _class = ["B_Soldier_F", "O_Soldier_F", "I_soldier_F"] select _i;
        private _g = createGroup [_side, true];
        private _u = _g createUnit [_class, [_at select 0, _at select 1, 0], [], 0, "CAN_COLLIDE"];
        _u disableAI "MOVE";
        _u disableAI "PATH";
        _u disableAI "FSM";
        _u setDir 0;
        _u setPosASL [_at select 0, _at select 1, getTerrainHeightASL _at];
        acc_m03_others = (missionNamespace getVariable ["acc_m03_others", []]) + [_u];
        // A unit made a moment ago may not have reached the lead machine yet, where it would
        // arrive as a null object for good; its net id resolves once it has.
        netId _u
    }, [[west, east, independent] find _side, (call skd_lib_acceptance_m03) get "FOOT"]] call skd_fnc_on;
    ["server", { !isNull objectFromNetId (_this select 0) }, "the other soldier reaches the lead machine", 10, [_u]] call skd_fnc_waitUntil;
    _u = objectFromNetId _u;
    [{
        {
            if !((_x getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF") then { [_x] call agh_fnc_letGo };
            deleteVehicle _x;
        } forEach (missionNamespace getVariable ["acc_m03_others", []]);
        acc_m03_others = [];
    }, [], "p1"] call skd_fnc_cleanup;
    ["p1", { !isNull (_this select 0) && { local (_this select 0) } }, "the other soldier stands, local to p1's machine", 10, [_u]] call skd_fnc_waitUntil;
    ["p1", _u]
}];

// (body) The other, standing still at _at (FOOT by default), gets on the rope as its own
// machine's get on does (agh_fnc_getOn), and the server has it as the holder.
_m set ["otherOn", {
    params ["_who", "_unit", "_anchor", ["_at", []]];
    if (_at isEqualTo []) then { _at = (call skd_lib_acceptance_m03) get "FOOT" };
    if !([_who, { isPlayer (_this select 0) }, [_unit]] call skd_fnc_on) then {
        [_who, { params ["_u", "_at"]; _u setVelocity [0, 0, 0]; _u setPosASL [_at select 0, _at select 1, getTerrainHeightASL _at]; true }, [_unit, _at]] call skd_fnc_on;
    } else {
        [_who, { call ((call skd_lib_acceptance_m00) get "heal") }] call skd_fnc_on;
        [_who, [_at select 0, _at select 1, getTerrainHeightASL _at], 0] call skd_fnc_place;
    };
    [_who, { [_this select 0, _this select 1] call agh_fnc_getOn; true }, [_unit, _anchor]] call skd_fnc_on;
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) }, "the server has the other as the rope's holder", 10, [_anchor, _unit]] call skd_fnc_waitUntil;
    [_who, { ((_this select 0) getVariable ["agh_climbState", "OFF"]) isNotEqualTo "OFF" }, "the other's machine has it on the rope", 10, [_unit]] call skd_fnc_waitUntil;
}];

// (body) The other lets go (agh_fnc_letGo on its machine), and the server has the rope free.
_m set ["otherOff", {
    params ["_who", "_unit", "_anchor"];
    [_who, { [_this select 0] call agh_fnc_letGo; true }, [_unit]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server has the rope free after the other lets go", 10, [_anchor]] call skd_fnc_waitUntil;
    [_who, { ((_this select 0) getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" }, "the other's machine has it off the rope", 10, [_unit]] call skd_fnc_waitUntil;
}];

// (body) The scene with the long rope placed by p1 from the top, and the cleanups: M00's, and
// M02's from the foot, which tries again while the other still holds the rope. p1 is put back at
// the foot, rested. Returns [top ASL, anchor].
_m set ["rope", {
    private _m0 = call skd_lib_acceptance_m00;
    call (_m0 get "cleanup");
    private _foot = (call skd_lib_acceptance_m03) get "FOOT";
    [[_foot select 0, _foot select 1, getTerrainHeightASL _foot]] call ((call skd_lib_acceptance_m02) get "cleanupAt");
    ["p1", { call ((call skd_lib_acceptance_m02) get "rested") }] call skd_fnc_on;
    private _top = call (_m0 get "scene");
    private _anchor = [_top] call (_m0 get "putUp");
    [_top, _anchor]
}];

// (any) The rope's state as this machine reads it: [anchor not null, holder, length, bottom,
// item, source, facing, agh_ropeCount] (spec/07-tech-stack.md, 6.4).
_m set ["state", {
    params ["_a"];
    [!isNull _a, _a getVariable ["agh_holder", objNull], _a getVariable ["agh_length", -1], _a getVariable ["agh_bottomASL", []], _a getVariable ["agh_item", ""], _a getVariable ["agh_source", ""], _a getVariable ["agh_facing", -1], missionNamespace getVariable ["agh_ropeCount", -1]]
}];

// (body) The server's rope state (above).
_m set ["srvState", {
    params ["_a"];
    ["server", { _this call ((call skd_lib_acceptance_m03) get "state") }, [_a]] call skd_fnc_on
}];

// (body) _s seconds pass on _on's clock.
_m set ["pass", {
    params ["_s", ["_on", "p1"]];
    private _t = [_on, { diag_tickTime }] call skd_fnc_on;
    [_on, { diag_tickTime > (_this select 0) + (_this select 1) }, format ["%1 s pass", _s], _s + 15, [_t, _s]] call skd_fnc_waitUntil;
}];

// (any) Starts logging, each frame on this machine, the units _units: in acc_m03_track,
// [tick, index, position ASL, attached to something, agh_onRope set, agh_climbState], at most
// 30000 rows. agh_climbState is the unit's machine's own, so read it where the unit is local.
_m set ["track", {
    params ["_units"];
    acc_m03_track = [];
    acc_m03_trackUnits = _units;
    if (!isNil "acc_m03_trackEh") then { removeMissionEventHandler ["EachFrame", acc_m03_trackEh] };
    acc_m03_trackEh = addMissionEventHandler ["EachFrame", {
        if (count acc_m03_track < 30000) then {
            {
                acc_m03_track pushBack [diag_tickTime, _forEachIndex, getPosASL _x, !isNull attachedTo _x, !isNull (_x getVariable ["agh_onRope", objNull]), _x getVariable ["agh_climbState", "OFF"]];
            } forEach acc_m03_trackUnits;
        };
    }];
    true
}];

// (any) Ends "track" and returns, per unit: [frames, ever attached, ever agh_onRope, the climb
// states seen, the farthest from its first position, m].
_m set ["trackStop", {
    if (!isNil "acc_m03_trackEh") then { removeMissionEventHandler ["EachFrame", acc_m03_trackEh] };
    acc_m03_trackEh = nil;
    private _out = [];
    for "_i" from 0 to (count acc_m03_trackUnits - 1) do {
        private _rows = acc_m03_track select { (_x select 1) == _i };
        _out pushBack (if (_rows isEqualTo []) then { [0, false, false, [], 0] } else {
            private _p0 = (_rows select 0) select 2;
            private _states = [];
            { _states pushBackUnique (_x select 5) } forEach _rows;
            private _far = 0;
            { _far = _far max ((_x select 2) distance _p0) } forEach _rows;
            [count _rows, (_rows findIf { _x select 3 }) >= 0, (_rows findIf { _x select 4 }) >= 0, _states, _far]
        });
    };
    _out
}];

// (any) Starts logging, each frame on this machine, where it draws _unit: in acc_m03_seen,
// [tick, position ASL (visual)], at most 30000 rows. A watcher's view (MP-06, US-057).
_m set ["watch", {
    params ["_unit"];
    acc_m03_seen = [];
    acc_m03_seenUnit = _unit;
    if (!isNil "acc_m03_seenEh") then { removeMissionEventHandler ["EachFrame", acc_m03_seenEh] };
    acc_m03_seenEh = addMissionEventHandler ["EachFrame", {
        if (count acc_m03_seen < 30000) then { acc_m03_seen pushBack [diag_tickTime, getPosASLVisual acc_m03_seenUnit] };
    }];
    true
}];

// (any) Ends "watch" and reads the climb it logged, one way, _dir 1 up or -1 down:
// [the largest change of a frame's step over the frames it moved faster than 0.3 m/s (SPK-08's
// jump), the farthest it was drawn back against the climb from the farthest it had come (m),
// the height it was drawn moving, from first to last (m), frames, frames a second, where it was
// drawn last (ASL)].
_m set ["watchStop", {
    params ["_dir"];
    if (!isNil "acc_m03_seenEh") then { removeMissionEventHandler ["EachFrame", acc_m03_seenEh] };
    acc_m03_seenEh = nil;
    private _r = acc_m03_seen;
    if (count _r < 3) exitWith { [0, 0, 0, count _r, 0, []] };
    private _big = 0;
    for "_i" from 2 to (count _r - 1) do {
        private _dt = ((_r select _i) select 0) - ((_r select (_i - 1)) select 0);
        private _b = ((_r select _i) select 1) vectorDiff ((_r select (_i - 1)) select 1);
        if (_dt > 0 && { (vectorMagnitude _b) / _dt > 0.3 }) then {
            private _a = ((_r select (_i - 1)) select 1) vectorDiff ((_r select (_i - 2)) select 1);
            _big = _big max (vectorMagnitude (_b vectorDiff _a));
        };
    };
    private _best = _dir * (((_r select 0) select 1) select 2);
    private _back = 0;
    {
        private _z = _dir * ((_x select 1) select 2);
        _best = _best max _z;
        _back = _back max (_best - _z);
    } forEach _r;
    private _span = ((_r select (count _r - 1)) select 0) - ((_r select 0) select 0);
    [_big, _back, (((_r select (count _r - 1)) select 1) select 2) - (((_r select 0) select 1) select 2), count _r, if (_span > 0) then { (count _r) / _span } else { 0 }, (_r select (count _r - 1)) select 1]
}];

// (any) Starts noting, each frame on this machine, each change of the length of rope above the
// hip that the anchor _a carries (agh_rope_above, docs/multiplayer.md): in acc_m03_shares,
// [tick, value].
_m set ["shares", {
    params ["_a"];
    acc_m03_shares = [];
    acc_m03_sharesA = _a;
    acc_m03_sharesLast = _a getVariable ["agh_rope_above", -1];
    if (!isNil "acc_m03_sharesEh") then { removeMissionEventHandler ["EachFrame", acc_m03_sharesEh] };
    acc_m03_sharesEh = addMissionEventHandler ["EachFrame", {
        private _v = acc_m03_sharesA getVariable ["agh_rope_above", -1];
        if (_v isNotEqualTo acc_m03_sharesLast) then { acc_m03_shares pushBack [diag_tickTime, _v]; acc_m03_sharesLast = _v };
    }];
    true
}];

// (any) Ends "shares": [changes, the least time between two, s, the most in any 1 s from one
// of them on, the last value, frames a second of this machine].
_m set ["sharesStop", {
    if (!isNil "acc_m03_sharesEh") then { removeMissionEventHandler ["EachFrame", acc_m03_sharesEh] };
    acc_m03_sharesEh = nil;
    private _r = acc_m03_shares;
    private _least = 1e9;
    for "_i" from 1 to (count _r - 1) do { _least = _least min (((_r select _i) select 0) - ((_r select (_i - 1)) select 0)) };
    private _most = 0;
    {
        private _t = _x select 0;
        _most = _most max ({ (_x select 0) >= _t && { (_x select 0) < _t + 1 } } count _r);
    } forEach _r;
    [count _r, _least, _most, if (_r isEqualTo []) then { -1 } else { (_r select (count _r - 1)) select 1 }, diag_fps]
}];

// (body) _who stands at the rope's foot (FOOT, or _at), healed and still, and chooses
// "Get on rope" in the scroll menu; its machine has it on the rope.
_m set ["getOnFoot", {
    params [["_who", "p1"], ["_at", []]];
    if (_at isEqualTo []) then { _at = (call skd_lib_acceptance_m03) get "FOOT" };
    private _unit = [_who] call skd_fnc_player;
    [_who, { call ((call skd_lib_acceptance_m00) get "heal") }] call skd_fnc_on;
    [_who, { call ((call skd_lib_acceptance_m00) get "standing") && { vectorMagnitude velocity player < 0.05 } }, format ["%1 stands still before it is put at the rope", _who], 15] call skd_fnc_waitUntil;
    [_who, [_at select 0, _at select 1, getTerrainHeightASL _at], 0] call skd_fnc_place;
    [_who, _unit, "Get on rope", 10] call skd_fnc_useAction;
    [_who, { player getVariable ["agh_climbState", "OFF"] }, "in", ["HOLDING", "AT_END"], format ["%1 holds the rope from its foot", _who], 10] call skd_fnc_expectOn;
}];

// (body) p1, on the rope, holds the CBA key _key down for _secs s and lets it go. Returns
// [the climb states p1's machine had meanwhile, the feet before, the feet after, the farthest out
// from the face meanwhile, m].
_m set ["hold", {
    params ["_key", "_secs"];
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
    ["p1", { diag_tickTime > (_this select 0) + (_this select 1) }, format ["%1 is held %2 s", _key, _secs], _secs + 15, [_t0, _secs]] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
    ["p1", {
        params ["_t0"];
        private _r = [_t0] call ((call skd_lib_acceptance_m02) get "since");
        call ((call skd_lib_acceptance_m02) get "logStop");
        private _states = [];
        { _states pushBackUnique (_x select 1) } forEach _r;
        private _out = 0;
        { _out = _out max (124.75 - ((_x select 2) select 1)) } forEach _r;
        [_states, (_r select 0) select 2, (_r select (count _r - 1)) select 2, _out]
    }, [_t0]] call skd_fnc_on
}];

// (body) Every rope action and key, used as a player does, at the rope (anchor _anchor, top
// _top): get on and retrieve offered at the foot; get on from the menu; climb up, climb down,
// slide, move right, move left held; push off and let go pressed; then get on from the top and
// climb over with its key. Returns [[what, held, the reading], ...], held true where the action
// or key did what docs/climbing.md says. Stops at the first step it cannot take on from.
_m set ["everyKey", {
    params ["_top", "_anchor"];
    private _m0 = call skd_lib_acceptance_m00;
    private _m3 = call skd_lib_acceptance_m03;
    private _out = [];
    private _foot = _m3 get "FOOT";
    ["p1", [_foot select 0, _foot select 1, getTerrainHeightASL _foot], 0] call skd_fnc_place;
    { _out pushBack [format ["%1 is offered at the foot", _x], ["p1", { [_this select 0] call ((call skd_lib_acceptance_m00) get "offered") }, format ["%1 is offered", _x], 10, [_x]] call skd_fnc_tryWaitUntil, ""] } forEach ["Get on rope", "Retrieve rope"];
    [] call (_m3 get "getOnFoot");
    _out pushBack ["Get on rope from the menu", true, ""];
    private _r = ["agh_climbUp", 16] call (_m3 get "hold");
    _out pushBack ["climb up key", ("CLIMBING_UP" in (_r select 0)) && { (((_r select 2) select 2) - ((_r select 1) select 2)) > 2 }, _r];
    _r = ["agh_climbDown", 1.5] call (_m3 get "hold");
    _out pushBack ["climb down key", ("CLIMBING_DOWN" in (_r select 0)) && { (((_r select 2) select 2) - ((_r select 1) select 2)) < -0.3 }, _r];
    _r = ["agh_slide", 0.3] call (_m3 get "hold");
    _out pushBack ["slide key", ("SLIDING" in (_r select 0)) && { (((_r select 2) select 2) - ((_r select 1) select 2)) < -0.3 }, _r];
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
    _r = ["agh_moveRight", 2] call (_m3 get "hold");
    _out pushBack ["move right key", ("MOVING_SIDEWAYS" in (_r select 0)) && { (((_r select 2) select 0) - ((_r select 1) select 0)) > 0.2 }, _r];
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 swings back and comes to rest", 30] call skd_fnc_waitUntil;
    _r = ["agh_moveLeft", 2] call (_m3 get "hold");
    _out pushBack ["move left key", ("MOVING_SIDEWAYS" in (_r select 0)) && { (((_r select 2) select 0) - ((_r select 1) select 0)) < -0.2 }, _r];
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 swings back and comes to rest", 30] call skd_fnc_waitUntil;
    private _push = [[], 4] call ((call skd_lib_acceptance_m02) get "push");
    _out pushBack ["push off key", ((_push select 1) select 1) > 0.5, _push select 1];
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 swings back and comes to rest", 30] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    private _off = ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" }, "p1 lets go", 3] call skd_fnc_tryWaitUntil;
    _out pushBack ["let go key", _off, ""];
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server has the rope free", 5, [_anchor]] call skd_fnc_waitUntil;
    [_top] call (_m0 get "getOnTop");
    ["p1", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    private _over = ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" && { ((getPosASL player) select 2) > (_this select 0) - 0.5 } && { call ((call skd_lib_acceptance_m00) get "standing") } }, "p1 climbs over onto the top", 20, [_top]] call skd_fnc_tryWaitUntil;
    _out pushBack ["climb over key at the top", _over, ["p1", { [getPosASL player, player getVariable ["agh_climbState", "OFF"], animationState player] }] call skd_fnc_on];
    _out
}];

// (body) Each machine of _machines draws the rope _anchor within 1 m of the server's rope (MP-01)
// and reads the server's holder: [[machine, apart m, holder as it reads it], ...].
_m set ["seenAlike", {
    params ["_anchor", "_machines"];
    private _pose = ["server", { [_this select 0] call agh_fnc_ropePose }, [_anchor]] call skd_fnc_on;
    _machines apply {
        [_x, [_x, { _this call ((call skd_lib_acceptance_m02) get "apart") }, [_anchor, _pose]] call skd_fnc_on, [_x, { (_this select 0) getVariable ["agh_holder", objNull] }, [_anchor]] call skd_fnc_on]
    }
}];

// (body) p1 holds the rope _anchor above the ground; the rope is broken _how: "server", deleted
// by a script on the server; "client", deleted by a script on p1's machine; "destroyed",
// setDamage 1 on the server. Holds US-050 and ROPE-07 against it: p1 falls as on a let go, off the
// rope within 0.5 s of its machine losing the rope and within 3 s of the break, and lands; the
// server and every player have the count one lower and p1 on no rope within 3 s; agh_ropeDown
// with "broken" reaches every player once; the rope's drawn segments and its actions are gone on
// every player; 5 s later it is still down; and one missed hook holding the rope's item lies
// still on the ground within 2 m across of where the anchor was, out from the lip over the drop,
// with the item in its inventory cargo (taking it up by hand is G7). Returns whether the rope broke ("destroyed" leaves an anchor the engine cannot destroy
// standing: then nothing may change, and it holds that instead).
_m set ["broken", {
    params ["_anchor", "_how"];
    private _m3 = call skd_lib_acceptance_m03;
    private _players = call (_m3 get "players");
    private _p1 = ["p1"] call skd_fnc_player;
    { [_x, "agh_ropeDown"] call skd_fnc_record } forEach _players;
    private _ev0 = _players apply { count ([_x, "agh_ropeDown"] call skd_fnc_events) };
    private _at = ["server", { getPosASL (_this select 0) }, [_anchor]] call skd_fnc_on;
    private _n = ["server", { missionNamespace getVariable ["agh_ropeCount", -1] }] call skd_fnc_on;
    private _holders = ["server", { count (allMissionObjects "agh_hook_holder") }] call skd_fnc_on;
    private _before = [_anchor] call (_m3 get "srvState");
    ["p1", {
        params ["_a"];
        acc_m03_z0 = (getPosASL player) select 2;
        acc_m03_lost = -1; acc_m03_off = -1; acc_m03_anchor = _a;
        acc_m03_ropeDown = -1;
        acc_m03_rdEh = ["agh_ropeDown", { if (acc_m03_ropeDown < 0) then { acc_m03_ropeDown = diag_tickTime } }] call CBA_fnc_addEventHandler;
        acc_m03_brokeEh = addMissionEventHandler ["EachFrame", {
            if (acc_m03_lost < 0 && { isNull acc_m03_anchor || { !alive acc_m03_anchor } || { acc_m03_ropeDown >= 0 } }) then { acc_m03_lost = diag_tickTime };
            if (acc_m03_off < 0
                && { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" }
                && { ((getPosASL player) select 2) < acc_m03_z0 - 0.1 }) then { acc_m03_off = diag_tickTime };
        }];
        call ((call skd_lib_acceptance_m00) get "recStart");
        true
    }, [_anchor]] call skd_fnc_on;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    switch (_how) do {
        case "server": { ["server", { deleteVehicle (_this select 0); true }, [_anchor]] call skd_fnc_on };
        case "client": { ["p1", { deleteVehicle (_this select 0); true }, [_anchor]] call skd_fnc_on };
        case "destroyed": { ["server", { (_this select 0) setDamage 1; true }, [_anchor]] call skd_fnc_on };
    };
    private _t1 = ["p1", { diag_tickTime }] call skd_fnc_on;
    if (_how isEqualTo "destroyed") then {
        ["server", { isNull (_this select 0) || { !alive (_this select 0) } || { (missionNamespace getVariable ["agh_ropeCount", -1]) != (_this select 1) } }, "the anchor is destroyed", 5, [_anchor, _n]] call skd_fnc_tryWaitUntil;
    };
    private _broke = ["server", { isNull (_this select 0) || { !alive (_this select 0) } }, [_anchor]] call skd_fnc_on;
    if (!_broke) exitWith {
        private _after = [_anchor] call (_m3 get "srvState");
        private _dmg = ["server", { [damage (_this select 0), alive (_this select 0)] }, [_anchor]] call skd_fnc_on;
        ["the engine does not destroy the anchor: [damage, alive], the rope before and after", [_dmg, _before, _after]] call skd_fnc_evidence;
        [_after, "==", _before, "a rope whose anchor the engine does not destroy stays as it was"] call skd_fnc_expect;
        ["p1", { removeMissionEventHandler ["EachFrame", acc_m03_brokeEh]; ["agh_ropeDown", acc_m03_rdEh] call CBA_fnc_removeEventHandler; call ((call skd_lib_acceptance_m00) get "recStop"); true }] call skd_fnc_on;
        false
    };
    private _fell = ["p1", { acc_m03_off >= 0 }, "p1 is off the rope and falling", 5] call skd_fnc_tryWaitUntil;
    private _times = ["p1", {
        removeMissionEventHandler ["EachFrame", acc_m03_brokeEh];
        ["agh_ropeDown", acc_m03_rdEh] call CBA_fnc_removeEventHandler;
        [acc_m03_lost, acc_m03_off]
    }] call skd_fnc_on;
    ["the break on p1's clock: [sent, returned], [p1's machine loses the rope, p1 off and falling]", [[_t0, _t1], _times]] call skd_fnc_evidence;
    [_fell, "==", true, "p1 falls off the broken rope"] call skd_fnc_expect;
    [(_times select 1) - (_t0), "<", 3, "p1 is off and falling within 3 s of the break"] call skd_fnc_expect;
    [(_times select 0) >= 0 && { (_times select 1) - (_times select 0) < 0.5 }, "==", true, "p1 is off and falling within 0.5 s of its machine losing the rope, as on a let go"] call skd_fnc_expect;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStop"); call ((call skd_lib_acceptance_m00) get "heal") }] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_onRope", objNull]) }, "==", true, "the server has p1 on no rope", 3, [_p1]] call skd_fnc_expectOn;
    [_players, { missionNamespace getVariable ["agh_ropeCount", -1] }, "==", _n - 1, "the rope count is one lower on every player", 3] call skd_fnc_expectEach;
    ["server", { missionNamespace getVariable ["agh_ropeCount", -1] }, "==", _n - 1, "the rope count is one lower on the server", 3] call skd_fnc_expectOn;
    {
        private _ev = ([_x, "agh_ropeDown"] call skd_fnc_events) select [_ev0 select _forEachIndex, 100];
        private _reasons = _ev apply { (_x get "args") select 1 };
        [format ["agh_ropeDown's arguments on %1", _x], _ev apply { _x get "args" }] call skd_fnc_evidence;
        [_reasons, "==", ["broken"], format ["agh_ropeDown with broken reaches %1 once", _x]] call skd_fnc_expect;
    } forEach _players;
    private _foot = (call skd_lib_acceptance_m03) get "FOOT";
    ["p1", [_foot select 0, _foot select 1, getTerrainHeightASL _foot], 0] call skd_fnc_place;
    [2] call (_m3 get "pass");
    {
        private _left = [_x, {
            private _segs = (allSimpleObjects []) select { (_x distance2D [100, 124.5]) < 6 && { "rope" in toLower ((getModelInfo _x) select 1) } };
            // The hanging part of a held rope is drawn with the game's RopeSegment (spec/07, 6.1).
            _segs append ((nearestObjects [[100, 124.5, 0], ["RopeSegment"], 30]) select { (_x distance2D [100, 124.5]) < 6 });
            private _acts = ["Get on rope", "Retrieve rope", "Let go of the rope"] select { [_x] call ((call skd_lib_acceptance_m00) get "offered") };
            [count _segs, _acts]
        }] call skd_fnc_on;
        [format ["%1: [rope segments drawn near the face, rope actions offered at the foot]", _x], _left] call skd_fnc_evidence;
        [_left, "==", [0, []], format ["the rope and its actions are gone on %1", _x]] call skd_fnc_expect;
    } forEach _players;
    [3] call (_m3 get "pass");
    ["server", { [count (allMissionObjects "agh_anchor"), missionNamespace getVariable ["agh_ropeCount", -1]] }, "==", [0, _n - 1], "5 s later the rope is still down", 2] call skd_fnc_expectOn;
    ["server", { count (allMissionObjects "agh_hook_holder") > (_this select 0) }, "a missed hook lies at the rope's foot", 10, [_holders]] call skd_fnc_waitUntil;
    private _h = ["server", { private _a = allMissionObjects "agh_hook_holder"; _a select (count _a - 1) }] call skd_fnc_on;
    ["server", { private _v = velocity (_this select 0); vectorMagnitude _v < 0.05 }, "the missed hook comes to rest", 10, [_h]] call skd_fnc_waitUntil;
    private _lies = ["server", {
        params ["_h", "_at"];
        private _p = getPosASL _h;
        [_p, _p distance2D _at, (_p select 2) - getTerrainHeightASL _p, itemCargo _h, weaponCargo _h, magazineCargo _h, ((_p vectorDiff _at) select [0, 2]) vectorDotProduct [sin (_this select 2), cos (_this select 2)]]
    }, [_h, _at, _before select 6]] call skd_fnc_on;
    private _item = _before select 4;
    ["the missed hook: [position, m across from the anchor, m above the ground, items, weapons, magazines]; the rope's item; the anchor was at", [_lies, _item, _at]] call skd_fnc_evidence;
    [_item in ((_lies select 3) + (_lies select 4) + (_lies select 5)), "==", true, "the missed hook holds the rope's item"] call skd_fnc_expect;
    [_lies select 1, "<", 2, "the missed hook lies at the anchor's foot, within 2 m across"] call skd_fnc_expect;
    [_lies select 2, "<", 0.3, "the missed hook lies on the ground"] call skd_fnc_expect;
    [_lies select 6, ">", 0, "the missed hook lies out from the lip over the drop, at the foot of the face, not in the wall"] call skd_fnc_expect;
    // The placed hook lies as an item in the holder's cargo, which the game's inventory lists to
    // anyone at it. The engine's TakeItem action does not move a placed hook out of a holder, so
    // taking it up by hand in the inventory is the user's in G7 (tests/acceptance/docs/m03-suite.md).
    [_lies select 3, "==", [_item], "the missed hook holds the rope's item as inventory cargo anyone at it is offered"] call skd_fnc_expect;
    true
}];

_m
