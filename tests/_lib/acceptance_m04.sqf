// SPDX-License-Identifier: GPL-2.0-or-later
// The test developer's helpers of M04, compiled on every machine as skd_lib_acceptance_m04.
// `call skd_lib_acceptance_m04` returns a HashMap of code. Written from the contract alone:
// spec/07-tech-stack.md, section 6, docs/grapple-gun.md, docs/milestones/m04.md and the stories
// (tests/acceptance/docs/m04-suite.md says how the suite fires the gun and reads the line).
//
// The scene: one VR block at [100, 130], 9 m high, its south face the plane y = 124.75 (M00's
// face, one block high). The shooter stands on the ground south of it, facing north, and fires
// at the face 0.3 m below the lip, so the hook goes up the face onto the lip (ROPE-03). The line
// runs from the shooter's hands to where a rider hangs at the top.
// Keys marked (body) run in a check's body; (unit) on the machine where the unit is local;
// (server) on the server; (any) on any machine.

private _m = createHashMap;

_m set ["X", 100];

// (body) Builds the block and returns [top ASL, the face's y, block], both read by rays on the
// lead machine rather than taken from the model's size.
_m set ["scene", {
    private _g = getTerrainHeightASL [100, 118];
    private _o = ["Land_VR_Block_04_F", [100, 130, _g]] call ((call skd_lib_acceptance_m02) get "make");
    private _down = lineIntersectsSurfaces [[100, 127, _g + 30], [100, 127, _g - 1], objNull, objNull, true, 1, "GEOM", "VIEW"];
    private _top = if (_down isEqualTo []) then { _g + 9 } else { ((_down select 0) select 0) select 2 };
    private _across = lineIntersectsSurfaces [[100, 110, _g + 4], [100, 130, _g + 4], objNull, objNull, true, 1, "GEOM", "VIEW"];
    private _fy = if (_across isEqualTo []) then { 124.75 } else { ((_across select 0) select 0) select 1 };
    [_top, _fy, _o]
}];

// (any) Where the check aims a hook that is to catch: the face 0.3 m below the lip, _side m east.
_m set ["aimFace", {
    params ["_top", "_fy", ["_side", 0]];
    [100 + _side, _fy, _top - 0.3]
}];

// (unit) The unit's kit for the gun: every weapon and magazine goes, and the unit takes up the
// gun with nothing in it (the server's word alone loads it, docs/grapple-gun.md), and the
// magazines and items _extra names. Returns [handgun, magazines, items].
_m set ["kit", {
    params ["_u", ["_mags", []], ["_items", []]];
    removeAllWeapons _u;
    { _u removeMagazine _x } forEach (magazines _u);
    _u addWeapon "agh_gun";
    { _u addMagazine _x } forEach _mags;
    { _u addItem _x } forEach _items;
    _u selectWeapon "agh_gun";
    [handgunWeapon _u, magazines _u, items _u]
}];

// (body) The gun of _unit, on _who's machine, is loaded: the server has agh_gunState LOADED and
// the unit's machine has one round in it. _ceiling covers a reel still under way.
_m set ["loaded", {
    params ["_who", "_unit", ["_ceiling", 20]];
    ["server", { ((_this select 0) getVariable ["agh_gunState", ""]) isEqualTo "LOADED" }, "the server has the gun LOADED", _ceiling, [_unit]] call skd_fnc_waitUntil;
    [_who, { ((_this select 0) ammo "agh_gun") == 1 }, "the gun holds its hook", 10, [_unit]] call skd_fnc_waitUntil;
}];

