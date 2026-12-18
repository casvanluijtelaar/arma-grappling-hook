// SPDX-License-Identifier: GPL-2.0-or-later
// The test developer's helpers of M00, compiled on every machine as skd_lib_acceptance_m00.
// `call skd_lib_acceptance_m00` returns a HashMap of code. Written from the contract alone:
// spec/07-tech-stack.md, section 6, docs/placed-rope.md and the stories (tests/acceptance/docs/).
//
// The scene: two VR blocks stacked into a face 18 m high, its top at TOP, its south face at
// y = FACE_Y. p1 places the long hook from the top facing south, so the rope hangs down the
// south face to the ground.
//
// Keys marked (body) run in a check's body; the others run on the machine named.

private _m = createHashMap;

_m set ["X", 100];
_m set ["Y_BLOCK", 130];
_m set ["FACE_Y", 124.75];

// The ground at the foot of the face, ASL.
_m set ["ground", { getTerrainHeightASL [100, 122] }];

// (body) Builds the face and returns the ASL height of its top.
_m set ["scene", {
    private _g = getTerrainHeightASL [100, 122];
    ["Land_VR_Block_04_F", [100, 130, _g], 0] call skd_fnc_create;
    ["Land_VR_Block_04_F", [100, 130, _g + 9], 0] call skd_fnc_create;
    _g + 18
}];

// (p1) Makes room in p1's inventory and gives it the long placed hook.
_m set ["kit", {
    { player removeMagazines _x } forEach ["30Rnd_65x39_caseless_mag", "HandGrenade", "SmokeShell", "SmokeShellGreen"];
    if !("agh_placed_long" in items player) then { player addItem "agh_placed_long" };
    "agh_placed_long" in items player
}];

// (body) The rope up: p1 on the top, facing out over the drop, places the long hook from the
// scroll menu. Returns the anchor as the body's machine sees it.
_m set ["putUp", {
    params ["_top"];
    private _unit = ["p1"] call skd_fnc_player;
    ["p1", { call ((call skd_lib_acceptance_m00) get "kit") }, "==", true, "p1 carries the long placed hook", 10] call skd_fnc_expectOn;
    ["p1", [100, 125.6, _top], 180] call skd_fnc_place;
    ["p1", _unit, "Place hook (30 m)", 10] call skd_fnc_useAction;
    ["server", { count (allMissionObjects "agh_anchor") == 1 && { !isNil {(allMissionObjects "agh_anchor" select 0) getVariable "agh_length"} } }, "the server has the rope up", 10] call skd_fnc_waitUntil;
    private _anchor = allMissionObjects "agh_anchor" select 0;
    ["p1", { !isNil {(_this select 0) getVariable "agh_holder"} }, "p1 has the rope's state", 10, [_anchor]] call skd_fnc_waitUntil;
    _anchor
}];

// (p1) Whether the scroll-menu action with this title is offered to p1 now: its condition
// (spec/07-tech-stack.md, section 6.3) evaluated as the game does, with _target and _this the unit.
_m set ["offered", {
    params ["_title"];
    private _id = (actionIDs player) findIf { ((player actionParams _x) select 0) isEqualTo _title };
    if (_id < 0) exitWith { false };
    private _cond = (player actionParams ((actionIDs player) select _id)) select 7;
    if (_cond isEqualTo "") exitWith { true };
    private _fnc = compile _cond;
    private _target = player;
    private _r = player call _fnc;
    _r isEqualTo true
}];

// (body) p1 gets on from the top with the scroll menu, and holds AT_TOP.
_m set ["getOnTop", {
    params ["_top"];
    private _unit = ["p1"] call skd_fnc_player;
    // A fall just before can leave p1 down or, with ACE, unconscious, and a unit put at the
    // rope while it gets up moves off the point: p1 is healed and stands still first.
    ["p1", { call ((call skd_lib_acceptance_m00) get "heal") }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m00) get "standing") && { vectorMagnitude velocity player < 0.05 } }, "p1 stands still before it is put at the rope", 15] call skd_fnc_waitUntil;
    ["p1", [100, 125.6, _top], 180] call skd_fnc_place;
    ["p1", _unit, "Get on rope", 10] call skd_fnc_useAction;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "AT_TOP", "p1 holds the rope at its top", 10] call skd_fnc_expectOn;
}];

