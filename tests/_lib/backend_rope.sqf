// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
//
// The backend's helpers for the placed rope (docs/testing.md, "The backend's checks"). Compiled on every
// machine as skd_lib_backend_rope; `call skd_lib_backend_rope` defines bk_rope on the machine that calls it
// and returns it, a HashMap of code. The helpers marked "body" call skd_fnc_* functions and run only in a
// check's body; every other helper runs on any machine, inside code sent there.

bk_rope = createHashMapFromArray [
    // --- on any machine -----------------------------------------------------------------------------

    // number call r: rounded to the centimetre.
    ["r", { round (_this * 100) / 100 }],

    // [anchor] call snap: the rope's state as this machine reads it (spec/07-tech-stack.md, section 6.4).
    ["snap", {
        params ["_a"];
        if (isNull _a) exitWith { ["gone"] };
        private _r = bk_rope get "r";
        private _h = _a getVariable ["agh_holder", objNull];
        [
            _a getVariable ["agh_length", -1],
            (_a getVariable ["agh_bottomASL", [0, 0, 0]]) apply { _x call _r },
            _a getVariable ["agh_item", ""],
            _a getVariable ["agh_source", ""],
            (_a getVariable ["agh_facing", -1]) call _r,
            _h,
            [_h getVariable ["agh_onRope", objNull], objNull] select (isNull _h),
            missionNamespace getVariable ["agh_ropeCount", -1]
        ]
    }],

    // [lipASL, facing, length, item, source] call put, on the server: a rope from that lip, up in this frame, by the mod's
    // own way for a placed hook (agh_fnc_layFromLip) with nobody who placed it. Returns its anchor.
    ["put", {
        params ["_lip", "_facing", ["_length", 30], ["_item", "agh_hook_long"], ["_source", "placed"]];
        private _a = objNull;
        isNil {
            private _l = [objNull, _item, _lip, _facing, _length, _source] call agh_fnc_layFromLip;
            for "_i" from 1 to 2000 do {
                if (!isNil { _l get "anchor" }) exitWith { _a = _l get "anchor" };
                call agh_fnc_layTick;
            };
        };
        _a
    }],

    // [point, polyline] call distLine: the distance from the point to the nearest point of the line.
    ["distLine", {
        params ["_p", "_line"];
        if (count _line < 2) exitWith { if (_line isEqualTo []) then { 1e9 } else { _p distance (_line select 0) } };
        private _best = 1e9;
        for "_i" from 0 to (count _line - 2) do {
            private _s = _line select _i;
            private _ab = (_line select (_i + 1)) vectorDiff _s;
            private _l2 = _ab vectorDotProduct _ab;
            private _f = if (_l2 < 1e-6) then { 0 } else { (((_p vectorDiff _s) vectorDotProduct _ab) / _l2) max 0 min 1 };
            _best = _best min (_p distance (_s vectorAdd (_ab vectorMultiply _f)));
        };
        _best
    }],

    // [lineA, lineB] call apart: the furthest any point of either line lies from the other. Two lines whose points pair
    // up within 0.05 m are as far apart as their furthest pair: each point against the whole other line takes 2 s in one
    // frame for the 335 points of a rope of 100 m, which Shakedown reads as a machine that stopped.
    ["apart", {
        params ["_a", "_b"];
        if (_a isEqualTo [] || { _b isEqualTo [] }) exitWith { 1e9 };
        private _pairs = 1e9;
        if (count _a == count _b) then {
            _pairs = 0;
            { _pairs = _pairs max (_x distance (_b select _forEachIndex)) } forEach _a;
        };
        if (_pairs < 0.05) exitWith { _pairs };
        private _dl = bk_rope get "distLine";
        private _m = 0;
        { _m = _m max ([_x, _b] call _dl) } forEach _a;
        { _m = _m max ([_x, _a] call _dl) } forEach _b;
        _m
    }],

    // [points, bottomZ] call coil: how many points lie within 0.1 m of the bottom's height, and their centre.
    ["coil", {
        params ["_pts", "_z"];
        private _on = _pts select { abs ((_x select 2) - _z) < 0.1 };
        if (_on isEqualTo []) exitWith { [0, []] };
        private _sum = [0, 0, 0];
        { _sum = _sum vectorAdd _x } forEach _on;
        [count _on, _sum vectorMultiply (1 / count _on)]
    }],

    // [anchor, reference, held] call drawnProblems, on a machine with a player: "" when this machine draws
    // the rope as MP-01 and C4 ask against the reference points (the server's rope, agh_fnc_ropePose), else
    // what is wrong: within 1 m of the reference, hanging the same way (a coil at the bottom or none, its
    // centre within 1 m), no point within 100 m of the map origin, every point under a piece of the rope,
    // each straight piece on the line from its start to its end and each piece of the coil at the rope's end, and, when held, running within 0.35 m of the hip this machine sees.
    ["drawnProblems", {
        params ["_a", "_ref", "_held"];
        if (isNull _a) exitWith { "the anchor is not on this machine" };
        private _pts = _a getVariable ["agh_ropeDrawn", []];
        if (_pts isEqualTo []) exitWith { "the rope is not drawn" };
        private _r = bk_rope get "r";
        private _problems = [];
        private _apart = [_pts, _ref] call (bk_rope get "apart");
        if (_apart > 1) then { _problems pushBack format ["%1 m off the server's rope", _apart call _r] };
        private _bz = (_a getVariable ["agh_bottomASL", [0, 0, 0]]) select 2;
        ([_pts, _bz] call (bk_rope get "coil")) params ["_n", "_c"];
        ([_ref, _bz] call (bk_rope get "coil")) params ["_rn", "_rc"];
        if !(((_n == 0) isEqualTo (_rn == 0)) && { _n == 0 || { (_c distance _rc) <= 1 } }) then {
            _problems pushBack format ["coil of %1 points, the server's of %2", _n, _rn];
        };
        private _origin = { (_x select 0) ^ 2 + (_x select 1) ^ 2 < 10000 } count _pts;
        if (_origin > 0) then { _problems pushBack format ["%1 points at the map origin", _origin] };
        private _entry = agh_rope_drawn getOrDefault [netId _a, createHashMap];
        private _objs = ((_entry getOrDefault ["laid", []]) select { !isObjectHidden _x }) + (_entry getOrDefault ["moving", []]);
        private _off = 0;
        private _coils = 0;
        private _straights = [];
        {
            private _name = (getModelInfo _x) select 0;
            private _from = getPosWorld _x;
            _off = _off max ([_from, _pts] call (bk_rope get "distLine"));
            if (_name select [0, 9] isEqualTo "rope_coil") then { _coils = _coils + 1; continue };
            private _long = (parseNumber (_name select [5, 3])) / 100;
            private _to = _from vectorAdd ((vectorUp _x) vectorMultiply _long);
            // A straight shorter than the shortest piece is drawn with that one, which reaches past its end.
            if (_long > 0.5) then { _off = _off max ([_to, _pts] call (bk_rope get "distLine")) };
            _straights pushBack [_from, _to];
        } forEach _objs;
        if (_off >= 0.05) then { _problems pushBack format ["a piece %1 m off the rope", _off call _r] };
        private _coil = count (([_a] call agh_fnc_layPose) select 1);
        private _bare = { private _p = _x; (_straights findIf { ([_p, _x] call (bk_rope get "distLine")) < 0.05 }) < 0 } count (_pts select [0, count _pts - _coil]);
        private _loose = { private _p = _x; (_straights findIf { ([_p, _x] call (bk_rope get "distLine")) < 0.05 }) < 0 } count (_pts select [count _pts - _coil + 30 * _coils]);
        if (_bare + _loose > 0 || { _coils != floor (_coil / 30) }) then { _problems pushBack format ["%1 points under no piece, %2 pieces of a coil of %3 points", _bare + _loose, _coils, _coil] };
        if (_held) then {
            private _hands = [_a] call agh_fnc_ropeHands;
            private _hd = if (_hands isEqualTo []) then { 1e9 } else { [_hands, _pts] call (bk_rope get "distLine") };
            if (_hd >= 0.35) then { _problems pushBack format ["%1 m from the hip this machine sees", _hd call _r] };
        };
        _problems joinString "; "
    }],

    // [unit, items] call give, where the unit is local: a backpack, no hook to throw or place but the items given.
    ["give", {
        params ["_u", "_items"];
        if (backpack _u isEqualTo "") then { _u addBackpack "B_AssaultPack_rgr" };
        { _u removeMagazines _x } forEach ["agh_hook_short", "agh_hook_long"];
        { _u removeItems _x } forEach ["agh_placed_short", "agh_placed_long"];
        { if (isClass (configFile >> "CfgMagazines" >> _x)) then { _u addMagazine _x } else { _u addItem _x } } forEach _items;
        itemsWithMagazines _u
    }],

    // [unit, input, metres, ceiling, then] call climb, where the unit is local: climbs until the height has
    // changed by the metres, or for the ceiling's seconds of game time (default 20), then holds still. The
    // stop is made each frame, unscheduled, so a scheduled script's late turn does not carry the unit past
    // it, and the ceiling counts game time, so a frozen game does not end the climb early. The code then,
    // if given, runs with the unit in the frame of the stop. Returns [the state seen while moving, seconds,
    // metres moved].
    ["climb", {
        params ["_u", "_input", "_metres", ["_ceiling", 20], ["_then", {}]];
        private _z0 = (getPosASL _u) select 2;
        private _t = diag_tickTime;
        private _g = time;
        bk_climbDone = false;
        if (_metres <= 0) exitWith {
            _u call _then;
            ["", 0, 0]
        };
        bk_climbStop = [_u, _z0, _metres, _then];
        [_u, _input] call agh_fnc_setClimbInput;
        bk_climbEh = addMissionEventHandler ["EachFrame", {
            bk_climbStop params ["_u", "_z0", "_metres", "_then"];
            if (abs (((getPosASL _u) select 2) - _z0) >= _metres) then {
                [_u, "none"] call agh_fnc_setClimbInput;
                removeMissionEventHandler ["EachFrame", _thisEventHandler];
                bk_climbDone = true;
                _u call _then;
            };
        }];
        private _seen = "";
        waitUntil {
            if (_seen isEqualTo "") then {
                private _s = _u getVariable ["agh_climbState", "OFF"];
                if (_s in ["CLIMBING_UP", "CLIMBING_DOWN"]) then { _seen = _s };
            };
            bk_climbDone || { time - _g > _ceiling } || { diag_tickTime - _t > 3 * _ceiling }
        };
        if (!bk_climbDone) then {
            removeMissionEventHandler ["EachFrame", bk_climbEh];
            [_u, "none"] call agh_fnc_setClimbInput;
        };
        private _secs = diag_tickTime - _t;
        [_seen, _secs call (bk_rope get "r"), (abs (((getPosASL _u) select 2) - _z0)) call (bk_rope get "r")]
    }],

    // [unit] call landed, where the unit is local: whether it is on the ground and still, or dead.
    ["landed", {
        params ["_u"];
        (isTouchingGround _u && { vectorMagnitude velocity _u < 0.2 }) || { !alive _u }
    }],

    // [unit] call heal, where the unit is local: heals it and wakes it, ACE's medical included.
    ["heal", {
        params ["_u"];
        if (!isNil "ace_medical_treatment_fnc_fullHealLocal") then { [_u] call ace_medical_treatment_fnc_fullHealLocal };
        _u setDamage 0;
        _u setUnconscious false;
        true
    }],

    // [unit] call keepAlive, where the unit is local: the unit takes no damage, and the most damage the
    // engine would have dealt is kept in its variable bk_dmg. [unit] call stopKeepAlive ends it and returns
    // that damage. With ACE the unit's ace_medical_allowDamage is false meanwhile: ACE's own HandleDamage
    // handler wounds the unit whatever a later handler returns, and a 15 m fall then and again gives a
    // fatal injury that kills it (ace_medical_causeOfDeath "FatalInjury:Death"), which no heal undoes.
    ["keepAlive", {
        params ["_u"];
        _u setVariable ["ace_medical_allowDamage", false];
        _u setVariable ["bk_dmg", 0];
        _u setVariable ["bk_dmgEh", _u addEventHandler ["HandleDamage", {
            params ["_u", "", "_d"];
            _u setVariable ["bk_dmg", (_u getVariable ["bk_dmg", 0]) max _d];
            0
        }]];
        true
    }],
    ["stopKeepAlive", {
        params ["_u"];
        private _eh = _u getVariable ["bk_dmgEh", -1];
        if (_eh >= 0) then { _u removeEventHandler ["HandleDamage", _eh] };
        _u setVariable ["bk_dmgEh", nil];
        _u setVariable ["ace_medical_allowDamage", nil];
        _u getVariable ["bk_dmg", 0]
    }],

    // [unit, title] call offered, where the unit is local: whether the unit's scroll-menu action of that
    // title is offered to its player now, by the action's own condition (spec/07-tech-stack.md, 6.3).
    ["offered", {
        params ["_u", "_title"];
        private _ids = actionIDs _u;
        private _i = _ids findIf { ((_u actionParams _x) select 0) isEqualTo _title };
        if (_i < 0) exitWith { false };
        private _target = _u;
        (_u call compile ((_u actionParams (_ids select _i)) select 7)) isEqualTo true
    }],

    // [unit] call watchStart, on a machine that watches a climber: records each frame where this machine
    // draws the unit (getPosASLVisual), with the time, until [] call watchStop, which returns the record.
    ["watchStart", {
        params ["_u"];
        bk_watchLog = [];
        bk_watchU = _u;
        bk_watchEh = addMissionEventHandler ["EachFrame", { bk_watchLog pushBack [diag_tickTime, getPosASLVisual bk_watchU] }];
        true
    }],
    ["watchStop", {
        if (!isNil "bk_watchEh") then { removeMissionEventHandler ["EachFrame", bk_watchEh]; bk_watchEh = nil };
        +(missionNamespace getVariable ["bk_watchLog", []])
    }],

    // [record, upward] call watchJumps: how a watched climb looks (MP-06, US-057): [the longest move from one
    // frame to the next, the furthest the unit went back against the climb's way (down for an upward climb,
    // up for a downward one) from the furthest it had reached, frames].
    ["watchJumps", {
        params ["_log", "_up"];
        private _step = 0;
        private _back = 0;
        private _best = [1e9, -1e9] select _up;
        {
            private _p = _x select 1;
            if (_forEachIndex > 0) then { _step = _step max (_p distance ((_log select (_forEachIndex - 1)) select 1)) };
            private _z = _p select 2;
            if (_up) then { _best = _best max _z; _back = _back max (_best - _z) } else { _best = _best min _z; _back = _back max (_z - _best) };
        } forEach _log;
        [_step call (bk_rope get "r"), _back call (bk_rope get "r"), count _log]
    }],

    // [] call g7RopesDown, on the server, for a G7 hand over that puts ropes up in a loop: for 15 minutes, takes each
    // rope down 8 s after the server first lists it, as a retrieve does (agh_fnc_ropeRemove), so the loop's catches never
    // pile up at one lip. Returns its script handle.
    ["g7RopesDown", {
        if (!isNil "bk_g7Down") then { terminate bk_g7Down };
        bk_g7Down = [] spawn {
            private _seen = createHashMap;
            private _t0 = diag_tickTime;
            while { diag_tickTime - _t0 < 900 } do {
                {
                    private _k = netId _x;
                    if !(_k in _seen) then { _seen set [_k, diag_tickTime] };
                    if (diag_tickTime - (_seen get _k) > 8) then { [_x, "retrieved"] call agh_fnc_ropeRemove };
                } forEach (allMissionObjects "agh_anchor");
                sleep 1;
            };
        };
        bk_g7Down
    }],

    // [unit] call g7Kit, where the unit is local, for a G7 hand over that throws or fires in a loop: takes every
    // throwable the unit carries, grenades, smoke and chemlights among them, so the loop's throws can only be the hooks
    // it gives, and gives a carryall, so the hooks it gives fit. Returns the throwables left, [].
    ["g7Kit", {
        params ["_u"];
        { _u removeMagazines (_x select 0) } forEach (throwables _u);
        removeBackpackGlobal _u;
        _u addBackpackGlobal "B_Carryall_mcamo";
        throwables _u
    }],

    // [unit, posASL, radius] call g7Holds, where the unit is local: whether a G7 hand over's loop may go on with the
    // unit: it is the player still, alive, and within radius m of where the scene put it, so a loop never goes on
    // from a respawn or from wherever the unit has gone.
    ["g7Holds", {
        params ["_u", "_at", ["_r", 30]];
        alive _u && { _u isEqualTo player } && { ((getPosASL _u) distance2D _at) < _r }
    }],

    // --- in the body ---------------------------------------------------------------------------------

    // [] call g7NoThrowables (body), at the start of a G7 hand over: every player that runs now carries nothing to throw,
    // grenades, smoke and chemlights among them. A machine of this project's has seen a device's input reach every game
    // client at once with nobody at it, the game's Throw among it, and a soldier with grenades killed himself so
    // (docs/testing.md, "Input with nobody at the machine"). Returns the throwables left on each, all [].
    ["g7NoThrowables", {
        (call (bk_rope get "players")) apply {
            [_x, {
                { player removeMagazines (_x select 0) } forEach (throwables player);
                throwables player
            }] call skd_fnc_on
        }
    }],

    // [] call players (body): the machines with a player that run now.
    ["players", { (call skd_fnc_machines) select { (_x select [0, 1]) isEqualTo "p" } }],

    // [] call scene (body): seven containers stacked with simulation off, a top 18.5 m up whose south lip a
    // placer stands 0.6 m in from, facing out. Waits until every machine with a player has them. Returns a
    // HashMap: ground, topZ, onTopA and onTopB (two places on the top at the south lip), belowA (the foot
    // of the face below A), open (open ground).
    ["scene", {
        private _x0 = 1000;
        private _y0 = 1040;
        private _ground = getTerrainHeightASL [_x0, _y0 - 5];
        private _first = ["Land_Cargo20_military_green_F", [_x0, _y0, getTerrainHeightASL [_x0, _y0]], 0] call skd_fnc_create;
        _first enableSimulationGlobal false;
        private _base = getPosASL _first;
        private _bb = boundingBoxReal _first;
        private _h = ((_bb select 1) select 2) - ((_bb select 0) select 2);
        for "_i" from 1 to 6 do {
            private _c = ["Land_Cargo20_military_green_F", _base vectorAdd [0, 0, _i * _h], 0] call skd_fnc_create;
            _c enableSimulationGlobal false;
            _c setPosASL (_base vectorAdd [0, 0, _i * _h]);
        };
        private _hit = lineIntersectsSurfaces [[_x0, _y0, _ground + 40], [_x0, _y0, _ground], objNull, objNull, true, 1, "GEOM", "VIEW"];
        private _topZ = if (_hit isEqualTo []) then { -1 } else { ((_hit select 0) select 0) select 2 };
        [_topZ - _ground, ">", 17, "the stack's top stands more than 17 m above the ground"] call skd_fnc_expect;
        {
            [_x, {
                params ["_x0", "_y0", "_ground", "_topZ"];
                private _hit = lineIntersectsSurfaces [[_x0, _y0, _ground + 40], [_x0, _y0, _ground], objNull, objNull, true, 1, "GEOM", "VIEW"];
                _hit isNotEqualTo [] && { abs ((((_hit select 0) select 0) select 2) - _topZ) < 0.05 }
            }, format ["%1 has the stack", _x], 20, [_x0, _y0, _ground, _topZ]] call skd_fnc_waitUntil;
        } forEach (call (bk_rope get "players"));
        private _edgeY = _y0 - 1.24 + 0.6;
        createHashMapFromArray [
            ["ground", _ground], ["topZ", _topZ],
            ["onTopA", [_x0 - 2, _edgeY, _topZ]], ["onTopB", [_x0 + 2.5, _edgeY, _topZ]],
            ["belowA", [_x0 - 2, _y0 - 2.7, _ground]], ["open", [_x0 + 10, _y0 - 30, getTerrainHeightASL [_x0 + 10, _y0 - 30]]]
        ]
    }],

    // [machines] call cleanup (body): registers what puts the mod back as the session started, in case the
    // check ends before it took its ropes down: on the server every rope comes down and the count is 0; on
    // each machine with a player, or those given, the hold ends, the climb speeds are the settings' again
    // and the damage handler of keepAlive goes.
    ["cleanup", {
        params [["_machines", call (bk_rope get "players")]];
        { [_x, { if (!isNull player) then { player setStamina 60 }; true }] call skd_fnc_on } forEach _machines;
        [{
            { [_x, "retrieved"] call agh_fnc_ropeRemove } forEach (allMissionObjects "agh_anchor");
            agh_ropeCount = 0;
            publicVariable "agh_ropeCount";
        }, [], "server"] call skd_fnc_cleanup;
        {
            [{
                params ["_up", "_down"];
                if (!isNil "agh_climb_hold") then { [agh_climb_hold get "unit", "removed"] call agh_fnc_holdEnd };
                agh_speedUp = _up;
                agh_speedDown = _down;
                // Climbing drains stamina (CLB-04); the next check starts rested.
                if (!isNull player) then { player setStamina 60 };
                {
                    private _eh = _x getVariable ["bk_dmgEh", -1];
                    if (_eh >= 0) then { _x removeEventHandler ["HandleDamage", _eh]; _x setVariable ["bk_dmgEh", nil]; _x setVariable ["ace_medical_allowDamage", nil] };
                } forEach allUnits;
            }, [agh_speedUp, agh_speedDown], _x] call skd_fnc_cleanup;
        } forEach _machines;
    }],

    // [machine, item, posASL, dir] call place (body): the machine's player, given only that hook,
    // stands there and places it. Returns the anchor, once the server has it.
    ["place", {
        params ["_m", "_item", "_pos", "_dir"];
        private _u = [_m] call skd_fnc_player;
        [_m, { _this call (call skd_lib_backend_rope get "give") }, [_u, [_item]]] call skd_fnc_on;
        [_m, { (_this select 0) in itemsWithMagazines (_this select 1) }, format ["%1 carries %2", _m, _item], 10, [_item, _u]] call skd_fnc_waitUntil;
        // The server places only for a placer it sees carry the item (agh_fnc_srvPlace), and a change of the inventory
        // just before, as g7NoThrowables makes, can bring it the item a moment after the placer's machine has it.
        ["server", { (_this select 0) in itemsWithMagazines (_this select 1) }, format ["the server sees %1 carry %2", _m, _item], 10, [_item, _u]] call skd_fnc_waitUntil;
        [_m, _pos, _dir] call skd_fnc_place;
        private _before = allMissionObjects "agh_anchor";
        [_m, { _this call agh_fnc_placeHook; true }, [_u, _item]] call skd_fnc_on;
        ["server", { count ((allMissionObjects "agh_anchor") - (_this select 0)) == 1 }, format ["%1's rope is up on the server", _m], 10, [_before]] call skd_fnc_waitUntil;
        private _a = ((allMissionObjects "agh_anchor") - _before) select 0;
        {
            [_x, { !isNil { (_this select 0) getVariable "agh_ropeDrawn" } }, format ["%1 draws the rope", _x], 20, [_a]] call skd_fnc_waitUntil;
        } forEach (call (bk_rope get "players"));
        _a
    }],

    // [anchor, machines, held] call expectDrawn (body): each machine draws the rope as the server's rope
    // (drawnProblems), within the ceiling. Returns the server's points.
    ["expectDrawn", {
        params ["_a", "_machines", ["_held", false], ["_ceiling", 10]];
        private _ref = [_a, [_a] call agh_fnc_ropeHands] call agh_fnc_ropePose;
        [_machines, {
            params ["_a", "_ref", "_held"];
            // Read in one frame, unscheduled, so a held rope drawn again meanwhile does not split the reading.
            private _problems = "";
            private _fn = call skd_lib_backend_rope get "drawnProblems";
            isNil { _problems = [_a, _ref, _held] call _fn };
            _problems
        }, "==", "", "every machine draws the rope as the server's rope (MP-01)", _ceiling, [_a, _ref, _held]] call skd_fnc_expectEach;
        _ref
    }],

    // [anchor, machines] call expectAgree (body): each machine reads the rope's state as the server does.
    ["expectAgree", {
        params ["_a", "_machines", ["_ceiling", 10]];
        private _want = [_a] call (bk_rope get "snap");
        [_machines, { [_this select 0] call (call skd_lib_backend_rope get "snap") }, "==", _want,
            "every machine reads the rope's anchor, length, bottom, item, source, facing, holder and count as the server",
            _ceiling, [_a]] call skd_fnc_expectEach;
    }],

    // [machine, anchor] call retrieve (body): once the server has the machine's player where the player
    // stands, as the server judges the reach (AUTH-02), the player retrieves the rope, which comes down on
    // every machine and gives the item back.
    ["retrieve", {
        params ["_m", "_a"];
        private _u = [_m] call skd_fnc_player;
        private _item = _a getVariable ["agh_item", ""];
        private _pos = [_m, { getPosASL (_this select 0) }, [_u]] call skd_fnc_on;
        ["server", { ((getPosASL (_this select 0)) distance (_this select 1)) < 1 }, format ["the server has %1 where %1 stands", _m], 10, [_u, _pos]] call skd_fnc_waitUntil;
        [_m, { _this call agh_fnc_retrieve; true }, [_u, _a]] call skd_fnc_on;
        [_m, { (_this select 0) in magazines (_this select 1) }, format ["%1 has %2 back", _m, _item], 10, [_item, _u]] call skd_fnc_waitUntil;
        ["server", { isNull (_this select 0) && { agh_ropeCount == 0 } }, "the rope is gone on the server and the count is 0", 10, [_a]] call skd_fnc_waitUntil;
    }]
];
bk_rope