// (unit) Arms the next shot of the gun by _u: a one-shot Fired handler for agh_ammo_gun keeps,
// in acc_m04_shot, "fire" [tick, the hook's position ASL as it leaves the muzzle, velocity,
// magazine, the unit's right hand ASL, the unit's feet ASL], "track" [tick, position ASL] each
// frame of its flight, and "contact" its first touch [tick, kind, position ASL, normal, object,
// velocity] by its own HitPart, Deflected or Deleted event.
// With _target, the hook is aimed at it as it leaves the muzzle: the low arc through the target
// at the hook's own speed. A check cannot move the player's aim, so it stands in for the mouse
// (tests/acceptance/docs/m04-suite.md, "Aiming").
// With _forge, SQF as a String, compiled and run here in the frame of the shot with [projectile,
// muzzle ASL]: a modified client's report sent before the hook has touched anything.
_m set ["arm", {
    params ["_u", ["_target", []], ["_forge", ""]];
    acc_m04_target = _target;
    acc_m04_forge = compile _forge;
    acc_m04_shot = createHashMap;
    if (!isNil "acc_m04_firedEh") then { (acc_m04_firedEh select 0) removeEventHandler ["Fired", acc_m04_firedEh select 1] };
    acc_m04_firedEh = [_u, _u addEventHandler ["Fired", {
        params ["_unit", "", "", "", "_ammo", "_mag", "_proj"];
        if !(_ammo isEqualTo "agh_ammo_gun") exitWith {};
        _unit removeEventHandler ["Fired", _thisEventHandler];
        acc_m04_firedEh = nil;
        private _p0 = getPosASL _proj;
        private _hand = _unit modelToWorldVisualWorld (_unit selectionPosition "righthand");
        acc_m04_shot set ["fire", [diag_tickTime, _p0, velocity _proj, _mag, _hand, getPosASL _unit]];
        if (acc_m04_target isNotEqualTo []) then {
            private _g = 9.81;
            private _v = (vectorMagnitude velocity _proj) max 1;
            private _d = acc_m04_target vectorDiff _p0;
            private _dx = sqrt (((_d select 0) ^ 2) + ((_d select 1) ^ 2));
            private _dz = _d select 2;
            private _disc = (_v ^ 4) - _g * (_g * (_dx ^ 2) + 2 * _dz * (_v ^ 2));
            private _th = if (_disc < 0) then { _dz atan2 (_dx max 0.01) } else { atan (((_v ^ 2) - sqrt _disc) / (_g * (_dx max 0.01))) };
            private _az = (_d select 0) atan2 (_d select 1);
            _proj setVelocity [_v * (cos _th) * (sin _az), _v * (cos _th) * (cos _az), _v * (sin _th)];
            acc_m04_shot set ["aim", [_th, _disc >= 0, velocity _proj]];
        };
        acc_m04_shot set ["track", [[diag_tickTime, _p0]]];
        acc_m04_shot set ["proj", _proj];
        _proj addEventHandler ["HitPart", {
            params ["", "_hit", "", "_pos", "_vel", "_normal"];
            if (isNil { acc_m04_shot get "contact" }) then { acc_m04_shot set ["contact", [diag_tickTime, "hit", _pos, _normal, _hit, _vel]] };
        }];
        _proj addEventHandler ["Deflected", {
            params ["_p", "_pos", "_vel", "_hit"];
            if (isNil { acc_m04_shot get "contact" }) then { acc_m04_shot set ["contact", [diag_tickTime, "deflected", _pos, surfaceNormal _pos, _hit, _vel]] };
        }];
        _proj addEventHandler ["Deleted", {
            params ["_p"];
            if (isNil { acc_m04_shot get "contact" }) then { acc_m04_shot set ["contact", [diag_tickTime, "deleted", getPosASL _p, [0, 0, 1], objNull, velocity _p]] };
        }];
        [_proj, _p0] call acc_m04_forge;
        if (!isNil "acc_m04_trackEh") then { removeMissionEventHandler ["EachFrame", acc_m04_trackEh] };
        acc_m04_trackEh = addMissionEventHandler ["EachFrame", {
            private _p = acc_m04_shot getOrDefault ["proj", objNull];
            private _track = acc_m04_shot get "track";
            if (isNull _p || { count _track > 600 }) exitWith { removeMissionEventHandler ["EachFrame", _thisEventHandler]; acc_m04_trackEh = nil };
            _track pushBack [diag_tickTime, getPosASL _p];
        }];
    }]];
    true
}];