// (body) p1 gets on from the foot of the face with the scroll menu, and holds the rope.
_m set ["getOnBelow", {
    private _unit = ["p1"] call skd_fnc_player;
    // A fall just before can leave p1 down or, with ACE, unconscious, and a unit put at the
    // rope while it gets up moves off the point: p1 is healed and stands still first.
    ["p1", { call ((call skd_lib_acceptance_m00) get "heal") }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m00) get "standing") && { vectorMagnitude velocity player < 0.05 } }, "p1 stands still before it is put at the rope", 15] call skd_fnc_waitUntil;
    ["p1", [100, 123.5, getTerrainHeightASL [100, 123.5]], 0] call skd_fnc_place;
    ["p1", _unit, "Get on rope", 10] call skd_fnc_useAction;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "in", ["HOLDING", "AT_END"], "p1 holds the rope from below", 10] call skd_fnc_expectOn;
}];

// (body) p1 climbs with the climb keys until its feet are _h m above the ground below it, and
// lets the key go. Returns the height its feet hold at.
_m set ["climbTo", {
    params ["_h"];
    private _now = ["p1", { ((getPosASL player) select 2) - getTerrainHeightASL getPosASL player }] call skd_fnc_on;
    private _up = _h > _now;
    private _key = ["agh_climbDown", "agh_climbUp"] select _up;
    ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
    ["p1", {
        params ["_h", "_up"];
        private _f = ((getPosASL player) select 2) - getTerrainHeightASL getPosASL player;
        [_f <= _h, _f >= _h] select _up
    }, format ["p1 climbs to %1 m", _h], 90, [_h, _up]] call skd_fnc_waitUntil;
    private _atKeyUp = ["p1", { [diag_tickTime, ((getPosASL player) select 2) - getTerrainHeightASL getPosASL player] }] call skd_fnc_on;
    ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
    private _afterKeyUp = ["p1", { [diag_tickTime, ((getPosASL player) select 2) - getTerrainHeightASL getPosASL player, player getVariable ["agh_climbState", "OFF"]] }] call skd_fnc_on;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "in", ["HOLDING", "AT_END", "AT_TOP"], "p1 holds still", 5] call skd_fnc_expectOn;
    private _held = ["p1", { [diag_tickTime, ((getPosASL player) select 2) - getTerrainHeightASL getPosASL player] }] call skd_fnc_on;
    [format ["climb to %1 m: [time, height] before the key up, [time, height, state] after it, [time, height] held", _h], [_atKeyUp, _afterKeyUp, _held]] call skd_fnc_evidence;
    _held select 1
}];

// (p1) Starts recording the damage the engine hands the unit's HandleDamage handlers, and keeps
// the unit alive while it does: the handler returns the damage the unit had, so a fall's damage
// is read, not dealt. acc_m00_hits holds [hit point, damage] per call, the damage the call adds
// to what the unit had there, as ACE's medical reads it too.
// With ACE, ACE's medical still takes each call and wounds the unit by its own rules, and sets
// the engine's hit points to show its wounds, so recStart first heals the unit fully, and every
// fall starts from a whole body.
_m set ["recStart", {
    if (!isNil "ace_medical_treatment_fnc_fullHealLocal") then { [player] call ace_medical_treatment_fnc_fullHealLocal };
    acc_m00_hits = [];
    if (!isNil "acc_m00_hd") then { player removeEventHandler ["HandleDamage", acc_m00_hd] };
    acc_m00_hd = player addEventHandler ["HandleDamage", {
        params ["_unit", "_selection", "_damage", "", "", "_index", "", "_hitPoint"];
        private _had = if (_index < 0) then { damage _unit } else { _unit getHitIndex _index };
        acc_m00_hits pushBack [toLower _hitPoint, _damage - _had];
        _had
    }];
    true
}];

// (p1) Ends the recording.
_m set ["recStop", {
    if (!isNil "acc_m00_hd") then { player removeEventHandler ["HandleDamage", acc_m00_hd] };
    acc_m00_hd = nil;
    if (!isNil "ace_medical_treatment_fnc_fullHealLocal") then { [player] call ace_medical_treatment_fnc_fullHealLocal };
    true
}];

