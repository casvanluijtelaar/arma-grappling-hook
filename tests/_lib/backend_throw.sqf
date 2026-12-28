// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
//
// The backend's helpers for the thrown hook (docs/testing.md, "The backend's checks"). Compiled on every
// machine as skd_lib_backend_throw; `call skd_lib_backend_throw` defines bk_throw on the machine that calls
// it and returns it, a HashMap of code. The helpers marked "body" call skd_fnc_* functions and run only in a
// check's body; every other helper runs on any machine, inside code sent there.

bk_throw = createHashMapFromArray [
    // --- on any machine -----------------------------------------------------------------------------

    // [xy, fromZ] call topAt: the first surface straight down at xy from fromZ, or [].
    ["topAt", {
        params ["_xy", "_z"];
        private _ix = lineIntersectsSurfaces [[_xy select 0, _xy select 1, _z], [_xy select 0, _xy select 1, _z - 60], objNull, objNull, true, 1, "GEOM", "VIEW"];
        if (_ix isEqualTo []) then { [] } else { (_ix select 0) select 0 }
    }],

    // [unit, magazine, targetASL, angle, forgery] call throw, scheduled where the unit is local: throws the hook
    // with the game's own throw (forceWeaponFire with the hook's muzzle), up to four tries, as a throw at times
    // does not leave the hand (research/tests/hook-projectile). A script cannot aim, so a frame after the hook
    // leaves the hand it is put on the arc from where it left the hand to the target, arriving at angle degrees
    // below level (negative: rising); with an angle that is a velocity instead it leaves the hand at that, wherever the
    // target; with targetASL [] it flies as thrown. A forgery, [item, touchedASL, originShift, arrival], is a landing report for this throw sent to the server in that frame, while the hook flies,
    // with the origin the mod recorded shifted by originShift. Returns the pairs of a HashMap, so they cross the network: thrown, tries, origin (as the
    // mod recorded it), speed and sin (of the elevation) a frame after the throw and at (where the hook was then), report (the mod's own
    // landing report, read from the hook's first HitPart, or []), contactS (seconds from the throw until the
    // hook is gone), drawnS (seconds from then until this machine draws a new rope, -1: none within 3 s), last
    // (the hook's last position).
    ["throw", {
        params ["_u", "_mag", ["_target", []], ["_angle", 45], ["_forgery", []]];
        private _muzzle = ["agh_muzzle_hook_short", "agh_muzzle_hook_long"] select (_mag == "agh_hook_long");
        if (backpack _u isEqualTo "") then { _u addBackpack "B_AssaultPack_rgr" };
        if !(_mag in magazines _u) then { _u addMagazine _mag };
        bk_throwState = createHashMapFromArray [["proj", objNull], ["shot", []], ["report", []], ["aim", [_target, _angle]], ["forgery", _forgery]];
        private _ropesBefore = +agh_rope_list;
        private _eh = _u addEventHandler ["FiredMan", {
            params ["_u", "", "", "", "_ammo", "_mag", "_p"];
            if (_ammo != "agh_ammo_hook") exitWith {};
            bk_throwState set ["proj", _p];
            _p setVariable ["bk_u", _u];
            _p setVariable ["bk_mag", _mag];
            _p addEventHandler ["HitPart", {
                params ["_p", "_object", "", "_pos", "_velocity", "_normal"];
                if ((bk_throwState get "report") isEqualTo []) then {
                    bk_throwState set ["report", [_p getVariable ["bk_u", objNull], _p getVariable ["bk_mag", ""], (_p getVariable ["agh_throw", [0, 0, []]]) select 2, _pos, _normal, _object, _velocity]];
                };
            }];
            [{
                params ["_p", "_u"];
                if (isNull _p) exitWith {};
                private _rec = _p getVariable ["agh_throw", []];
                private _v = velocity _p;
                bk_throwState set ["shot", [_rec param [2, []], vectorMagnitude _v, (vectorNormalized _v) select 2, getPosASL _p]];
                (bk_throwState get "aim") params ["_target", "_angle"];
                if (_target isNotEqualTo [] && { _rec isNotEqualTo [] }) then {
                    // Put as far along the arc as it has flown: put back to where it left the hand, it would lie behind the
                    // end of its loose rope, which the mod holds AGH_LOOSE_BACK behind where the hook was, after a frame
                    // that carried it further than that.
                    private _o = _rec select 2;
                    private _flown = ((getPosASL _p) distance _o) / ((vectorMagnitude _v) max 1);
                    private _d = _target vectorDiff _o;
                    private _h = vectorMagnitude [_d select 0, _d select 1, 0];
                    private _tt = sqrt ((((_d select 2) + _h * tan (if (_angle isEqualType []) then { 45 } else { _angle })) / 4.905) max 0.0225);
                    private _v0 = if (_angle isEqualType []) then { _angle } else { (_d vectorMultiply (1 / _tt)) vectorAdd [0, 0, 4.905 * _tt] };
                    // The mod's record of the launch is this throw's.
                    _rec set [3, _v0];
                    _p setPosASL (_o vectorAdd (_v0 vectorMultiply _flown) vectorAdd [0, 0, -4.905 * _flown * _flown]);
                    _p setVelocity (_v0 vectorAdd [0, 0, -9.81 * _flown]);
                };
                private _f = bk_throwState get "forgery";
                if (_f isNotEqualTo [] && { _rec isNotEqualTo [] }) then {
                    _f params ["_fItem", "_fTouched", ["_fShift", [0, 0, 0]], ["_fArrival", []]];
                    [_u, _fItem, (_rec select 2) vectorAdd _fShift, _fTouched, [0, 0, 1], objNull, _fArrival] remoteExecCall ["agh_fnc_srvLanding", 2];
                };
            }, [_p, _u]] call CBA_fnc_execNextFrame;
        }];
        private _tries = 0;
        waitUntil {
            _tries = _tries + 1;
            _u forceWeaponFire [_muzzle, _muzzle];
            private _t = diag_tickTime;
            waitUntil { !isNull (bk_throwState get "proj") || { diag_tickTime - _t > 3 } };
            !isNull (bk_throwState get "proj") || { _tries >= 4 }
        };
        _u removeEventHandler ["FiredMan", _eh];
        private _out = createHashMapFromArray [["thrown", false], ["tries", _tries], ["origin", []], ["speed", 0], ["sin", 0],
            ["report", []], ["contactS", -1], ["drawnS", -1], ["last", []]];
        private _p = bk_throwState get "proj";
        if (isNull _p) exitWith { _out apply { [_x, _y] } };
        private _t0 = diag_tickTime;
        private _last = getPosASL _p;
        waitUntil { if (!isNull _p) then { _last = getPosASL _p }; isNull _p || { diag_tickTime - _t0 > 15 } };
        private _tc = diag_tickTime;
        private _drawn = -1;
        waitUntil {
            private _new = agh_rope_list select { !(_x in _ropesBefore) && { !isNil { _x getVariable "agh_ropeDrawn" } } };
            if (_new isNotEqualTo []) then { _drawn = diag_tickTime - _tc };
            _drawn >= 0 || { diag_tickTime - _tc > 3 }
        };
        (bk_throwState get "shot") params [["_origin", []], ["_speed", 0], ["_sin", 0], ["_at", []]];
        _out set ["at", _at];
        _out set ["thrown", true];
        _out set ["origin", _origin];
        _out set ["speed", _speed];
        _out set ["sin", _sin];
        _out set ["report", bk_throwState get "report"];
        _out set ["contactS", _tc - _t0];
        _out set ["drawnS", _drawn];
        _out set ["last", _last];
        _out apply { [_x, _y] }
    }],

    // --- in the body ---------------------------------------------------------------------------------

    // [] call stack (body): two containers stacked with simulation off at [1000, 1040], their top an edge.
    // Waits until p1 has them. Returns a HashMap: ground, topZ, southY (the south lip's y), x0, y0.
    ["stack", {
        params [["_x0", 1000], ["_y0", 1040]];
        private _first = ["Land_Cargo20_military_green_F", [_x0, _y0, getTerrainHeightASL [_x0, _y0]], 0] call skd_fnc_create;
        _first enableSimulationGlobal false;
        private _base = getPosASL _first;
        private _bb = boundingBoxReal _first;
        private _h = ((_bb select 1) select 2) - ((_bb select 0) select 2);
        private _c = ["Land_Cargo20_military_green_F", _base vectorAdd [0, 0, _h], 0] call skd_fnc_create;
        _c enableSimulationGlobal false;
        _c setPosASL (_base vectorAdd [0, 0, _h]);
        private _ground = getTerrainHeightASL [_x0, _y0 - 5];
        private _topZ = ([[_x0, _y0], _ground + 20] call (bk_throw get "topAt")) param [2, -1];
        [_topZ - _ground, ">", 5, "the stack's top stands more than 5 m above the ground"] call skd_fnc_expect;
        ["p1", {
            params ["_x0", "_y0", "_ground", "_topZ"];
            private _t = [[_x0, _y0], _ground + 20] call (call skd_lib_backend_throw get "topAt");
            _t isNotEqualTo [] && { abs ((_t select 2) - _topZ) < 0.05 }
        }, "p1 has the stack", 20, [_x0, _y0, _ground, _topZ]] call skd_fnc_waitUntil;
        createHashMapFromArray [["ground", _ground], ["topZ", _topZ], ["southY", _y0 - 1.24], ["x0", _x0], ["y0", _y0]]
    }],

    // [posASL, dir] call stand (body): p1 stands there, at rest, and the server has p1 there.
    ["stand", {
        params ["_pos", "_dir"];
        private _u = ["p1"] call skd_fnc_player;
        ["p1", _pos, _dir] call skd_fnc_place;
        ["p1", { isTouchingGround (_this select 0) && { vectorMagnitude velocity (_this select 0) < 0.1 } }, "p1 stands still", 10, [_u]] call skd_fnc_waitUntil;
        ["server", { ((getPosASL (_this select 0)) distance2D (_this select 1)) < 1 }, "the server has p1 where p1 stands", 10, [_u, _pos]] call skd_fnc_waitUntil;
    }],

    // [code, args] call outcome (body): runs the code in the body, then waits until the server's time is 4 s
    // on, past the 2 s a landing report may wait for its throw, and every hook it took has its rope, and returns what the server made of it:
    // [the code's value, the agh_decided arguments new on the server, the anchors new on the server, the
    // holders new on the server, the agh_soundPlayed arguments new on the server]. Needs agh_decided and
    // agh_soundPlayed recorded on the server. For a step that expects a decision, decideP1 below is quicker.
    ["outcome", {
        params ["_code", ["_args", []]];
        private _a0 = allMissionObjects "agh_anchor";
        private _h0 = allMissionObjects "agh_hook_holder";
        private _d0 = count (["server", "agh_decided"] call skd_fnc_events);
        private _s0 = count (["server", "agh_soundPlayed"] call skd_fnc_events);
        private _v = _args call _code;
        private _t0 = ["server", { time }] call skd_fnc_on;
        ["server", { time > (_this select 0) + 4 && { agh_lay_queue isEqualTo [] } }, "the server's time is 4 s on and no hook waits for its rope", 25, [_t0]] call skd_fnc_waitUntil;
        [_v, ((["server", "agh_decided"] call skd_fnc_events) select [_d0]) apply { _x get "args" },
            (allMissionObjects "agh_anchor") - _a0, (allMissionObjects "agh_hook_holder") - _h0,
            ((["server", "agh_soundPlayed"] call skd_fnc_events) select [_s0]) apply { _x get "args" }]
    }],

    // [magazine, targetASL, angle, forgery] call decideP1 (body): p1 throws (throw above) and the server
    // decides it, within 25 s, the time a hook may take to fall and lie still in it; returns [the throw's HashMap, the agh_decided arguments, the anchors new on the
    // server, the holders new on the server, the agh_soundPlayed arguments new on the server]. Needs
    // agh_decided and agh_soundPlayed recorded on the server.
    ["decideP1", {
        params ["_mag", ["_target", []], ["_angle", 45], ["_forgery", []]];
        private _u = ["p1"] call skd_fnc_player;
        private _a0 = allMissionObjects "agh_anchor";
        private _h0 = allMissionObjects "agh_hook_holder";
        private _d0 = count (["server", "agh_decided"] call skd_fnc_events);
        private _s0 = count (["server", "agh_soundPlayed"] call skd_fnc_events);
        private _t = ["p1", { _this call (call skd_lib_backend_throw get "throw") }, [_u, _mag, _target, _angle, _forgery], 30] call skd_fnc_on;
        _t = createHashMapFromArray _t;
        [_t get "thrown", "==", true, format ["p1 throws the %1", _mag]] call skd_fnc_expect;
        private _dec = ["server", "agh_decided", 25, _d0] call skd_fnc_waitEvent;
        // The sound, the anchor and the holder are made in the frame of the decision.
        private _snd = ((["server", "agh_soundPlayed"] call skd_fnc_events) select [_s0]) apply { _x get "args" };
        [_t, _dec, (allMissionObjects "agh_anchor") - _a0, (allMissionObjects "agh_hook_holder") - _h0, _snd]
    }]
];
bk_throw