// (body) _unit, local to _who's machine, fires its loaded gun at _target ([] for where it points)
// with the engine's own command, as the trigger does. Waits until the gun is loaded and in hand,
// then pulls the trigger until the hook leaves the muzzle, at most ten times. Returns the shot
// [fire, contact or [], aim or []] once the hook has touched something or 2 s have passed
// (a hook beyond the range touches nothing).
_m set ["fire", {
    params ["_who", "_unit", ["_target", []], ["_forge", ""]];
    private _m4 = call skd_lib_acceptance_m04;
    [_who, _unit] call (_m4 get "loaded");
    private _inHand = [_who, {
        params ["_u"];
        if !((currentWeapon _u) isEqualTo "agh_gun") then { _u selectWeapon "agh_gun" };
        (currentWeapon _u) isEqualTo "agh_gun"
    }, "the gun is in hand", 15, [_unit]] call skd_fnc_tryWaitUntil;
    if (!_inHand) then { ["the unit that did not take the gun in hand: weapons, current weapon, animation", [_who, { [weapons (_this select 0), currentWeapon (_this select 0), animationState (_this select 0)] }, [_unit]] call skd_fnc_on] call skd_fnc_evidence };
    [_inHand, "==", true, "the shooter has the gun in hand"] call skd_fnc_expect;
    [_who, { _this call ((call skd_lib_acceptance_m04) get "arm") }, [_unit, _target, _forge]] call skd_fnc_on;
    private _f = [_who, { diag_frameNo }] call skd_fnc_on;
    [_who, { diag_frameNo > (_this select 0) + 2 }, "two frames pass", 5, [_f]] call skd_fnc_waitUntil;
    private _fired = false;
    for "_n" from 1 to 10 do {
        if (!_fired) then {
            [_who, {
                params ["_u"];
                if (isNil { acc_m04_shot get "fire" }) then { _u forceWeaponFire ["agh_gun", "agh_single"] };
                true
            }, [_unit]] call skd_fnc_on;
            _fired = [_who, { !isNil { acc_m04_shot get "fire" } }, "the gun fires", 1] call skd_fnc_tryWaitUntil;
        };
    };
    if (!_fired) then {
        ["the shooter, which did not fire: position, life state, animation, current weapon, ammo, gun state", [_who, {
            params ["_u"];
            [getPosASL _u, lifeState _u, animationState _u, currentWeapon _u, _u ammo "agh_gun", _u getVariable ["agh_gunState", ""]]
        }, [_unit]] call skd_fnc_on] call skd_fnc_evidence;
    };
    [_fired, "==", true, "the shooter fires the gun with the engine's own fire"] call skd_fnc_expect;
    [_who, { !isNil { acc_m04_shot get "contact" } }, "the hook touches something", 2] call skd_fnc_tryWaitUntil;
    [_who, { [acc_m04_shot get "fire", acc_m04_shot getOrDefault ["contact", []], acc_m04_shot getOrDefault ["aim", []]] }] call skd_fnc_on
}];

// (body) The newest line anchor the server has, waiting up to _ceiling s for one.
_m set ["line", {
    params [["_ceiling", 5]];
    ["server", { count (allMissionObjects "agh_line_anchor") > 0 }, "the server has a line up", _ceiling] call skd_fnc_waitUntil;
    ["server", { private _a = allMissionObjects "agh_line_anchor"; _a select (count _a - 1) }] call skd_fnc_on
}];