// (p1) The largest damage the engine handed over per hit point ("" for the whole body) since
// the last recStart, as [[hitPoint, damage], ...] sorted by hit point, damage above 0 only.
_m set ["hits", {
    private _max = createHashMap;
    {
        _x params ["_hp", "_d"];
        if (_d > 0) then { _max set [_hp, (_max getOrDefault [_hp, 0]) max _d] };
    } forEach acc_m00_hits;
    private _out = (keys _max) apply { [_x, _max get _x] };
    _out sort true;
    _out
}];

// (p1) Starts logging p1 every frame: [tick, climb state, velocity, position ASL].
_m set ["logStart", {
    acc_m00_log = [];
    if (!isNil "acc_m00_logEh") then { removeMissionEventHandler ["EachFrame", acc_m00_logEh] };
    acc_m00_logEh = addMissionEventHandler ["EachFrame", {
        if (count acc_m00_log < 3000) then {
            acc_m00_log pushBack [diag_tickTime, player getVariable ["agh_climbState", "OFF"], velocity player, getPosASL player];
        };
    }];
    true
}];

// (p1) Ends the frame log.
_m set ["logStop", {
    if (!isNil "acc_m00_logEh") then { removeMissionEventHandler ["EachFrame", acc_m00_logEh] };
    acc_m00_logEh = nil;
    true
}];

// (p1) From the frame log, the let go: [the velocity p1 moved at over its last frames on the
// rope, up to ten, the velocity it moved at over its first five frames off it, the time gravity
// had on it, from its last frame on the rope to the middle of those five, the engine's velocity
// in the first frame off, the time from the last frame on the rope to the first off]. Velocities
// from positions but the engine's, m/s. [] when the log holds no let go with two frames on the
// rope before it.
_m set ["release", {
    private _i = acc_m00_log findIf { (_x select 1) isEqualTo "OFF" };
    if (_i < 2 || { _i + 1 >= count acc_m00_log }) exitWith { [] };
    private _v = {
        params ["_a", "_b"];
        ((_b select 3) vectorDiff (_a select 3)) vectorMultiply (1 / (((_b select 0) - (_a select 0)) max 0.001))
    };
    private _first = acc_m00_log select ((_i - 10) max 0);
    private _last = acc_m00_log select (_i - 1);
    private _on = [_first, _last] call _v;
    private _end = acc_m00_log select ((_i + 4) min (count acc_m00_log - 1));
    private _off = [acc_m00_log select _i, _end] call _v;
    private _dt = (((acc_m00_log select _i) select 0) + (_end select 0)) / 2 - (_last select 0);
    [_on, _off, _dt, (acc_m00_log select _i) select 2, ((acc_m00_log select _i) select 0) - (_last select 0)]
}];

// (p1) The fastest p1 fell in the frame log, m/s, from the engine's velocity.
_m set ["impact", {
    private _v = 0;
    { _v = _v max (-((_x select 2) select 2)) } forEach acc_m00_log;
    _v
}];

// (p1) Heals p1 whole: with ACE, ACE's full heal; else the engine's damage set to none.
_m set ["heal", {
    if (!isNil "ace_medical_treatment_fnc_fullHealLocal") then { [player] call ace_medical_treatment_fnc_fullHealLocal } else { player setDamage 0 };
    true
}];

// (p1) p1 is awake and on its feet: alive, healthy or injured, in a standing or moving
// animation of the game's ("amov..."), and not limp.
_m set ["standing", {
    alive player
        && { (lifeState player) in ["HEALTHY", "INJURED"] }
        && { ((animationState player) select [0, 4]) isEqualTo "amov" }
}];

// (p1) The unit is down and still: on the ground and slower than 0.05 m/s.
_m set ["landed", { isTouchingGround player && { vectorMagnitude velocity player < 0.05 } }];

