// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
//
// The backend's helpers for the grapple gun (docs/testing.md, "The backend's checks"). Compiled on every
// machine as skd_lib_backend_gun; `call skd_lib_backend_gun` defines bk_gun on the machine that calls it and
// returns it, a HashMap of code. The helpers marked "body" call skd_fnc_* functions and run only in a check's
// body; every other helper runs on any machine, inside code sent there.

bk_gun = createHashMapFromArray [
    // --- on any machine -----------------------------------------------------------------------------

    // [unit] call arm, where the unit is local: the grapple gun in the handgun slot and in hand, with no spare of
    // its magazine. The server's word loads it (agh_fnc_gunWatch).
    ["arm", {
        params ["_u"];
        if (handgunWeapon _u isNotEqualTo "") then { _u removeWeapon handgunWeapon _u };
        _u removeMagazines "agh_gun_hook";
        _u addWeapon "agh_gun";
        _u selectWeapon "agh_gun";
        true
    }],

    // [unit] call ammo, where the unit is local: the rounds in the grapple gun, or -1 without one.
    ["ammo", {
        params ["_u"];
        if (handgunWeapon _u isNotEqualTo "agh_gun") exitWith { -1 };
        _u ammo "agh_gun"
    }],

    // [unit, targetASL, speed] call fire, scheduled where the unit is local: pulls the gun's trigger with the
    // engine's own fire (forceWeaponFire), up to four tries a second apart while nothing leaves. A script cannot
    // aim, so a frame after the hook leaves the muzzle it is steered from there onto the target in a straight
    // flight at the speed given, under gravity; with targetASL [] it flies as fired. Returns the pairs of a
    // HashMap: fired, tries, origin (as the mod recorded it), report (the mod's own landing report, from the
    // hook's first HitPart, or []), goneS (seconds from the shot until the hook is gone), last (its last
    // position). With fired false, nothing left the gun.
    ["fire", {
        params ["_u", ["_target", []], ["_speed", 80], ["_tries", 4]];
        bk_gunState = createHashMapFromArray [["proj", objNull], ["report", []], ["aim", [_target, _speed]]];
        private _eh = _u addEventHandler ["FiredMan", {
            params ["_u", "", "", "", "_ammo", "", "_p"];
            if (_ammo != "agh_ammo_gun") exitWith {};
            bk_gunState set ["proj", _p];
            _p addEventHandler ["HitPart", {
                params ["_p", "_object", "", "_pos", "_velocity", "_normal"];
                if ((bk_gunState get "report") isEqualTo []) then {
                    bk_gunState set ["report", [(_p getVariable ["agh_throw", []]) param [2, []], _pos, _normal, _object, _velocity]];
                };
            }];
            [{
                params ["_p"];
                if (isNull _p) exitWith {};
                (bk_gunState get "aim") params ["_target", "_speed"];
                private _rec = _p getVariable ["agh_throw", []];
                if (_target isNotEqualTo [] && { _rec isNotEqualTo [] }) then {
                    private _o = _rec select 2;
                    _p setPosASL _o;
                    private _d = _target vectorDiff _o;
                    private _tt = ((vectorMagnitude _d) / _speed) max 0.01;
                    _p setVelocity ((_d vectorMultiply (1 / _tt)) vectorAdd [0, 0, 4.905 * _tt]);
                };
            }, [_p]] call CBA_fnc_execNextFrame;
        }];
        _u selectWeapon "agh_gun";
        private _n = 0;
        waitUntil {
            _n = _n + 1;
            _u forceWeaponFire ["agh_gun", "agh_single"];
            private _t = diag_tickTime;
            waitUntil { !isNull (bk_gunState get "proj") || { diag_tickTime - _t > 1 } };
            !isNull (bk_gunState get "proj") || { _n >= _tries }
        };
        _u removeEventHandler ["FiredMan", _eh];
        private _out = createHashMapFromArray [["fired", false], ["tries", _n], ["origin", []], ["report", []], ["goneS", -1], ["last", []]];
        private _p = bk_gunState get "proj";
        if (isNull _p) exitWith { _out apply { [_x, _y] } };
        private _origin = (_p getVariable ["agh_throw", []]) param [2, []];
        private _t0 = diag_tickTime;
        private _last = getPosASL _p;
        waitUntil { if (!isNull _p) then { _last = getPosASL _p }; isNull _p || { diag_tickTime - _t0 > 10 } };
        _out set ["fired", true];
        _out set ["origin", _origin];
        _out set ["report", bk_gunState get "report"];
        _out set ["goneS", diag_tickTime - _t0];
        _out set ["last", _last];
        _out apply { [_x, _y] }
    }],

    // [unit] call tryFire, scheduled where the unit is local: pulls the gun's trigger once with the engine's own
    // fire and waits 1 s; returns [whether a hook of the gun left, the rounds in the gun after].
    ["tryFire", {
        params ["_u"];
        bk_gunTry = 0;
        private _eh = _u addEventHandler ["FiredMan", { if ((_this select 4) isEqualTo "agh_ammo_gun") then { bk_gunTry = bk_gunTry + 1 } }];
        _u forceWeaponFire ["agh_gun", "agh_single"];
        private _t = diag_tickTime;
        waitUntil { diag_tickTime - _t > 1 };
        _u removeEventHandler ["FiredMan", _eh];
        [bk_gunTry > 0, _u ammo "agh_gun"]
    }],

    // [unit, seconds] call rideFor, scheduled where the unit is local, on its line: holds climb up for the
    // seconds given and lets go of the key; returns [the length along the line before, after, seconds taken].
    ["rideFor", {
        params ["_u", "_s", ["_input", "up"]];
        private _l0 = agh_climb_hold get "len";
        private _t0 = diag_tickTime;
        [_u, _input] call agh_fnc_setClimbInput;
        waitUntil { diag_tickTime - _t0 >= _s || { isNil "agh_climb_hold" } };
        private _t1 = diag_tickTime;
        if (isNil "agh_climb_hold") exitWith { [_l0, -1, _t1 - _t0] };
        private _l1 = agh_climb_hold get "len";
        [_u, "none"] call agh_fnc_setClimbInput;
        [_l0, _l1, _t1 - _t0]
    }],

    // --- in the body ---------------------------------------------------------------------------------

    // [machine] call armP1 (body): the machine's player carries the grapple gun in hand, and the server has it
    // LOADED and the machine one round in it.
    ["armP1", {
        params [["_m", "p1"]];
        private _u = [_m] call skd_fnc_player;
        // A gun taken away and given back within the server's half-second look is the same gun to it, loaded
        // only after two more looks (backend/gun/ITM-04-a-gun-swapped-for-the-loaded-one-loads): the gun goes
        // first, until the server sees it gone, so the new one is a gun taken up.
        [_m, { if (handgunWeapon (_this select 0) isNotEqualTo "") then { (_this select 0) removeWeapon handgunWeapon (_this select 0) }; true }, [_u]] call skd_fnc_on;
        ["server", { !((_this select 0) in agh_gun_carrying) }, format ["the server sees %1 without the gun", _m], 5, [_u]] call skd_fnc_waitUntil;
        [_m, { [_this select 0] call (call skd_lib_backend_gun get "arm") }, [_u]] call skd_fnc_on;
        ["server", { ((_this select 0) getVariable ["agh_gunState", ""]) isEqualTo "LOADED" }, format ["the server has %1's gun LOADED", _m], 10, [_u]] call skd_fnc_waitUntil;
        private _ok = [_m, { ([_this select 0] call (call skd_lib_backend_gun get "ammo")) == 1 }, format ["%1's gun holds its hook", _m], 10, [_u]] call skd_fnc_tryWaitUntil;
        if (!_ok) then {
            ["the server's gun state, reels and carriers", ["server", { [(_this select 0) getVariable ["agh_gunState", ""], agh_gun_reels, agh_gun_carrying] }, [_u]] call skd_fnc_on] call skd_fnc_evidence;
            [_m, { [handgunWeapon (_this select 0), handgunMagazine (_this select 0), (_this select 0) ammo "agh_gun"] }, [_u]] call skd_fnc_on;
        };
        [_ok, "==", true, format ["%1's gun holds its hook", _m]] call skd_fnc_expect;
        _u
    }],

    // [machine, targetASL, speed] call shoot (body): the machine's player fires the gun at the target and the
    // server decides it within 8 s; returns [the shot's HashMap, the agh_decided arguments, the line anchors new
    // on the server, the agh_soundPlayed arguments new on the server]. Needs agh_decided and agh_soundPlayed
    // recorded on the server.
    ["shoot", {
        params ["_m", "_target", ["_speed", 80]];
        private _u = [_m] call skd_fnc_player;
        private _l0 = allMissionObjects "agh_line_anchor";
        private _d0 = count (["server", "agh_decided"] call skd_fnc_events);
        private _s0 = count (["server", "agh_soundPlayed"] call skd_fnc_events);
        private _t = [_m, { _this call (call skd_lib_backend_gun get "fire") }, [_u, _target, _speed], 30] call skd_fnc_on;
        _t = createHashMapFromArray _t;
        [_t get "fired", "==", true, format ["%1 fires the grapple gun", _m]] call skd_fnc_expect;
        private _dec = ["server", "agh_decided", 8, _d0] call skd_fnc_waitEvent;
        private _snd = ((["server", "agh_soundPlayed"] call skd_fnc_events) select [_s0]) apply { _x get "args" };
        [_t, _dec, (allMissionObjects "agh_line_anchor") - _l0, _snd]
    }],

    // [machine, scene] call stand (body): the machine's player stands 14 m south of the stack's south face,
    // below lip A, facing it, at rest, and the server has them there. Returns where they stand.
    ["stand", {
        params ["_m", "_scene", ["_back", 14]];
        private _u = [_m] call skd_fnc_player;
        private _b = _scene get "belowA";
        private _pos = [_b select 0, (_b select 1) - _back, getTerrainHeightASL [_b select 0, (_b select 1) - _back]];
        [_m, _pos, 0] call skd_fnc_place;
        [_m, { isTouchingGround (_this select 0) && { vectorMagnitude velocity (_this select 0) < 0.1 } }, format ["%1 stands still", _m], 10, [_u]] call skd_fnc_waitUntil;
        ["server", { ((getPosASL (_this select 0)) distance2D (_this select 1)) < 1 }, format ["the server has %1 where %1 stands", _m], 10, [_u, _pos]] call skd_fnc_waitUntil;
        [_m, { getPosASL (_this select 0) }, [_u]] call skd_fnc_on
    }],

    // [scene] call faceTarget (body): a point on the stack's south face 0.3 m below lip A, where a hook that
    // touches catches on the lip above (ROPE-03).
    ["faceTarget", {
        params ["_scene"];
        private _b = _scene get "belowA";
        [_b select 0, 1040 - 1.24 + 0.05, (_scene get "topZ") - 0.3]
    }],

    // [machine, scene] call onLine (body): the machine's player, armed, stands below lip A and fires at it; the
    // hook catches and the player is on the line. Returns [the line, where the player stood, the shot's HashMap].
    ["onLine", {
        params ["_m", "_scene"];
        private _u = [_m] call (bk_gun get "armP1");
        private _stood = [_m, _scene] call (bk_gun get "stand");
        ([_m, [_scene] call (bk_gun get "faceTarget")] call (bk_gun get "shoot")) params ["_t", "_dec", "_lines"];
        [_dec select [2, 2], "==", ["catch", ""], "the grapple gun's hook catches"] call skd_fnc_expect;
        [count _lines, "==", 1, "one line is up"] call skd_fnc_expect;
        private _line = _lines param [0, objNull];
        [_m, { ((_this select 0) getVariable ["agh_climbState", "OFF"]) isEqualTo "HOLDING" && { !isNil "agh_climb_hold" } }, format ["%1 is on the line, HOLDING", _m], 10, [_u]] call skd_fnc_waitUntil;
        [_line, _stood, _t]
    }],

    // [machine] call logStart (body): the server records, each frame, every change of the machine's player's gun
    // state, [server time, state], in bk_gunLog, from now on.
    ["logStart", {
        params [["_m", "p1"]];
        private _u = [_m] call skd_fnc_player;
        ["server", {
            params ["_u"];
            if (!isNil "bk_gunLogEh") then { removeMissionEventHandler ["EachFrame", bk_gunLogEh] };
            bk_gunLog = [[time, _u getVariable ["agh_gunState", ""]]];
            bk_gunLogUnit = _u;
            bk_gunLogEh = addMissionEventHandler ["EachFrame", {
                private _s = bk_gunLogUnit getVariable ["agh_gunState", ""];
                if (_s isNotEqualTo ((bk_gunLog select -1) select 1)) then { bk_gunLog pushBack [time, _s] };
            }];
            true
        }, [_u]] call skd_fnc_on;
        [{ if (!isNil "bk_gunLogEh") then { removeMissionEventHandler ["EachFrame", bk_gunLogEh]; bk_gunLogEh = nil } }, [], "server"] call skd_fnc_cleanup;
    }],

    // [machine, ceiling] call expectBack (body): the hook comes back: in the server's log since logStart, the gun
    // goes REELING and then LOADED within the ceiling, no line is left on the server, and the machine's gun
    // holds its hook. Returns the seconds from REELING to LOADED as the server saw them.
    ["expectBack", {
        params ["_m", "_ceiling"];
        private _u = [_m] call skd_fnc_player;
        ["server", {
            private _r = bk_gunLog findIf { (_x select 1) isEqualTo "REELING" };
            _r >= 0 && { ((bk_gunLog select [_r]) findIf { (_x select 1) isEqualTo "LOADED" }) >= 0 }
        }, "the server has the gun REELING and then LOADED", _ceiling + 5] call skd_fnc_waitUntil;
        private _log = ["server", { bk_gunLog }] call skd_fnc_on;
        ["the server's log of the gun state, [time, state]", _log] call skd_fnc_evidence;
        private _r = _log findIf { (_x select 1) isEqualTo "REELING" };
        private _l = _r + ((_log select [_r]) findIf { (_x select 1) isEqualTo "LOADED" });
        private _s = ((_log select _l) select 0) - ((_log select _r) select 0);
        [_s, "<=", _ceiling, format ["the reel takes at most %1 s", _ceiling]] call skd_fnc_expect;
        ["server", { count ((allMissionObjects "agh_line_anchor") select { !(_x getVariable ["agh_rope_removed", false]) }) == 0 }, "no line is left on the server", 5] call skd_fnc_waitUntil;
        [_m, { ([_this select 0] call (call skd_lib_backend_gun get "ammo")) == 1 }, format ["%1's gun holds its hook again", _m], 5, [_u]] call skd_fnc_waitUntil;
        _s
    }],

    // [line, machines] call expectDrawn (body): each machine draws the line as the server's line, every point
    // within 1 m of it (MP-01).
    ["expectDrawn", {
        params ["_line", "_machines", ["_ceiling", 10]];
        private _ref = [_line, [_line] call agh_fnc_ropeHands] call agh_fnc_ropePose;
        [_machines, {
            params ["_line", "_ref"];
            private _drawn = _line getVariable ["agh_ropeDrawn", []];
            if (count _drawn < 2) exitWith { 1e9 };
            [_drawn, _ref] call (call skd_lib_backend_rope get "apart")
        }, "<", 1, "every machine draws the line within 1 m of the server's line (MP-01)", _ceiling, [_line, _ref]] call skd_fnc_expectEach;
        _ref
    }],

    // [machines] call cleanup (body): registers what puts the gun back as the session started: on the server
    // every line goes and no reel is left; on each machine with a player, or those given, the hold ends and the
    // player carries no grapple gun.
    ["cleanup", {
        params [["_machines", call (call skd_lib_backend_rope get "players")]];
        [{
            { [_x] call agh_fnc_lineRemove } forEach (allMissionObjects "agh_line_anchor");
            agh_gun_reels = [];
            { _x setVariable ["agh_gunState", nil, true] } forEach allUnits;
            agh_gun_carrying = [];
        }, [], "server"] call skd_fnc_cleanup;
        {
            [{
                if (!isNil "agh_climb_hold") then { [agh_climb_hold get "unit", "removed"] call agh_fnc_holdEnd };
                if (!isNull player) then {
                    if (handgunWeapon player isEqualTo "agh_gun") then { player removeWeapon "agh_gun" };
                    player removeMagazines "agh_gun_hook";
                    // A player woken from unconsciousness lies prone; the next test stands it up.
                    if (alive player && { stance player isNotEqualTo "STAND" }) then { player switchMove "AmovPercMstpSrasWrflDnon" };
                };
            }, [], _x] call skd_fnc_cleanup;
        } forEach _machines;
    }]
];
bk_gun