// (any) The line anchor's state as this machine reads it (spec/07-tech-stack.md, 6.4):
// [not null, holder, shooter, length, bottom, item, source, facing, position ASL].
_m set ["lineState", {
    params ["_a"];
    [!isNull _a, _a getVariable ["agh_holder", objNull], _a getVariable ["agh_shooter", objNull], _a getVariable ["agh_length", -1], _a getVariable ["agh_bottomASL", []], _a getVariable ["agh_item", ""], _a getVariable ["agh_source", ""], _a getVariable ["agh_facing", -1], getPosASL _a]
}];

// (any) Whether this machine reads the line _a as the server's state _srv ("lineState"): the
// same up, holder, shooter, item, source and facing, and the length and bottom within 0.01 m,
// as a number read back on another machine can differ from the server's in its last digits.
// Returns [what differs, as [name, here, server], ...]: [] when it reads the same.
_m set ["sameLine", {
    params ["_a", "_srv"];
    private _p = [_a] call ((call skd_lib_acceptance_m04) get "lineState");
    private _out = [];
    {
        _x params ["_i", "_name"];
        if !((_p select _i) isEqualTo (_srv select _i)) then { _out pushBack [_name, _p select _i, _srv select _i] };
    } forEach [[0, "up"], [1, "holder"], [2, "shooter"], [5, "item"], [6, "source"], [7, "facing"]];
    if (abs ((_p select 3) - (_srv select 3)) >= 0.01) then { _out pushBack ["length", _p select 3, _srv select 3] };
    if (((_p select 4) isEqualTo []) || { ((_p select 4) distance (_srv select 4)) >= 0.01 }) then { _out pushBack ["bottom", _p select 4, _srv select 4] };
    _out
}];

// (server) Starts noting, each frame, each change of _unit's agh_gunState and of the count of
// line anchors: acc_m04_gs [[tick, state], ...] and acc_m04_lines [[tick, count], ...].
_m set ["gsWatch", {
    params ["_unit"];
    acc_m04_gsUnit = _unit;
    acc_m04_gs = [[diag_tickTime, _unit getVariable ["agh_gunState", ""]]];
    acc_m04_lines = [[diag_tickTime, count (allMissionObjects "agh_line_anchor")]];
    if (!isNil "acc_m04_gsEh") then { removeMissionEventHandler ["EachFrame", acc_m04_gsEh] };
    acc_m04_gsEh = addMissionEventHandler ["EachFrame", {
        private _s = acc_m04_gsUnit getVariable ["agh_gunState", ""];
        if !(_s isEqualTo ((acc_m04_gs select (count acc_m04_gs - 1)) select 1)) then { acc_m04_gs pushBack [diag_tickTime, _s] };
        private _n = count (allMissionObjects "agh_line_anchor");
        if (_n != ((acc_m04_lines select (count acc_m04_lines - 1)) select 1)) then { acc_m04_lines pushBack [diag_tickTime, _n] };
    }];
    true
}];

// (server) Ends "gsWatch": [acc_m04_gs, acc_m04_lines].
_m set ["gsStop", {
    if (!isNil "acc_m04_gsEh") then { removeMissionEventHandler ["EachFrame", acc_m04_gsEh] };
    acc_m04_gsEh = nil;
    [missionNamespace getVariable ["acc_m04_gs", []], missionNamespace getVariable ["acc_m04_lines", []]]
}];

// (any) From a gsWatch log, the last reel: [tick REELING began, tick LOADED after it, s] or [].
_m set ["reel", {
    params ["_gs"];
    private _i = -1;
    { if ((_x select 1) isEqualTo "REELING") then { _i = _forEachIndex } } forEach _gs;
    if (_i < 0) exitWith { [] };
    private _j = -1;
    for "_k" from (_i + 1) to (count _gs - 1) do { if (_j < 0 && { ((_gs select _k) select 1) isEqualTo "LOADED" }) then { _j = _k } };
    if (_j < 0) exitWith { [(_gs select _i) select 0, -1, -1] };
    [(_gs select _i) select 0, (_gs select _j) select 0, ((_gs select _j) select 0) - ((_gs select _i) select 0)]
}];