// (body) Registers the cleanup on p1 that takes every rope down if the check did not: p1 lets
// go, the damage recording ends, and p1 retrieves each rope from the foot of the face. With
// ACE, it first sets fatal injuries to never for the check and puts the setting back after:
// a fall from the top can kill p1 under ACE, and a dead p1 is a new unit that the check did
// not set up. The falls still deal their damage.
_m set ["cleanup", {
    private _was = ["server", {
        if (isNil "ace_medical_statemachine_fatalInjuriesPlayer") exitWith { -1 };
        private _v = ace_medical_statemachine_fatalInjuriesPlayer;
        ["ace_medical_statemachine_fatalInjuriesPlayer", 2, 1, "server"] call CBA_settings_fnc_set;
        _v
    }] call skd_fnc_on;
    if (_was isNotEqualTo -1) then {
        [{
            ["ace_medical_statemachine_fatalInjuriesPlayer", _this select 0, 1, "server"] call CBA_settings_fnc_set;
        }, [_was], "server"] call skd_fnc_cleanup;
        ["p1", { missionNamespace getVariable ["ace_medical_statemachine_fatalInjuriesPlayer", -1] }, "==", 2, "p1 reads ACE's fatal injuries as never", 5] call skd_fnc_expectOn;
    };
    [{
        if !((player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF") then { [player] call agh_fnc_letGo };
        call ((call skd_lib_acceptance_m00) get "recStop");
        // Only the ropes up as the check ends: the spawned wait can run into the next check,
        // whose ropes and p1 it must leave alone.
        [allMissionObjects "agh_anchor"] spawn {
            params ["_ropes"];
            private _t = diag_tickTime;
            waitUntil { isNull (player getVariable ["agh_onRope", objNull]) || { diag_tickTime - _t > 5 } };
            {
                if (!isNull _x) then {
                    player setPosASL [100, 123.5, getTerrainHeightASL [100, 123.5]];
                    [player, _x] call agh_fnc_retrieve;
                };
            } forEach _ropes;
        };
    }, [], "p1"] call skd_fnc_cleanup;
}];

// (body) p1 retrieves the rope from the foot of the face with the scroll menu, and the server
// has it down.
_m set ["takeDown", {
    private _unit = ["p1"] call skd_fnc_player;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 is off the rope", 10] call skd_fnc_expectOn;
    ["p1", [100, 123.5, getTerrainHeightASL [100, 123.5]], 0] call skd_fnc_place;
    ["p1", _unit, "Retrieve rope", 10] call skd_fnc_useAction;
    ["server", { count (allMissionObjects "agh_anchor") }, "==", 0, "the rope is down", 10] call skd_fnc_expectOn;
}];

// (body) p1, on the rope, lets go by the key ("key") or the scroll menu ("menu"), and what
// US-009-1 promises holds: within 0.5 s p1's own machine has it off the rope and falling, the
// server frees the rope within 2 s, every machine with a player reads it free within 3 s, and
// p1 lands. "At once" is read in tests/acceptance/docs/m00-suite.md.
_m set ["letGoAtOnce", {
    params ["_how", "_anchor", "_players"];
    // p1 times the let go on its own clock: from just before the press is sent to the first frame
    // it is off the rope and 0.1 m below where it held. Timed on the server, a round trip to p1
    // in a busy frame would count against the mod.
    private _z0 = ["p1", {
        private _z0 = (getPosASL player) select 2;
        acc_m00_offAt = -1;
        acc_m00_pressAt = diag_tickTime;
        acc_m00_offEh = addMissionEventHandler ["EachFrame", {
            if (acc_m00_offAt < 0
                && { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" }
                && { isNull (player getVariable ["agh_onRope", objNull]) }
                && { ((getPosASL player) select 2) < (_thisArgs select 0) - 0.1 }) then {
                acc_m00_offAt = diag_tickTime;
                removeMissionEventHandler ["EachFrame", _thisEventHandler];
                acc_m00_offEh = -1;
            };
        }, [_z0]];
        _z0
    }] call skd_fnc_on;
    if (_how isEqualTo "menu") then {
        // skd_fnc_useAction first looks for the action, so the clock starts when it has used it.
        ["p1", ["p1"] call skd_fnc_player, "Let go of the rope", 5] call skd_fnc_useAction;
        ["p1", { acc_m00_pressAt = diag_tickTime; true }] call skd_fnc_on;
    } else {
        ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    };
    private _off = ["p1", { acc_m00_offAt >= 0 }, format ["p1 is off the rope and falling after the let go (%1)", _how], 3] call skd_fnc_tryWaitUntil;
    private _took = ["p1", {
        if (acc_m00_offEh >= 0) then { removeMissionEventHandler ["EachFrame", acc_m00_offEh]; acc_m00_offEh = -1 };
        acc_m00_offAt - acc_m00_pressAt
    }] call skd_fnc_on;
    [format ["let go (%1): s from the press to off the rope and falling, on p1's clock", _how], [_off, _took]] call skd_fnc_evidence;
    [_off && { _took < 0.5 }, "==", true, format ["p1 is off the rope and falling within 0.5 s of the let go (%1), %2 s", _how, _took]] call skd_fnc_expect;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "==", true, "the server has the rope free", 2, [_anchor]] call skd_fnc_expectOn;
    [_players, { [isNull ((_this select 0) getVariable ["agh_holder", objNull]), isNull ((_this select 1) getVariable ["agh_onRope", objNull])] }, "==", [true, true], "every player reads the rope free and p1 on no rope", 3, [_anchor, ["p1"] call skd_fnc_player]] call skd_fnc_expectEach;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    // With ACE, the fall wounds p1 by ACE's rules; heal it so it can take the rope again.
    ["p1", { call ((call skd_lib_acceptance_m00) get "heal") }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m00) get "standing") }, "p1 is awake and on its feet again", 15] call skd_fnc_waitUntil;
}];

