// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// SPK-10's helpers (plan/implementation-plan.md, section 4). call skd_lib_backend_spk10 returns a HashMap of
// code; each runs on the machine it is sent to.
bk_spk10 = createHashMapFromArray [
    ["r", { round (_this * 1000) / 1000 }],

    // [name, start, inputs, want, set] call port: steps one of the prototype's scenes from its start with the
    // mod's physics, agh_fnc_physStep, in the prototype's own world (agh_fnc_physBlocks), with the scene's own
    // rules of prototypes/rope/src/physics/climbscene.js and throwscene.js: the climber's hip forces and taut
    // length of each step, or the thrown hook's landing, scraping and catch. Returns [the worst gap to the
    // prototype's points in m, its step, its point, ms a step].
    ["port", {
        params ["_name", "_start", "_inputs", "_want", "_set"];
        private _dt = _set get "dt";
        private _passes = _set get "passes";
        private _stretch = _set get "stretch";
        private _r = [_start] call agh_fnc_physMake;
        private _climb = _name isEqualTo "climb";
        private _top = [_set get "roofHeight", _set get "wallHeight"] select _climb;
        private _world = [[[-9, 9, -8, 0, 0, _top]]] call agh_fnc_physBlocks;
        private _hip = _set get "hip";
        private _landed = false;
        private _caught = false;
        private _worst = 0;
        private _wStep = -1;
        private _wPoint = -1;
        private _spent = 0;
        // The first step and point more than 1 mm off, with both points, to find where a port goes wrong.
        private _first = [];
        // Unscheduled, in one frame, so the time a step takes is the time it runs.
        isNil { {
            private _t0 = diag_tickTime;
            if (_climb) then {
                (_inputs select _forEachIndex) params ["_acc", "_taut"];
                (_r get "acc") set [_hip, _acc];
                [_r, _world, _dt, _passes, _stretch, _taut] call agh_fnc_physStep;
            } else {
                if !(_landed && { [_r, _dt] call agh_fnc_physRest }) then {
                    [_r, _world, _dt, _passes, _stretch, 0] call agh_fnc_physStep;
                    private _p = (_r get "pos") select 0;
                    private _onRoof = (_p select 1) < 0 && { (_p select 2) < _top + 0.07 } && { (_p select 2) > _top - 0.1 };
                    private _onGround = (_p select 2) < 0.07;
                    if (!_caught && { _onRoof || _onGround }) then {
                        if (!_landed) then {
                            _landed = true;
                            private _damp = _r get "damp";
                            for "_i" from 1 to (count _damp - 1) do { _damp set [_i, _set get "ropeDamping"] };
                        };
                        // The claws scrape: a hook slows as on any rough floor, whatever its rope pulls.
                        private _v = (_r get "vel") select 0;
                        private _speed = sqrt ((_v select 0) ^ 2 + (_v select 1) ^ 2);
                        private _left = if (_speed > 0) then { (1 - 0.6 * 9.81 * _dt / _speed) max 0 } else { 0 };
                        (_r get "vel") set [0, [(_v select 0) * _left, (_v select 1) * _left, _v select 2]];
                        if (_onRoof && { (_p select 1) > -0.2 }) then {
                            _caught = true;
                            (_r get "winv") set [0, 0];
                            (_r get "vel") set [0, [0, 0, 0]];
                        };
                    };
                };
            };
            _spent = _spent + (diag_tickTime - _t0);
            private _step = _forEachIndex;
            {
                private _gap = _x distance ((_r get "pos") select _forEachIndex);
                if (_gap > _worst) then { _worst = _gap; _wStep = _step; _wPoint = _forEachIndex };
                if (_gap > 0.001 && { _first isEqualTo [] }) then { _first = [_step, _forEachIndex, _x, (_r get "pos") select _forEachIndex] };
            } forEach _x;
        } forEach _want };
        [_worst, _wStep, _wPoint, 1000 * _spent / (count _want), _first]
    }],

    // [xy, fromZ, ignore] call topAt: the first surface straight down at xy from fromZ, or [].
    ["topAt", {
        params ["_xy", "_fromZ", ["_ignore", objNull]];
        private _h = lineIntersectsSurfaces [[_xy select 0, _xy select 1, _fromZ], [_xy select 0, _xy select 1, _fromZ - 100], _ignore, objNull, true, 1, "GEOM", "VIEW"];
        if (_h isEqualTo []) then { [] } else { (_h select 0) select 0 }
    }],

    // [unit, magazine, targetASL, gun] call shoot, scheduled where the unit is local: throws the hook with the
    // game's own throw, or with gun true fires it from the grapple gun loaded with it, and a frame after it
    // leaves steers it from where it left onto the target at the speed the mod gave it, on the low arc (a script
    // cannot aim). With targetASL [] it flies as thrown or fired. Returns the projectile, its origin, its speed
    // and the velocity it was steered to, or [objNull] when no hook left.
    ["shoot", {
        params ["_u", "_mag", ["_target", []], ["_gun", false], ["_high", false]];
        bk_shot = [objNull, [], 0, []];
        private _eh = _u addEventHandler ["FiredMan", {
            params ["_u", "", "", "", "_ammo", "", "_p"];
            if (_ammo != "agh_ammo_hook") exitWith {};
            bk_shot set [0, _p];
            bk_shot set [5, -1];
            { _p addEventHandler [_x, { if ((bk_shot select 5) < 0) then { bk_shot set [5, time] } }] } forEach ["HitPart", "Deflected"];
            [{
                params ["_p", "_target"];
                if (isNull _p) exitWith {};
                private _o = (_p getVariable ["agh_throw", [0, 0, getPosASL _p]]) select 2;
                private _v = vectorMagnitude velocity _p;
                bk_shot set [1, _o];
                bk_shot set [2, _v];
                if (_target isEqualTo []) exitWith { bk_shot set [3, velocity _p] };
                private _d = _target vectorDiff _o;
                private _h = vectorMagnitude [_d select 0, _d select 1, 0];
                private _z = _d select 2;
                private _g = 9.81;
                private _q = _v ^ 4 - _g * (_g * _h * _h + 2 * _z * _v * _v);
                private _ang = if (_q < 0) then { 45 } else { atan ((_v * _v + ([-1, 1] select (bk_shot param [6, false])) * sqrt _q) / (_g * _h)) };
                private _dir = [_d select 0, _d select 1, 0] vectorMultiply (1 / (_h max 0.001));
                private _vel = (_dir vectorMultiply (_v * cos _ang)) vectorAdd [0, 0, _v * sin _ang];
                _p setPosASL _o;
                _p setVelocity _vel;
                bk_shot set [3, _vel];
            }, [_p, (bk_shot param [4, []])]] call CBA_fnc_execNextFrame;
        }];
        bk_shot set [4, _target];
        bk_shot set [5, -1];
        bk_shot set [6, _high];
        if (_gun) then {
            // The gun comes with its own hook in it; the thrown hook goes in its place.
            removeAllWeapons _u;
            _u addWeapon "agh_gun";
            _u selectWeapon "agh_gun";
            _u removeHandgunItem "agh_gun_hook";
            _u addWeaponItem ["agh_gun", [_mag, 1], true];
            private _t = diag_tickTime;
            waitUntil { ((_u weaponState "agh_gun") select 3) isEqualTo _mag || { diag_tickTime - _t > 3 } };
        } else {
            // The hook alone among p1's throwables: with others the player's hook muzzle does not always load
            // the hook it is given, and forceWeaponFire then throws nothing.
            private _throwables = [];
            { _throwables append getArray (configFile >> "CfgWeapons" >> "Throw" >> _x >> "magazines") } forEach getArray (configFile >> "CfgWeapons" >> "Throw" >> "muzzles");
            { if (_x in _throwables) then { _u removeMagazine _x } } forEach (magazines _u);
            if (backpack _u isEqualTo "") then { _u addBackpack "B_AssaultPack_rgr" };
            _u addMagazine _mag;
        };
        private _muzzle = ["agh_muzzle_hook_short", "agh_muzzle_hook_long"] select (_mag == "agh_hook_long");
        if (!_gun) then {
            private _t = diag_tickTime;
            waitUntil { ((_u weaponState _muzzle) select 3) isEqualTo _mag || { diag_tickTime - _t > 3 } };
        };
        private _tries = 0;
        waitUntil {
            _tries = _tries + 1;
            if (_gun) then { _u forceWeaponFire ["agh_gun", "agh_single"] } else { _u forceWeaponFire [_muzzle, _muzzle] };
            private _t = diag_tickTime;
            waitUntil { !isNull (bk_shot select 0) || { diag_tickTime - _t > 3 } };
            !isNull (bk_shot select 0) || { _tries >= 4 }
        };
        _u removeEventHandler ["FiredMan", _eh];
        private _t = diag_tickTime;
        waitUntil { (bk_shot select 1) isNotEqualTo [] || { isNull (bk_shot select 0) } || { diag_tickTime - _t > 2 } };
        bk_shot select [0, 4]
    }],

    // [] call recStart, on a machine with a player: records in each frame, for the loose ropes made from now on,
    // the gap from each one's first point to the hook it follows while that flies, and what it costs; whether any
    // point lies within 1 m of the map's origin; and whether a loose rope and a new rope's drawing are there.
    ["recStart", {
        bk_rec = createHashMapFromArray [
            ["keys0", keys agh_sim], ["anchors0", allMissionObjects "agh_anchor"], ["entries", createHashMap],
            ["frames", []], ["origin", false], ["t0", time]
        ];
        bk_recEh = addMissionEventHandler ["EachFrame", {
            private _new = (keys agh_sim) - (bk_rec get "keys0");
            private _loose = 0;
            {
                private _e = agh_sim get _x;
                if ((_e get "kind") isEqualTo "loose") then {
                    _loose = _loose + 1;
                    private _rec = (bk_rec get "entries") getOrDefault [_x, createHashMapFromArray [["e", _e], ["t0", time], ["gap", 0], ["first", []], ["most", 0], ["flyMs", []]], true];
                    private _o = _e get "obj";
                    private _pts = (_e get "rope") get "pos";
                    if ((_rec get "first") isEqualTo []) then { _rec set ["first", [+(_pts select -1), _e get "origin", count _pts, (_e get "sp") * (count _pts - 1)]] };
                    if (!isNull _o && { (typeOf _o) isEqualTo "agh_ammo_hook" } && { time - (_rec get "t0") >= 0.1 }) then {
                        _rec set ["gap", (_rec get "gap") max ((_pts select 0) distance (getPosASLVisual _o))];
                    };
                    private _len = 0;
                    for "_i" from 1 to (count _pts - 1) do { _len = _len + ((_pts select _i) distance (_pts select (_i - 1))) };
                    _rec set ["most", (_rec get "most") max _len];
                    if ((_pts findIf { abs (_x select 0) < 1 && { abs (_x select 1) < 1 } }) >= 0) then { bk_rec set ["origin", true] };
                };
            } forEach _new;
            private _drawn = ((allMissionObjects "agh_anchor") - (bk_rec get "anchors0")) findIf { !isNil { _x getVariable "agh_ropeDrawn" } } >= 0;
            (bk_rec get "frames") pushBack [time, _loose, _drawn];
        }];
    }],

    // [unit, magazine, targetASL, gun, pickUp] call looseCase, scheduled on the unit's machine: throws or fires the
    // hook at the target (shoot) and follows its loose rope to the end (ROPE-11, SPK-10 step 2): through the
    // flight, the decision, and on a catch the rope that takes its place, on a miss the rope lying still and,
    // with pickUp, the hook picked up. Returns the pairs of a HashMap of readings.
    ["looseCase", {
        params ["_u", "_mag", "_target", ["_gun", false], ["_pickUp", false], ["_high", false]];
        private _lib = call skd_lib_backend_spk10;
        private _holders0 = allMissionObjects "agh_hook_holder";
        private _anchors0 = allMissionObjects "agh_anchor";
        call (_lib get "recStart");
        private _shot = [_u, _mag, _target, _gun, _high] call (_lib get "shoot");
        _shot params ["_p", "_origin", "_speed", "_vel"];
        private _out = createHashMapFromArray [["left", !isNull _p], ["speed", _speed]];
        if (isNull _p) exitWith { call (_lib get "recStop"); (_out apply { [_x, _y] }) };
        // The engine's own flight: the hook's level velocity against the one it was steered to, until it first
        // touches something: a rope that pulled it would change it (gravity changes only the vertical).
        private _tv = time;
        private _dev = 0;
        private _t = diag_tickTime;
        waitUntil {
            if (!isNull _p && { (bk_shot select 3) isNotEqualTo [] }) then {
                private _want = (bk_shot select 3) vectorAdd [0, 0, -9.81 * (time - _tv)];
                private _ran = (values (bk_rec get "entries")) findIf { (_x get "e") getOrDefault ["ranOut", false] } >= 0;
                if (time - _tv > 0.1 && { !_ran } && { (bk_shot select 5) < 0 }) then { _dev = _dev max (((velocity _p) vectorDiff _want) select [0, 2] call { vectorMagnitude (_this + [0]) }) };
            } else { _tv = time };
            isNull _p || { diag_tickTime - _t > 20 }
        };
        private _tTouch = time;
        private _key = ((keys (bk_rec get "entries")) select { true }) param [0, ""];
        private _e = if (_key isEqualTo "") then { createHashMap } else { ((bk_rec get "entries") get _key) get "e" };
        private _outcome = "";
        private _holder = objNull;
        _t = diag_tickTime;
        waitUntil {
            private _a = ((allMissionObjects "agh_anchor") - _anchors0) select { !isNil { _x getVariable "agh_ropeDrawn" } };
            if (_a isNotEqualTo []) then { _outcome = "catch" };
            private _h = (allMissionObjects "agh_hook_holder") - _holders0;
            if (_h isNotEqualTo [] && { _e getOrDefault ["held", false] }) then { _outcome = "miss"; _holder = _e get "obj" };
            _outcome isNotEqualTo "" || { diag_tickTime - _t > 10 }
        };
        _out set ["outcome", _outcome];
        _out set ["decideS", time - _tTouch];
        _out set ["ranOut", _e getOrDefault ["ranOut", false]];
        if (_outcome isEqualTo "catch") then {
            private _g = time;
            _t = diag_tickTime;
            waitUntil { time - _g > 1.5 || { diag_tickTime - _t > 10 } };
        };
        if (_outcome isEqualTo "miss") then {
            private _slow = -1;
            _t = diag_tickTime;
            waitUntil {
                if (isNull _holder || { vectorMagnitude velocity _holder < 0.05 }) then { if (_slow < 0) then { _slow = time } } else { _slow = -1 };
                (_slow >= 0 && { time - _slow > 0.5 }) || { diag_tickTime - _t > 20 }
            };
            private _rest = _slow;
            _t = diag_tickTime;
            waitUntil { !(_e get "awake") || { diag_tickTime - _t > 15 } };
            _out set ["stillS", time - _rest];
            _out set ["still", !(_e get "awake")];
            private _pts = +((_e get "rope") get "pos");
            _out set ["lying", [_pts, _u] call (_lib get "lying")];
            _out set ["throughAt", bk_through];
            _out set ["endToHook", (_pts select 0) distance (getPosASLVisual _holder)];
            _out set ["points", count _pts];
            if (_pickUp) then {
                _u setPosASL ((getPosASL _holder) vectorAdd [0.5, 0, 0]);
                _u action ["TakeMagazine", _holder, _mag];
                private _g = time;
                _t = diag_tickTime;
                waitUntil { isNull _holder || { time - _g > 5 } || { diag_tickTime - _t > 15 } };
                private _g2 = time;
                waitUntil { time - _g2 > 0.5 || { diag_tickTime - _t > 15 } };
                _out set ["pickedUp", isNull _holder];
                _out set ["looseAfterPickUp", (values agh_sim) findIf { _x isEqualTo _e } >= 0];
            };
        };
        private _rec = call (_lib get "recStop");
        // A catch: how long the loose rope and the new rope were both there, or neither, from the touch on.
        private _both = 0;
        private _neither = 0;
        private _drawnAt = -1;
        private _f = (_rec get "frames") select { (_x select 0) >= _tTouch };
        for "_i" from 1 to (count _f - 1) do {
            (_f select (_i - 1)) params ["_t0", "_n0", "_d0"];
            private _dt = ((_f select _i) select 0) - _t0;
            if (_n0 > 0 && { _d0 }) then { _both = _both + _dt };
            if (_n0 == 0 && { !_d0 }) then { _neither = _neither + _dt };
            if (_d0 && { _drawnAt < 0 }) then { _drawnAt = _t0 - _tTouch };
        };
        private _r = if (_key isEqualTo "") then { createHashMap } else { (_rec get "entries") get _key };
        (_r getOrDefault ["first", [[0, 0, 0], [0, 0, 0], 0, 0]]) params ["_end0", "_org", "_n", "_len"];
        _out set ["entry", _key isNotEqualTo ""];
        _out set ["endGap", _r getOrDefault ["gap", -1]];
        _out set ["looseEndStart", _end0 distance _org];
        _out set ["length", _len];
        _out set ["mostSpan", _r getOrDefault ["most", 0]];
        _out set ["origin", _rec get "origin"];
        _out set ["flight", _dev];
        _out set ["both", _both];
        _out set ["neither", _neither];
        _out set ["drawnS", _drawnAt];
        _out set ["looseLeft", (values agh_sim) findIf { _x isEqualTo _e } >= 0];
        _out set ["msMost", _e getOrDefault ["msMost", 0]];
        _out set ["msAvg", (_e getOrDefault ["ms", 0]) / ((_e getOrDefault ["frames", 1]) max 1)];
        _out set ["frames", _e getOrDefault ["frames", 0]];
        _out set ["rays", ((_e getOrDefault ["world", [0, 0, createHashMap]]) select 2) getOrDefault ["rays", 0]];
        _out set ["rayMs", ((_e getOrDefault ["world", [0, 0, createHashMap]]) select 2) getOrDefault ["rayMs", 0]];
        (_out apply { [_x, _y] })
    }],

    // [] call recStop: ends the recording. Returns its HashMap.
    ["recStop", {
        removeMissionEventHandler ["EachFrame", bk_recEh];
        bk_rec
    }],

    // [points, unit] call lying: how a rope lies: [the most a point lies under the surface just above it (m),
    // points hanging more than 0.25 m above what is under them that no higher point lying on something holds
    // over an edge, the lengths between two points that pass through a building, rock or wall, the points
    // under the ground].
    ["lying", {
        params ["_pts", "_u"];
        bk_through = [];
        private _skip = { private _o = _x select 2; isNull _o || { _o isKindOf "AllVehicles" } || { _o isKindOf "agh_hook_holder" } || { ((getModelInfo _o) select 0) isEqualTo "rope.p3d" } };
        private _under = 0;
        private _gaps = [];
        private _ground = 0;
        {
            private _p = _x;
            private _hits = (lineIntersectsSurfaces [_p vectorAdd [0, 0, 0.5], _p vectorAdd [0, 0, -50], _u, objNull, true, 16, "GEOM", "VIEW", false]) select {
                private _o = _x select 2; isNull _o || { !(_o isKindOf "AllVehicles") && { !(_o isKindOf "agh_hook_holder") } && { ((getModelInfo _o) select 0) isNotEqualTo "rope.p3d" } }
            };
            private _gap = 50;
            {
                private _z = (_x select 0) select 2;
                if (_z > (_p select 2) + 0.1) then {
                    // Under a top: inside the solid only when no underside lies between the point and the top
                    // (a point on the ground under an awning or a balcony is outside it).
                    private _up = lineIntersectsSurfaces [_p, [_p select 0, _p select 1, _z - 0.01], _u, objNull, true, 1, "GEOM", "VIEW"];
                    if (_up isEqualTo []) then { _under = _under max (_z - (_p select 2)) };
                } else { if (_gap == 50) then { _gap = (_p select 2) - _z } };
            } forEach _hits;
            _gaps pushBack _gap;
            if ((_p select 2) < (getTerrainHeightASL _p) - 0.1) then { _ground = _ground + 1 };
        } forEach _pts;
        // A hanging point is held over an edge when the rope reaches a higher point that lies on something.
        private _loose = 0;
        {
            if (_x > 0.25) then {
                private _z = (_pts select _forEachIndex) select 2;
                private _held = (_pts findIf { (_x select 2) > _z && { (_gaps select _forEachIndex) <= 0.25 } }) >= 0;
                if (!_held) then { _loose = _loose + 1; bk_through pushBack ["hanging", _forEachIndex, _x, _pts select _forEachIndex] };
            };
        } forEach _gaps;
        private _through = 0;
        for "_i" from 1 to (count _pts - 1) do {
            private _a = _pts select (_i - 1);
            private _b = _pts select _i;
            private _ab = _b vectorDiff _a;
            if (vectorMagnitude _ab > 0.1) then {
                // Lifted 10 cm, the depth the spike lets a point lie under a surface: a rope that lies on a surface
                // grazes it, and a sill or a step thinner than the columns the world is found in may cut it.
                private _hits = (lineIntersectsSurfaces [_a vectorAdd (_ab vectorMultiply 0.1) vectorAdd [0, 0, 0.1], (_b vectorDiff (_ab vectorMultiply 0.1)) vectorAdd [0, 0, 0.1], _u, objNull, true, 8, "GEOM", "VIEW", false]) select { !(call _skip) };
                // And on its own line: a length that passes under a door's or a gate's bottom edge clears it.
                if (_hits isNotEqualTo []) then {
                    _hits = (lineIntersectsSurfaces [_a vectorAdd (_ab vectorMultiply 0.1), _b vectorDiff (_ab vectorMultiply 0.1), _u, objNull, true, 8, "GEOM", "VIEW", false]) select { !(call _skip) };
                };
                if (_hits isNotEqualTo []) then { _through = _through + 1; bk_through pushBack [_i, typeOf ((_hits select 0) select 2), (_hits select 0) select 0, _a, _b] };
            };
        };
        [_under, _loose, _through, _ground]
    }]
];
bk_spk10