// (body) Waits for the server to have the gun of _unit back LOADED after a reel, and holds the
// reel to the line out (_out m) over agh_reelSpeed, within 0.5 s, capped at agh_gunRange
// (GUN-03, GUN-04; spec/04-functional-requirements.md, section 1, "The grapple gun as a check
// times it"). Needs "gsWatch" on the server from before the reel. Returns [reel, expected s,
// the gun-state log, the line count log].
_m set ["reelHolds", {
    params ["_unit", "_out", ["_label", "the reel"]];
    private _speeds = ["server", { [agh_reelSpeed, agh_gunRange] }] call skd_fnc_on;
    private _expect = ((_out min (_speeds select 1)) / (_speeds select 0));
    ["server", { ((_this select 0) getVariable ["agh_gunState", ""]) isEqualTo "LOADED" && { count (allMissionObjects "agh_line_anchor") == 0 } }, format ["%1: the hook is back and the gun LOADED", _label], _expect + 15, [_unit]] call skd_fnc_waitUntil;
    private _logs = ["server", { call ((call skd_lib_acceptance_m04) get "gsStop") }] call skd_fnc_on;
    private _r = [_logs select 0] call ((call skd_lib_acceptance_m04) get "reel");
    [format ["%1: [REELING at, LOADED at, s], expected s (line out m / reel speed), gun states [tick, state], line anchors [tick, count] on the server", _label], [_r, _expect, _out, _logs select 0, _logs select 1]] call skd_fnc_evidence;
    [count _r == 3 && { (_r select 2) >= 0 }, "==", true, format ["%1: the gun is REELING and then LOADED", _label]] call skd_fnc_expect;
    [abs ((_r select 2) - _expect), "<=", 0.5, format ["%1 takes the line out, %2 m, over the reel-in speed: %3 s, within 0.5 s", _label, _out, _expect]] call skd_fnc_expect;
    [_r, _expect, _logs select 0, _logs select 1]
}];

// (body) Nothing of the gun's hook or line stays: the server has no line anchor, no more ropes
// than _ropes and no missed hook more than _holders; every player has no line anchor and draws
// no rope segment within 20 m of the face (allSimpleObjects of the rope model).
_m set ["nothingLeft", {
    params [["_ropes", 0], ["_holders", 0], ["_label", ""], ["_players", []]];
    private _srv = ["server", { [count (allMissionObjects "agh_line_anchor"), count (allMissionObjects "agh_anchor"), count (allMissionObjects "agh_hook_holder")] }] call skd_fnc_on;
    [format ["%1 the server: [line anchors, ropes, missed hooks]", _label], _srv] call skd_fnc_evidence;
    [_srv, "==", [0, _ropes, _holders], format ["%1 nothing of the line or hook stays on the edge or the ground (the server)", _label]] call skd_fnc_expect;
    if (_players isEqualTo []) then { _players = (call skd_fnc_machines) select { (_x select [0, 1]) isEqualTo "p" } };
    {
        [_x, {
            [count (allMissionObjects "agh_line_anchor"), count ((allSimpleObjects []) select { (_x distance2D [100, 124.75]) < 20 && { "rope" in toLower ((getModelInfo _x) select 1) } })]
        }, "==", [0, 0], format ["%1 %2 has no line and draws no line or rope by the face", _label, _x], 5] call skd_fnc_expectOn;
    } forEach _players;
}];

// (any) The line's server pose against this machine's drawing: [points drawn, the largest
// distance between the drawn line and the posed one (m), first drawn point to the line anchor
// (m), last drawn point to the nearer of the rider's hands as this machine draws them (m), any
// point within 10 m of the map origin]. _pose is the server's [line, hands] call agh_fnc_ropePose.
_m set ["drawn", {
    params ["_a", "_pose", "_rider"];
    private _pts = _a getVariable ["agh_ropeDrawn", []];
    if (_pts isEqualTo []) exitWith { [0, 1e9, 1e9, 1e9, false] };
    private _apart = [_a, _pose] call ((call skd_lib_acceptance_m02) get "apart");
    private _last = _pts select (count _pts - 1);
    private _hands = ["lefthand", "righthand"] apply { _rider modelToWorldVisualWorld (_rider selectionPosition _x) };
    [count _pts, _apart, (_pts select 0) distance (getPosASL _a), (_last distance (_hands select 0)) min (_last distance (_hands select 1)), (_pts findIf { ([_x select 0, _x select 1] distance2D [0, 0]) < 10 }) >= 0]
}];