// (body) p1, holding the rope, lets go with the key while the damage is recorded, and then
// falls the game's own way from the same point three times: put there at rest, off any rope.
// Holds that the let go lands as fast as the game's own fall. Returns [height, let go's hits,
// the game's fall's hits, the middle of three per hit point], the height that of p1's feet
// above the ground.
// With ["menu"], p1 lets go with "Let go of the rope" in the scroll menu instead of the key.
_m set ["fallPair", {
    params [["_how", "key"]];
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStart"); call ((call skd_lib_acceptance_m00) get "logStart") }] call skd_fnc_on;
    ["p1", { count acc_m00_log >= 3 }, "p1 logs three frames on the rope", 5] call skd_fnc_waitUntil;
    private _from = ["p1", { getPosASL player }] call skd_fnc_on;
    private _h = (_from select 2) - (["p1", { getTerrainHeightASL getPosASL player }] call skd_fnc_on);
    if (_how isEqualTo "menu") then {
        ["p1", ["p1"] call skd_fnc_player, "Let go of the rope", 5] call skd_fnc_useAction;
    } else {
        ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    };
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 let go", 1] call skd_fnc_expectOn;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands after letting go", 15] call skd_fnc_waitUntil;
    private _a = ["p1", { call ((call skd_lib_acceptance_m00) get "hits") }] call skd_fnc_on;
    private _release = ["p1", {
        private _acc = call skd_lib_acceptance_m00;
        call (_acc get "logStop");
        private _i = acc_m00_log findIf { (_x select 1) isEqualTo "OFF" };
        [call (_acc get "release"), if (_i < 0) then { [] } else { (acc_m00_log select _i) select 3 }, call (_acc get "impact")]
    }] call skd_fnc_on;
    ["the let go's fall, frame by frame: [s from the let go, height m, vertical velocity m/s, climb state]", ["p1", {
        private _i = acc_m00_log findIf { (_x select 1) isEqualTo "OFF" };
        if (_i < 0) exitWith { [] };
        private _t0 = (acc_m00_log select _i) select 0;
        private _g = getTerrainHeightASL getPosASL player;
        (acc_m00_log select [(_i - 2) max 0, 160]) apply {
            [parseNumber (((_x select 0) - _t0) toFixed 3), parseNumber ((((_x select 3) select 2) - _g) toFixed 3), parseNumber (((_x select 2) select 2) toFixed 2), _x select 1]
        }
    }] call skd_fnc_on] call skd_fnc_evidence;
    ["the release: [velocity on the rope, velocity off it, dt, engine velocity], position, fastest fall m/s", _release] call skd_fnc_evidence;
    ["landed after the let go at", ["p1", { [getPosASL player, lifeState player, animationState player] }] call skd_fnc_on] call skd_fnc_evidence;
    // The game's own fall starts from a soldier awake and on his feet: with ACE, a fall can
    // leave p1 unconscious, and a body that falls limp lands on every hit point at once.
    // The game's own fall, three times: now and then one lands 15 % harder or softer than the
    // others, so the middle of the three is the reference (tests/acceptance/docs/m00-suite.md).
    private _falls = [];
    private _speeds = [];
    for "_n" from 1 to 3 do {
        ["p1", { call ((call skd_lib_acceptance_m00) get "heal") }] call skd_fnc_on;
        ["p1", { call ((call skd_lib_acceptance_m00) get "standing") }, "p1 is awake and on its feet", 15] call skd_fnc_waitUntil;
        ["p1", {
            call ((call skd_lib_acceptance_m00) get "recStart");
            player setVelocity [0, 0, 0];
            player setPosASL (_this select 0);
            player setVelocity [0, 0, 0];
            call ((call skd_lib_acceptance_m00) get "logStart");
            true
        }, [_from]] call skd_fnc_on;
        ["p1", { ((getPosASL player) select 2) < (_this select 0) - 0.1 }, "p1 falls the game's own way", 5, [_from select 2]] call skd_fnc_waitUntil;
        ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands after the game's own fall", 15] call skd_fnc_waitUntil;
        _falls pushBack (["p1", { call ((call skd_lib_acceptance_m00) get "hits") }] call skd_fnc_on);
        _speeds pushBack (["p1", { call ((call skd_lib_acceptance_m00) get "logStop"); call ((call skd_lib_acceptance_m00) get "impact") }] call skd_fnc_on);
        ["p1", { call ((call skd_lib_acceptance_m00) get "recStop") }] call skd_fnc_on;
    };
    ["the game's three falls' hits", _falls] call skd_fnc_evidence;
    ["the game's three falls: fastest fall m/s", _speeds] call skd_fnc_evidence;
    private _mid = {
        private _s = +_this;
        _s sort true;
        _s select 1
    };
    private _keys = [];
    { { _keys pushBackUnique (_x select 0) } forEach _x } forEach _falls;
    private _b = _keys apply {
        private _k = _x;
        [_k, (_falls apply { (createHashMapFromArray _x) getOrDefault [_k, 0] }) call _mid]
    };
    _b sort true;
    // The game's own falls from one point can differ by a third (0.059 against 0.092 on the legs
    // from 3 m), so a let go that matches one of the three deals what the game's fall deals there;
    // the middle stays the reference when it matches none, and is what a failure is reported against.
    private _one = _falls findIf { ([_a, _x] call ((call skd_lib_acceptance_m00) get "compareHits")) isEqualTo [] };
    if (_one >= 0) then { _b = +(_falls select _one); _b sort true };
    private _speed = _speeds call _mid;
    [abs ((_release select 2) - _speed), "<", 0.4, format ["the let go lands as fast as the game's own fall from there, %1 m/s, within 0.4 m/s", _speed]] call skd_fnc_expect;
    [_h, _a, _b]
}];