// (body) p1 holds the CBA key _key down for _secs s on the line and lets it go, or until it is at
// the top or off the line; p1's frame log (M02's "log") is started unless it runs. Returns [p1's
// tick at the press, p1's tick at the release].
_m set ["ride", {
    params ["_key", "_secs"];
    ["p1", { if (isNil "acc_m02_logEh") then { call ((call skd_lib_acceptance_m02) get "log") }; true }] call skd_fnc_on;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
    ["p1", { diag_tickTime > (_this select 0) + (_this select 1) || { (player getVariable ["agh_climbState", "OFF"]) in ["AT_TOP", "OFF"] } }, format ["%1 is held %2 s", _key, _secs], _secs + 15, [_t0, _secs]] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
    private _t1 = ["p1", { diag_tickTime }] call skd_fnc_on;
    [_t0, _t1]
}];

// (unit, p1) From M02's frame log between _t0 and _t1, the rows in one of _states: their speed
// from the first such row 0.3 s on to the last (the motor's start aside), [m/s, s, m, rows, the
// farthest a row lies from the straight line through the first and last of them (m), the climb
// states seen, the first and last feet ASL].
_m set ["rate", {
    params ["_t0", "_t1", "_states"];
    private _all = acc_m02_log select { (_x select 0) >= _t0 && { (_x select 0) <= _t1 } };
    private _seen = [];
    { _seen pushBackUnique (_x select 1) } forEach _all;
    private _rows = _all select { (_x select 1) in _states };
    if (count _rows < 3) exitWith { [0, 0, 0, count _rows, 0, _seen, [], []] };
    private _ts = ((_rows select 0) select 0) + 0.3;
    _rows = _rows select { (_x select 0) >= _ts };
    if (count _rows < 3) exitWith { [0, 0, 0, count _rows, 0, _seen, [], []] };
    private _a = (_rows select 0) select 2;
    private _b = (_rows select (count _rows - 1)) select 2;
    private _dt = ((_rows select (count _rows - 1)) select 0) - ((_rows select 0) select 0);
    private _d = _b vectorDiff _a;
    private _len = vectorMagnitude _d;
    private _n = if (_len > 0) then { _d vectorMultiply (1 / _len) } else { [0, 0, 1] };
    private _off = 0;
    { private _w = (_x select 2) vectorDiff _a; _off = _off max (vectorMagnitude (_w vectorDiff (_n vectorMultiply (_w vectorDotProduct _n)))) } forEach _rows;
    [if (_dt > 0) then { _len / _dt } else { 0 }, _dt, _len, count _rows, _off, _seen, _a, _b]
}];

// (p1) From M02's frame log between _t0 and _t1: [the farthest p1's feet moved from where they
// were at _t0 (m), the climb states seen].
_m set ["moved", {
    params ["_t0", "_t1"];
    private _rows = acc_m02_log select { (_x select 0) >= _t0 && { (_x select 0) <= _t1 } };
    if (_rows isEqualTo []) exitWith { [-1, []] };
    private _p0 = (_rows select 0) select 2;
    private _far = 0;
    private _seen = [];
    { _far = _far max ((_x select 2) distance _p0); _seen pushBackUnique (_x select 1) } forEach _rows;
    [_far, _seen]
}];

// (body) _secs s pass on p1's clock.
_m set ["pass", { _this call ((call skd_lib_acceptance_m03) get "pass") }];