// (any) What is wrong with fall _a against the game's own fall _b, as hits lists, on the hit
// points a fall strikes in full: the whole body (""), legs, pelvis, body and incapacitated.
// Most of the game's own falls from one point repeat on them within 1 %, and now and then one
// lands up to 15 % or 0.02 harder or softer, so they must match within 15 % or 0.02, and one
// fall must not strike one the other does not. The other hit points (arms,
// hands, abdomen, head, ...) are not held: they spread by up to 40 % between the game's own
// falls from one point, and with ACE a fall after one that left the soldier unconscious strikes
// them all as the legs, healed or not (tests/acceptance/docs/m00-suite.md). [] when they match.
_m set ["compareHits", {
    params ["_a", "_b"];
    private _ma = createHashMapFromArray _a;
    private _mb = createHashMapFromArray _b;
    private _bad = [];
    {
        private _da = _ma getOrDefault [_x, 0];
        private _db = _mb getOrDefault [_x, 0];
        if (((_da > 0) isNotEqualTo (_db > 0)) || { abs (_da - _db) > (0.02 max (0.15 * (_da max _db))) }) then {
            _bad pushBack format ["%1: let go %2, the game's fall %3", [_x, "whole body"] select (_x isEqualTo ""), _da, _db];
        };
    } forEach ["", "hitlegs", "hitpelvis", "hitbody", "incapacitated"];
    _bad
}];

_m