// (unit) Starts pulling the trigger of _u's gun four times a second with the engine's own fire,
// as a player pulls it, while acc_m04_pull is true; each pull is kept in acc_m04_pulls as
// [tick, gun state this machine reads, rounds in the gun, current weapon, climb state]. Also
// counts every shot of agh_ammo_gun by _u in acc_m04_shots, [tick, ...].
_m set ["trigger", {
    params ["_u"];
    acc_m04_pullUnit = _u;
    acc_m04_pull = true;
    acc_m04_pulls = [];
    acc_m04_shots = [];
    acc_m04_nextPull = 0;
    if (!isNil "acc_m04_shotsEh") then { (acc_m04_shotsEh select 0) removeEventHandler ["Fired", acc_m04_shotsEh select 1] };
    acc_m04_shotsEh = [_u, _u addEventHandler ["Fired", { if ((_this select 4) isEqualTo "agh_ammo_gun") then { acc_m04_shots pushBack [diag_tickTime, _this select 4] } }]];
    if (!isNil "acc_m04_pullEh") then { removeMissionEventHandler ["EachFrame", acc_m04_pullEh] };
    acc_m04_pullEh = addMissionEventHandler ["EachFrame", {
        if (acc_m04_pull && { diag_tickTime >= acc_m04_nextPull } && { count acc_m04_pulls < 400 }) then {
            acc_m04_nextPull = diag_tickTime + 0.25;
            private _u = acc_m04_pullUnit;
            acc_m04_pulls pushBack [diag_tickTime, _u getVariable ["agh_gunState", ""], _u ammo "agh_gun", currentWeapon _u, _u getVariable ["agh_climbState", "OFF"]];
            _u forceWeaponFire ["agh_gun", "agh_single"];
        };
    }];
    true
}];

// (unit) Ends "trigger": [pulls, shots].
_m set ["triggerStop", {
    acc_m04_pull = false;
    if (!isNil "acc_m04_pullEh") then { removeMissionEventHandler ["EachFrame", acc_m04_pullEh] };
    acc_m04_pullEh = nil;
    if (!isNil "acc_m04_shotsEh") then { (acc_m04_shotsEh select 0) removeEventHandler ["Fired", acc_m04_shotsEh select 1] };
    acc_m04_shotsEh = nil;
    [missionNamespace getVariable ["acc_m04_pulls", []], missionNamespace getVariable ["acc_m04_shots", []]]
}];

// (body) p1 gets on the line by firing at the face of the scene from _dist m south of it, _side m
// east, standing on the ground facing north. Needs agh_decided recorded on the server. Returns
// [line anchor, shot, decision, p1's feet when it fired]. Fails, as the check's staging, when
// the shot does not catch.
_m set ["onLine", {
    params ["_top", "_fy", ["_dist", 6], ["_side", 0]];
    private _m4 = call skd_lib_acceptance_m04;
    private _unit = ["p1"] call skd_fnc_player;
    [_unit, _top, _fy, _dist, _side] call (_m4 get "standAt");
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = ["p1", _unit, [_top, _fy, _side] call (_m4 get "aimFace")] call (_m4 get "fire");
    private _dec = [_seen] call ((call skd_lib_acceptance_m01) get "decided");
    ["the shot that is to put p1 on the line: [fire, contact, aim], the decision", [_shot, _dec]] call skd_fnc_evidence;
    [_dec select [1, 2], "==", ["agh_gun_hook", "catch"], "the gun's hook catches on the lip (the check's staging)"] call skd_fnc_expect;
    private _line = [] call (_m4 get "line");
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isNotEqualTo "OFF" }, "p1 is on the line", 10] call skd_fnc_waitUntil;
    [_line, _shot, _dec, (_shot select 0) select 5]
}];

// (body) p1 fires past the range: it stands 12 m south of the face, _side m east, facing south,
// away from it, and fires up into the open sky, at a point 25 m further south and 45 m up, 51 m
// away, where nothing lies for the hook to touch. With _stand false p1 fires from where it is,
// already stood there. Returns [shot, decision, p1's feet at the shot].
_m set ["skyShot", {
    params ["_top", "_fy", ["_side", 0], ["_forge", ""], ["_stand", true]];
    private _m4 = call skd_lib_acceptance_m04;
    private _unit = ["p1"] call skd_fnc_player;
    if (_stand) then { [_unit, _top, _fy, 12, _side, 180] call (_m4 get "standAt") };
    private _at = ["p1", { getPosASL player }] call skd_fnc_on;
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = ["p1", _unit, _at vectorAdd [0, -25, 46.5], _forge] call (_m4 get "fire");
    private _dec = [_seen, 10] call ((call skd_lib_acceptance_m01) get "decided");
    [_shot, _dec, _at]
}];

// (body) _unit (p1's) is put on the ground _dist m south of the face, _side m east, facing _dir
// (north, the face, by default), healed, standing still.
_m set ["standAt", {
    params ["_unit", "_top", "_fy", ["_dist", 6], ["_side", 0], ["_dir", 0]];
    ["p1", { call ((call skd_lib_acceptance_m00) get "heal") }] call skd_fnc_on;
    private _p = [100 + _side, _fy - _dist];
    ["p1", [_p select 0, _p select 1, getTerrainHeightASL _p], _dir] call skd_fnc_place;
    ["p1", { call ((call skd_lib_acceptance_m00) get "standing") && { vectorMagnitude velocity player < 0.05 } }, "p1 stands still where it is to fire", 15] call skd_fnc_waitUntil;
}];

// (body) The cleanups every check of M04 registers: M00's (ACE's fatal injuries never for the
// check, a let go, the ropes retrieved); on p1 the check's handlers end, p1 takes damage again
// and, on a line, lets go; on the server "gsWatch" and every "listen" end.
_m set ["cleanup", {
    call ((call skd_lib_acceptance_m00) get "cleanup");
    [{
        if (!isNil "acc_m04_firedEh") then { (acc_m04_firedEh select 0) removeEventHandler ["Fired", acc_m04_firedEh select 1]; acc_m04_firedEh = nil };
        if (!isNil "acc_m04_trackEh") then { removeMissionEventHandler ["EachFrame", acc_m04_trackEh]; acc_m04_trackEh = nil };
        call ((call skd_lib_acceptance_m04) get "triggerStop");
        if (!isNil "acc_m04_offEh") then { removeMissionEventHandler ["EachFrame", acc_m04_offEh]; acc_m04_offEh = nil };
        call ((call skd_lib_acceptance_m02) get "logStop");
        call ((call skd_lib_acceptance_m02) get "unlisten");
        call ((call skd_lib_acceptance_m01) get "unlisten");
        if !((player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF") then { [player] call agh_fnc_letGo };
        player allowDamage true;
    }, [], "p1"] call skd_fnc_cleanup;
    [{
        call ((call skd_lib_acceptance_m04) get "gsStop");
        call ((call skd_lib_acceptance_m01) get "unlisten");
        { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder");
    }, [], "server"] call skd_fnc_cleanup;
}];

// (body) The scene, p1 with the gun, the cleanups and agh_decided recorded on the server; p1
// rested. Returns [top, face y].
_m set ["begin", {
    params [["_mags", []], ["_items", []]];
    private _m4 = call skd_lib_acceptance_m04;
    call (_m4 get "cleanup");
    ["server", "agh_decided"] call skd_fnc_record;
    ["p1", { call ((call skd_lib_acceptance_m02) get "rested") }] call skd_fnc_on;
    (call (_m4 get "scene")) params ["_top", "_fy"];
    ["p1", { _this call ((call skd_lib_acceptance_m04) get "kit") }, [["p1"] call skd_fnc_player, _mags, _items]] call skd_fnc_on;
    [_top, _fy]
}];

_m
