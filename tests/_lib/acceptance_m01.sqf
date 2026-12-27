// SPDX-License-Identifier: GPL-2.0-or-later
// The test developer's helpers of M01, compiled on every machine as skd_lib_acceptance_m01.
// `call skd_lib_acceptance_m01` returns a HashMap of code. Written from the contract alone:
// spec/07-tech-stack.md, section 6, docs/thrown-hook.md, docs/placed-rope.md and the stories
// (tests/acceptance/docs/m01-suite.md says how the suite throws, aims and finds a lip).
//
// Keys marked (body) run in a check's body; (client) on the thrower's own machine, where the
// unit is local; (any) on any machine.

private _m = createHashMap;

// The open ground the scenes are built on, away from where Shakedown puts p1.
_m set ["X", 130];
_m set ["Y", 130];

// (client) Empties the unit's magazines, so a hook is its only throwable and the one the game's
// throwable selection holds, and gives it the hooks named. Returns its magazines.
_m set ["kit", {
    params [["_hooks", []]];
    { player removeMagazine _x } forEach (magazines player);
    { player addMagazine _x } forEach _hooks;
    magazines player
}];

// (body) The game clients in the session: ["p1"] in singleplayer and with one client, ["p1",
// "p2"] with two players in the game.
_m set ["players", {
    private _n = ["server", { count (allPlayers - (entities "HeadlessClient_F")) }] call skd_fnc_on;
    ["p1", "p2"] select [0, (_n max 1) min 2]
}];

// (any) The muzzle of the game's Throw that throws a hook (spec/07-tech-stack.md, section 6.1).
_m set ["muzzle", {
    params ["_item"];
    ["agh_muzzle_hook_short", "agh_muzzle_hook_long"] select (_item isEqualTo "agh_hook_long")
}];

// (client) Arms the next throw of a hook by the unit. The throw logs, in acc_m01_shot:
// "fire" [tick, origin ASL, velocity as it left the hand, magazine], "track" the hook's
// [tick, position ASL, velocity] each frame while it flies, and "contact" its first touch,
// [tick, kind, position ASL, normal, object, velocity] by the hook's own HitPart, Deflected or
// Deleted event, whichever comes first.
// With a target, the throw is aimed at it: the check stands in for the player's mouse and gives
// the hook, in the first frame after it leaves the hand, the direction of the low arc through
// the target at the speed THR-01 gives a throw at every elevation, the launch speed setting
// agh_throwSpeed (M17-019); in that frame and not in the fired event, as the mod sets the hook's
// speed in its own fired event, which may run after this one. A check cannot move the player's
// aim (tests/acceptance/docs/m01-suite.md, "Aiming"). With a number for _target the throw goes at
// that elevation in degrees, the way the player faces, at the speed the hook has in that frame.
// With _forge, SQF as a String (code does not travel between machines), compiled and run on
// this machine with [projectile, origin] at the frame the hook passes the top of its flight,
// which a malicious-intent check uses to send a forged report.
_m set ["arm", {
    params [["_target", []], ["_forge", ""]];
    acc_m01_target = _target;
    acc_m01_forge = compile _forge;
    acc_m01_shot = createHashMap;
    if (!isNil "acc_m01_firedEh") then { player removeEventHandler ["Fired", acc_m01_firedEh] };
    acc_m01_firedEh = player addEventHandler ["Fired", {
        params ["", "", "", "", "_ammo", "_mag", "_proj"];
        if !(_ammo isEqualTo "agh_ammo_hook") exitWith {};
        player removeEventHandler ["Fired", _thisEventHandler];
        acc_m01_firedEh = nil;
        private _p0 = getPosASL _proj;
        acc_m01_shot set ["fire", [diag_tickTime, _p0, velocity _proj, _mag]];
        acc_m01_shot set ["aimed", acc_m01_target isEqualTo []];
        acc_m01_shot set ["track", []];
        acc_m01_shot set ["proj", _proj];
        _proj addEventHandler ["HitPart", {
            params ["", "_hit", "", "_pos", "_vel", "_normal"];
            if (isNil { acc_m01_shot get "contact" }) then { acc_m01_shot set ["contact", [diag_tickTime, "hit", _pos, _normal, _hit, _vel]] };
        }];
        _proj addEventHandler ["Deflected", {
            params ["_p", "_pos", "_vel", "_hit"];
            if (isNil { acc_m01_shot get "contact" }) then { acc_m01_shot set ["contact", [diag_tickTime, "deflected", _pos, surfaceNormal _pos, _hit, _vel]] };
        }];
        _proj addEventHandler ["Deleted", {
            params ["_p"];
            if (isNil { acc_m01_shot get "contact" }) then { acc_m01_shot set ["contact", [diag_tickTime, "deleted", getPosASL _p, [0, 0, 1], objNull, velocity _p]] };
        }];
        acc_m01_trackEh = addMissionEventHandler ["EachFrame", {
            private _p = acc_m01_shot getOrDefault ["proj", objNull];
            private _track = acc_m01_shot get "track";
            if (isNull _p || { count _track > 600 }) exitWith { removeMissionEventHandler ["EachFrame", _thisEventHandler] };
            if !(acc_m01_shot get "aimed") then {
                acc_m01_shot set ["aimed", true];
                private _proj = _p;
                private _p0 = getPosASL _p;
                private _g = 9.81;
                if (acc_m01_target isEqualType 0) exitWith {
                    private _v = vectorMagnitude velocity _proj;
                    private _el = acc_m01_target;
                    private _az = getDir player;
                    _proj setVelocity [_v * (cos _el) * (sin _az), _v * (cos _el) * (cos _az), _v * (sin _el)];
                    // [elevation, true, velocity set, where it was, the speed it had].
                    acc_m01_shot set ["aim", [_el, true, velocity _proj, _p0, _v]];
                };
                private _v = agh_throwSpeed;
                private _d = acc_m01_target vectorDiff _p0;
                private _dx = sqrt (((_d select 0) ^ 2) + ((_d select 1) ^ 2));
                private _dz = _d select 2;
                private _disc = (_v ^ 4) - _g * (_g * (_dx ^ 2) + 2 * _dz * (_v ^ 2));
                private _th = atan (((_v ^ 2) - sqrt (_disc max 0)) / (_g * (_dx max 0.01)));
                private _az = (_d select 0) atan2 (_d select 1);
                _proj setVelocity [_v * (cos _th) * (sin _az), _v * (cos _th) * (cos _az), _v * (sin _th)];
                acc_m01_shot set ["aim", [_th, _disc >= 0, velocity _proj]];
            };
            private _v = velocity _p;
            if ((_v select 2) < 0 && { isNil { acc_m01_shot get "apex" } }) then {
                acc_m01_shot set ["apex", diag_tickTime];
                [_p, (acc_m01_shot get "fire") select 1] call acc_m01_forge;
            };
            _track pushBack [diag_tickTime, getPosASL _p, _v, time, diag_frameNo];
        }];
    }];
    true
}];

// (body) The unit of player _who throws _item, aimed at _target ([] for the throw as the game
// aims it), and the hook flies to its first touch. Returns the shot: [fire, contact, aim],
// as "arm" logs them. The hook is added first, a round trip before the throw, as the game's
// throwable selection takes a magazine added in the frame of the throw only a frame later.
_m set ["throw", {
    params ["_who", "_item", ["_target", []], ["_forge", ""]];
    [_who, {
        params ["_item"];
        // The hook is the only throwable the unit carries, so the game's throwable selection
        // holds it; every other magazine goes.
        { if !(_x in ["agh_hook_short", "agh_hook_long"]) then { player removeMagazine _x } } forEach (magazines player);
        if !(_item in magazines player) then { player addMagazine _item };
        _item in magazines player
    }, "==", true, format ["%1 carries %2", _who, _item], 5, [_item]] call skd_fnc_expectOn;
    [_who, {
        params ["_target", "_forge"];
        [_target, _forge] call ((call skd_lib_acceptance_m01) get "arm")
    }, [_target, _forge]] call skd_fnc_on;
    // The game throws only once the hook is the throwable it holds and the unit is ready to
    // throw, a few frames after the hook was added or the unit was put in place: the throw is
    // pressed again, as a player would, until the hook leaves the hand, at most ten times.
    private _f = [_who, { diag_frameNo }] call skd_fnc_on;
    [_who, { diag_frameNo > (_this select 0) + 2 }, "two frames pass", 5, [_f]] call skd_fnc_waitUntil;
    private _thrown = false;
    for "_n" from 1 to 10 do {
        if (!_thrown) then {
            [_who, {
                params ["_item"];
                private _mz = [_item] call ((call skd_lib_acceptance_m01) get "muzzle");
                if (isNil { acc_m01_shot get "fire" }) then { player forceWeaponFire [_mz, _mz] };
                true
            }, [_item]] call skd_fnc_on;
            _thrown = [_who, { !isNil { acc_m01_shot get "fire" } }, format ["%1 throws %2", _who, _item], 1] call skd_fnc_tryWaitUntil;
        };
    };
    if (!_thrown) then {
        [format ["%1, which did not throw: position ASL, life state, damage, animation, throwable held, magazines, ACE unconscious, in a vehicle", _who], [_who, {
            [getPosASL player, lifeState player, damage player, animationState player, currentThrowable player, magazines player, player getVariable ["ACE_isUnconscious", false], vehicle player isNotEqualTo player]
        }] call skd_fnc_on] call skd_fnc_evidence;
    };
    [_thrown, "==", true, format ["%1 throws %2 with the game's throw", _who, _item]] call skd_fnc_expect;
    [_who, { !isNil { acc_m01_shot get "contact" } }, format ["the hook %1 threw touches something", _who], 10] call skd_fnc_waitUntil;
    [_who, { [acc_m01_shot get "fire", acc_m01_shot get "contact", acc_m01_shot getOrDefault ["aim", []]] }] call skd_fnc_on
}];

// (client) Starts noting, each frame, when this machine first has each rope drawn: in
// acc_m01_drawn, [anchor, tick] once its agh_ropeDrawn holds points.
_m set ["watchDrawn", {
    acc_m01_drawn = [];
    if (!isNil "acc_m01_drawnEh") then { removeMissionEventHandler ["EachFrame", acc_m01_drawnEh] };
    acc_m01_drawnEh = addMissionEventHandler ["EachFrame", {
        {
            private _a = _x;
            if ((acc_m01_drawn findIf { (_x select 0) isEqualTo _a }) < 0 && { count (_a getVariable ["agh_ropeDrawn", []]) > 0 }) then {
                acc_m01_drawn pushBack [_a, diag_tickTime];
            };
        } forEach (allMissionObjects "agh_anchor");
    }];
    true
}];

// (client) What is wrong with the rope this machine draws for _anchor against ROPE-01 and
// US-001 criteria 1 and 2, the rope hung from the lip _lip ASL. Its first point is the bare
// hook's eye at the end of its shank, which sits on the lip with the shank down the face
// (ROPE-05; docs/placed-rope.md, "The objects": the eye 0.38 m down a shank tipped 11 degrees
// out): within 0.6 m of the lip across the ground and from 0.05 m above it to 0.6 m below it.
// From there the rope runs straight down the face, every point lower than the last and within
// 0.05 m plus a tenth of its drop across the ground of the eye (the drawn line runs from the eye
// to the line's top 0.4 m out from the lip, a slant of about 2 degrees), to the ground below or,
// for a rope shorter than the drop, its whole length; the rest is a coil lying on the ground
// (within 0.1 m), every point of it out from the face, on the side agh_facing points to. Its
// length, agh_length, is measured from the lip's height, the hook taking the drop to its eye
// (docs/placed-rope.md), within 0.5 m. [] when nothing is wrong.
_m set ["hangs", {
    params ["_anchor", "_lip"];
    private _pts = _anchor getVariable ["agh_ropeDrawn", []];
    if (count _pts < 2) exitWith { [format ["this machine draws %1 points", count _pts]] };
    private _bad = [];
    private _len = _anchor getVariable ["agh_length", 0];
    private _fd = _anchor getVariable ["agh_facing", 0];
    private _f = [sin _fd, cos _fd, 0];
    private _p0 = _pts select 0;
    private _across = { params ["_a", "_b"]; [_a select 0, _a select 1, 0] distance [_b select 0, _b select 1, 0] };
    private _eyeDrop = (_lip select 2) - (_p0 select 2);
    if ([_p0, _lip] call _across > 0.6 || { _eyeDrop < -0.05 } || { _eyeDrop > 0.6 }) then {
        _bad pushBack format ["the rope's first point %1 is not at the eye of a hook on the lip %2", _p0, _lip];
    };
    private _k = 1;
    private _hanging = true;
    while { _hanging && { _k < count _pts } } do {
        private _p = _pts select _k;
        if ([_p, _p0] call _across > 0.05 + 0.1 * ((_p0 select 2) - (_p select 2)) || { (_p select 2) >= ((_pts select (_k - 1)) select 2) }) then {
            _hanging = false;
        } else { _k = _k + 1 };
    };
    private _last = _pts select (_k - 1);
    private _total = 0;
    for "_i" from 1 to (count _pts - 1) do { _total = _total + ((_pts select _i) distance (_pts select (_i - 1))) };
    private _drop = (_lip select 2) - getTerrainHeightASL _p0;
    if (_drop > _len + 0.3) then {
        if (_k < count _pts) then { _bad pushBack format ["the rope shorter than the drop does not hang its whole length straight: it bends at point %1 of %2", _k, count _pts] };
        if (abs (((_lip select 2) - (_last select 2)) - _len) > 0.5) then { _bad pushBack format ["the rope hangs %1 m below the lip, its length is %2 m", (_lip select 2) - (_last select 2), _len] };
    } else {
        if (((_last select 2) - getTerrainHeightASL _last) > 0.1) then { _bad pushBack format ["the hanging rope ends %1 m above the ground", (_last select 2) - getTerrainHeightASL _last] };
        private _coil = _pts select [_k, count _pts];
        private _air = _coil select { ((_x select 2) - getTerrainHeightASL _x) > 0.1 };
        if (_air isNotEqualTo []) then { _bad pushBack format ["%1 points of the spare length are off the ground, as %2", count _air, _air select 0] };
        private _in = _coil select { ((_x vectorDiff _lip) vectorDotProduct _f) <= 0 };
        if (_in isNotEqualTo []) then { _bad pushBack format ["%1 points of the coil are not out from the face, as %2", count _in, _in select 0] };
        if (abs (_total + _eyeDrop - _len) > 0.5) then { _bad pushBack format ["the rope drawn is %1 m long below the hook, which takes %2 m to its eye; its length is %3 m", _total, _eyeDrop, _len] };
    };
    _bad
}];

// (client) How far the rope this machine draws for _anchor lies from the server's rope _pose,
// [points drawn, points posed, the largest distance from a drawn point to the nearest posed
// point and from a posed point to the nearest drawn one, m] (MP-01, US-001 criterion 2).
_m set ["apart", {
    params ["_anchor", "_pose"];
    private _pts = _anchor getVariable ["agh_ropeDrawn", []];
    if (_pts isEqualTo [] || { _pose isEqualTo [] }) exitWith { [count _pts, count _pose, 1e9] };
    private _far = 0;
    { private _p = _x; private _d = 1e9; { _d = _d min (_p distance _x) } forEach _pose; _far = _far max _d } forEach _pts;
    { private _p = _x; private _d = 1e9; { _d = _d min (_p distance _x) } forEach _pts; _far = _far max _d } forEach _pose;
    [count _pts, count _pose, _far]
}];

// (body) The catch every check of a rope's look starts from: a _class (a 20 ft container by
// default) at X, Y facing north, its south lip found by "lips", and p1 throwing _item from 6 m
// straight south of it onto its top 0.3 m behind the lip; with _bearing, from that way instead,
// and with _highest, at the highest lip, as a roof's, rather than the lowest. agh_decided must
// be recorded on the server. Returns [anchor, shot, lip ASL, object, decision]; the anchor is objNull on a miss.
_m set ["catchAt", {
    params ["_item", ["_class", "Land_Cargo20_military_green_F"], ["_bearing", 180], ["_highest", false], ["_below", 1.5]];
    private _acc = call skd_lib_acceptance_m01;
    private _x0 = _acc get "X";
    private _y0 = _acc get "Y";
    private _g = getTerrainHeightASL [_x0, _y0];
    private _obj = [_class, [_x0, _y0, _g], 0] call skd_fnc_create;
    private _lips = [_obj, (_bearing + 180) mod 360, 0, _g + 0.3, _g + 2 * ((((boundingBoxReal _obj) select 1) select 2) max 1) + 1] call (_acc get "lips");
    [count _lips, ">", 0, format ["the check finds a lip of %1", _class]] call skd_fnc_expect;
    _lips = _lips select { (_x select 1) isNotEqualTo [] };
    [count _lips, ">", 0, format ["the check finds a lip of %1 with a top a hook can land on", _class]] call skd_fnc_expect;
    (_lips select ([0, count _lips - 1] select _highest)) params ["_lip", "_top"];
    private _target = _top vectorAdd [0, 0, -0.1];
    (["p1", _target, _bearing, 6, _below] call (_acc get "stand")) params ["", "_block"];
    [["p1", _obj, _target vectorAdd [0, 0, 1], _target vectorAdd [0, 0, -0.5]] call (_acc get "seen"), "==", true, "p1 has the target to throw at, where the check aims (the check's staging)"] call skd_fnc_expect;
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = ["p1", _item, _target] call (_acc get "throw");
    private _dec = [_seen] call (_acc get "decided");
    if (!isNull _block) then { deleteVehicle _block };
    private _anchor = objNull;
    if ((_dec select 2) isEqualTo "catch") then {
        ["server", { count (allMissionObjects "agh_anchor") > 0 }, "the server has the rope up", 5] call skd_fnc_waitUntil;
        _anchor = ["server", { private _a = allMissionObjects "agh_anchor"; _a select (count _a - 1) }] call skd_fnc_on;
    };
    [_anchor, _shot, _lip, _obj, _dec]
}];

// (any) Listens to the mod's CBA event _event on this machine, as another mod may (6.6): each
// raise is kept, [tick, arguments], in acc_m01_heard under the event's name, until "unlisten".
// It lets a check wait, with a ceiling, for a second raise that must not come.
_m set ["listen", {
    params ["_event"];
    if (isNil "acc_m01_heard") then { acc_m01_heard = createHashMap; acc_m01_ears = createHashMap };
    acc_m01_heard set [_event, []];
    if !(_event in acc_m01_ears) then {
        acc_m01_ears set [_event, [_event, compile format ["(acc_m01_heard get %1) pushBack [diag_tickTime, _this]", str _event]] call CBA_fnc_addEventHandler];
    };
    true
}];

// (any) Stops every listening "listen" started on this machine.
_m set ["unlisten", {
    if (isNil "acc_m01_ears") exitWith { true };
    { [_x, _y] call CBA_fnc_removeEventHandler } forEach acc_m01_ears;
    acc_m01_ears = createHashMap;
    acc_m01_heard = createHashMap;
    true
}];

// (any) The raises of _event heard on this machine since "listen": [[tick, arguments], ...].
_m set ["heard", {
    params ["_event"];
    if (isNil "acc_m01_heard") exitWith { [] };
    acc_m01_heard getOrDefault [_event, []]
}];

// (client) Sends the server a landing report of the unit's own, as a modified client can from
// its debug console: agh_fnc_srvLanding with _args after the unit (spec/07-tech-stack.md,
// 6.5), by the remote execution every client may use. Returns the tick it sent it.
_m set ["forge", {
    params ["_args"];
    ([player] + _args) remoteExecCall ["agh_fnc_srvLanding", 2];
    diag_tickTime
}];

// The forge for "throw": at the apex of a real throw, before the hook touches anything, the
// thrower's machine sends the report held in acc_m01_forgeArgs, [item, origin, touched, normal,
// object] ([] as the origin for where the hook really left the hand), with an arrival of 8 m/s
// from the origin's side and 5 m/s down. The forged report reaches the server first and so
// answers the throw; the mod's own report then finds no throw left. Notes the tick it sent it
// in acc_m01_shot under "forged".
_m set ["forgeCode", "params ['_p', '_o']; private _a = +acc_m01_forgeArgs; if ((_a select 1) isEqualTo []) then { _a set [1, _o] }; private _d = (_a select 2) vectorDiff (_a select 1); _d set [2, 0]; _a pushBack (((vectorNormalized _d) vectorMultiply 8) vectorAdd [0, 0, -5]); acc_m01_shot set ['forged', [_a] call ((call skd_lib_acceptance_m01) get 'forge')]"];

// (body) Builds a container at X, Y and stands p1 on a block _dist m south of its south lip,
// feet 1.5 m below its top, facing it. Returns [container, lip, the top 0.3 m behind the lip,
// the block] (the oracle of "lips").
_m set ["forgeScene", {
    params ["_dist"];
    private _acc = call skd_lib_acceptance_m01;
    private _x0 = _acc get "X";
    private _y0 = _acc get "Y";
    private _g = getTerrainHeightASL [_x0, _y0];
    private _obj = ["Land_Cargo20_military_green_F", [_x0, _y0, _g], 0] call skd_fnc_create;
    private _lips = ([_obj, 0, 0, _g + 0.3, _g + 6] call (_acc get "lips")) select { (_x select 1) isNotEqualTo [] };
    [count _lips, ">", 0, "the check finds the container's south lip with a top"] call skd_fnc_expect;
    (_lips select 0) params ["_lip", "_top"];
    (["p1", _top, 180, _dist, 1.5] call (_acc get "stand")) params ["", "_block"];
    ["p1", { [[_this select 0]] call ((call skd_lib_acceptance_m01) get "kit"); acc_m01_forgeObj = _this select 1; true }, ["agh_hook_short", _obj]] call skd_fnc_on;
    [_obj, _lip, _top, _block]
}];

// (server) What the server has: [ropes, missed hooks, agh_decided raised since "listen" on
// agh_decided].
_m set ["counts", {
    [count (allMissionObjects "agh_anchor"), count (allMissionObjects "agh_hook_holder"), count (["agh_decided"] call ((call skd_lib_acceptance_m01) get "heard"))]
}];

// (body) Waits _ceiling s for the server to have more of anything than _had, its "counts" from
// before: a rope, a missed hook or a decision. Returns its "counts" at the end. The server
// listens to agh_decided ("listen") from before _had.
_m set ["nothingComes", {
    params ["_had", ["_ceiling", 4]];
    ["server", {
        private _now = call ((call skd_lib_acceptance_m01) get "counts");
        private _had = _this select 0;
        (_now select 0) > (_had select 0) || { (_now select 1) > (_had select 1) } || { (_now select 2) > (_had select 2) }
    }, "more ropes, missed hooks or decisions", _ceiling, [_had]] call skd_fnc_tryWaitUntil;
    ["server", { call ((call skd_lib_acceptance_m01) get "counts") }] call skd_fnc_on
}];

// (client) Starts logging, each frame, where this machine has every missed hook: in
// acc_m01_holders, [tick, holder, position ASL, height above the ground], at most 3000 rows.
_m set ["watchHolders", {
    acc_m01_holders = [];
    if (!isNil "acc_m01_holdersEh") then { removeMissionEventHandler ["EachFrame", acc_m01_holdersEh] };
    acc_m01_holdersEh = addMissionEventHandler ["EachFrame", {
        if (count acc_m01_holders > 3000) exitWith {};
        { private _p = getPosASL _x; acc_m01_holders pushBack [diag_tickTime, _x, _p, (_p select 2) - getTerrainHeightASL _p] } forEach (allMissionObjects "agh_hook_holder");
    }];
    true
}];

// (any) The rope's state on the anchor, as this machine reads it (spec/07-tech-stack.md, 6.4).
_m set ["state", {
    params ["_a"];
    [_a getVariable "agh_holder", _a getVariable "agh_length", _a getVariable "agh_bottomASL", _a getVariable "agh_item", _a getVariable "agh_source", _a getVariable "agh_facing"]
}];

// (any) The first surface of _obj a ray from _from to _to meets: [position ASL, normal] or [].
// The geometry LOD, with the view geometry where a model has none.
_m set ["rayOn", {
    params ["_from", "_to", "_obj"];
    private _hits = lineIntersectsSurfaces [_from, _to, objNull, objNull, true, 8, "GEOM", "VIEW"];
    private _i = _hits findIf { (_x select 2) isEqualTo _obj || { (_x select 3) isEqualTo _obj } };
    if (_i < 0) exitWith { [] };
    [(_hits select _i) select 0, (_hits select _i) select 1]
}];

// (any) Whether anything at all, terrain included, lies on the ray.
_m set ["rayAny", {
    params ["_from", "_to"];
    (count (lineIntersectsSurfaces [_from, _to, objNull, objNull, true, 1, "GEOM", "VIEW"]) > 0) || { terrainIntersectASL [_from, _to] }
}];

// (any) The lips of _obj a hook travelling the way _dir (degrees) meets, found apart from the
// mod, as ROPE-03 defines an edge: horizontal rays every 0.05 m up a column, _side metres to the
// right of the object's position, from _z0 to _z1 ASL. A lip is where a face that faces the hook
// ends upward, with a level top (normal z at least 0.8) the top depth deep behind it, met by a
// ray down the top depth and 0.05 m in, within 0.1 m of the face's end (ROPE-03 part 1); or a
// level floor within 0.6 m behind it (a railing, parapet or sill), below the face's end by less
// than the catch height (agh_edgeCatchHeight) less 0.15 m, clear of the rays' 0.05 m steps, or,
// behind a top too shallow to be one, by no more than the catch height and its 0.05 m; a top
// shallower than the top depth with no such floor behind it is no lip; nothing within 1.5 m below it 1 m out (part 2);
// and nothing in front of it 0.12 m above, out to 1 m. Returns [[lip ASL, top ASL, face ASL],
// ...], the lip on the face's end, the top 0.3 m behind the lip on the surface a hook lies on
// there, and the face 0.3 m below the lip, lowest first.
_m set ["lips", {
    params ["_obj", "_dir", "_side", "_z0", "_z1"];
    private _acc = call skd_lib_acceptance_m01;
    private _d = [sin _dir, cos _dir, 0];
    private _n = [cos _dir, -(sin _dir), 0];
    private _c = getPosASL _obj;
    private _r = (boundingBoxReal _obj) select 2;
    private _s = (_c vectorAdd (_d vectorMultiply -(_r + 2))) vectorAdd (_n vectorMultiply _side);
    private _rows = [];
    for "_z" from _z0 to _z1 step 0.05 do {
        private _from = [_s select 0, _s select 1, _z];
        private _hit = [_from, _from vectorAdd (_d vectorMultiply (2 * _r + 4)), _obj] call (_acc get "rayOn");
        _rows pushBack [_z, _hit];
    };
    private _out = [];
    for "_k" from 0 to (count _rows - 2) do {
        (_rows select _k) params ["_z", "_hit"];
        if (_hit isNotEqualTo []) then {
            _hit params ["_p", "_nrm"];
            private _facing = (abs (_nrm select 2) < 0.5) && { (_nrm vectorDotProduct _d) < -0.3 };
            private _next = (_rows select (_k + 1)) select 1;
            private _ends = _next isEqualTo [] || { ((_next select 0) vectorDiff _p) vectorDotProduct _d > 0.1 };
            if (_facing && _ends) then {
                private _lip = [_p select 0, _p select 1, _z];
                private _top = [];
                private _ch = missionNamespace getVariable ["agh_edgeCatchHeight", 1];
                private _catchH = _ch - 0.15;
                // The level surface _x m behind the lip, from 0.1 m above it down to the catch
                // height and its 0.05 m below it: [position ASL] or []. The ray starts just above
                // that band, so a plate leaning over the top, as over Land_Cargo_Tower_V1_F's
                // gratings, does not hide it.
                private _level = {
                    private _at = _lip vectorAdd (_d vectorMultiply _this);
                    private _down = [[_at select 0, _at select 1, _z + 0.15], [_at select 0, _at select 1, _z - 1.1], _obj] call (_acc get "rayOn");
                    if (_down isNotEqualTo [] && { ((_down select 1) select 2) >= 0.8 } && { ((_down select 0) select 2) > _z - _ch - 0.05 } && { ((_down select 0) select 2) < _z + 0.1 }) then { _down select 0 } else { [] }
                };
                private _atLip = { _this isNotEqualTo [] && { (_this select 2) > _z - 0.1 } };
                private _near = 0.08 call _level;
                private _deep = ((missionNamespace getVariable ["agh_edgeTopDepth", 0.15]) + 0.05) call _level;
                private _floors = ([0.2, 0.3, 0.45, 0.6] apply { _x call _level }) select { _x isNotEqualTo [] && { (_x select 2) <= _z - 0.1 } };
                // A top the top depth deep at the lip (ROPE-03 part 1).
                if (_deep call _atLip) then { _top = _deep };
                // Else the top of a railing, parapet or sill, the floor behind it no more than the
                // catch height less 0.15 m below; or, below a top too shallow to be one, no more
                // than the catch height, judged to 0.05 m. A shallow top with no such floor behind
                // it, as a 0.1 m sill 1.13 m above the floor behind (Land_Cargo_Patrol_V1_F's
                // west window, r-20261210-*), is no top by part 1 and no lip.
                if (_top isEqualTo []) then {
                    private _f = _floors select { (_x select 2) > _z - _catchH };
                    if (_f isEqualTo [] && { _near call _atLip }) then { _f = _floors };
                    if (_f isNotEqualTo []) then { _top = [_f select 0, _near] select (_near call _atLip) };
                };
                if (_top isNotEqualTo []) then {
                    private _zt = (_z max (_top select 2)) min (_z + 0.05);
                    _lip set [2, _zt];
                    private _out1 = _lip vectorAdd (_d vectorMultiply -1);
                    private _drop = [[_out1 select 0, _out1 select 1, _zt - 0.05], [_out1 select 0, _out1 select 1, _zt - 1.5]] call (_acc get "rayAny");
                    private _open = [_lip vectorAdd [0, 0, 0.12], (_lip vectorAdd (_d vectorMultiply -1)) vectorAdd [0, 0, 0.12]] call (_acc get "rayAny");
                    if (!_drop && !_open) then {
                        // Where a hook lies on the top: 0.3 m behind the lip, or, on a top less
                        // deep, as deep as it reaches; behind a railing, parapet or sill, the
                        // floor 0.3 m behind it.
                        private _onTop = [];
                        {
                            if (_onTop isEqualTo []) then {
                                private _behind = _lip vectorAdd (_d vectorMultiply _x);
                                private _h = [[_behind select 0, _behind select 1, _zt + 1], [_behind select 0, _behind select 1, _zt - 1.2], _obj] call (_acc get "rayOn");
                                if (_h isNotEqualTo [] && { abs (((_h select 0) select 2) - _zt) < 0.1 } && { ((_h select 1) select 2) >= 0.8 }) then { _onTop = _h };
                            };
                        } forEach [0.3, 0.2, 0.1];
                        if (_onTop isEqualTo []) then {
                            private _behind = _lip vectorAdd (_d vectorMultiply 0.3);
                            _onTop = [[_behind select 0, _behind select 1, _zt + 1], [_behind select 0, _behind select 1, _zt - 1.2], _obj] call (_acc get "rayOn");
                        };
                        private _faceRow = _rows select ((_k - 6) max 0);
                        private _face = if ((_faceRow select 1) isEqualTo []) then { [] } else { (_faceRow select 1) select 0 };
                        _out pushBack [_lip, if (_onTop isEqualTo []) then { [] } else { _onTop select 0 }, _face];
                    };
                };
            };
        };
    };
    _out
}];

// (body) The unit of player _who stands _dist metres from _target across the ground, the way
// _bearing (degrees, from the target toward the thrower), facing the target, with its feet
// _below metres under the target: on the ground, or, where that is above the ground, on a VR
// block sunk so its top is there. Returns [the feet's ASL position, the block or objNull].
_m set ["stand", {
    params ["_who", "_target", "_bearing", ["_dist", 6], ["_below", 1]];
    private _b = [sin _bearing, cos _bearing, 0];
    private _at = _target vectorAdd (_b vectorMultiply _dist);
    private _g = getTerrainHeightASL _at;
    private _feet = _g max ((_target select 2) - _below);
    private _block = objNull;
    if (_feet > _g + 0.3) then {
        // The block is 10.5 m across: its centre 4 m behind the unit leaves 1.25 m of top in front.
        private _c = _at vectorAdd (_b vectorMultiply 4);
        _block = ["Land_VR_Block_04_F", [_c select 0, _c select 1, _feet - 9], _bearing] call skd_fnc_create;
    } else { _feet = _g };
    private _pos = [_at select 0, _at select 1, _feet];
    if (!isNull _block) then {
        // On a dedicated server the block reaches the player's machine a moment after it is made;
        // a unit put there before it has arrived falls to the ground.
        // The wait's arguments go to that machine once: an object that has not reached it yet
        // arrives there as objNull and stays so. The block goes by its netId, looked up there at
        // each try. The wait asks the player's machine for what it stands on: a ray down through
        // the feet meets the block's top within 0.3 m of where the feet go, the tolerance the
        // unit is held to once it stands.
        private _blockWait = {
            params ["_id", "_pos"];
            private _bl = _id call BIS_fnc_objectFromNetId;
            !isNull _bl && {
                private _hits = (lineIntersectsSurfaces [_pos vectorAdd [0, 0, 1], _pos vectorAdd [0, 0, -0.5], player, objNull, true, -1, "GEOM", "VIEW"]) select { ((_x select 2) isEqualTo _bl) || { (_x select 3) isEqualTo _bl } };
                _hits isNotEqualTo [] && { abs ((((_hits select 0) select 0) select 2) - (_pos select 2)) < 0.3 }
            }
        };
        // skd_fnc_create makes the block on the server and then moves it into place; now and then
        // the player's machine keeps the block where it was made, at [0, 0], for over 10 s
        // (r-20261209-130812-7). The server, where the block is local, then puts it in place again,
        // which goes to every machine anew, at most three times.
        private _feetAt = [_at select 0, _at select 1, _feet];
        private _inPlace = false;
        for "_try" from 1 to 3 do {
            if (!_inPlace) then {
                if (_try > 1) then {
                    private _w = getPosWorld _block;
                    _block setPosWorld (_w vectorAdd [0, 0, 0.01]);
                    _block setDir _bearing;
                    _block setPosWorld _w;
                };
                _inPlace = [_who, _blockWait, format ["%1 has the block to stand on, in place", _who], 5, [_block call BIS_fnc_netId, _feetAt]] call skd_fnc_tryWaitUntil;
            };
        };
        if (!_inPlace) then {
            [format ["the block where %1 is to stand: on the server, and on %1", _who], [_block call BIS_fnc_netId, getPosASL _block, [_who, {
                private _bl = (_this select 0) call BIS_fnc_objectFromNetId;
                if (isNull _bl) then { "not there" } else { getPosASL _bl }
            }, [_block call BIS_fnc_netId]] call skd_fnc_on, _feetAt]] call skd_fnc_evidence;
            [false, "==", true, format ["%1 has the block to stand on, in place", _who]] call skd_fnc_expect;
        };
    };
    // Every throw is a standing player's: a stance key that reaches the game from the machine's own
    // keyboard would lower the hand by up to 1.5 m and send the hook elsewhere than the check aims.
    // The game's adjusted stances ("aadj...") are lower or to the side and count as STAND.
    if !([_who, { stance player isEqualTo "STAND" && { ((toLower animationState player) select [0, 4]) isNotEqualTo "aadj" } }] call skd_fnc_on) then {
        [format ["%1 is not standing before the throw, and is stood up: stance, state", _who], [_who, { [stance player, animationState player] }] call skd_fnc_on] call skd_fnc_evidence;
        [_who, { player playActionNow "PlayerStand"; true }] call skd_fnc_on;
        [_who, { stance player isEqualTo "STAND" && { ((toLower animationState player) select [0, 4]) isNotEqualTo "aadj" } }, format ["%1 stands upright", _who], 8] call skd_fnc_waitUntil;
    };
    // Put there by the unit's own machine, as skd_fnc_place does, but held to within 2.5 m: by a
    // rock the engine pushes a unit along the block out of the rock, and the aim is taken from
    // where the hook leaves the hand. On a dedicated server a unit put on a block that has only
    // just arrived may still drop through it: it is put there again, at most five times, until
    // it stands there over 40 frames.
    private _stood = false;
    for "_i" from 1 to 5 do {
        if (!_stood) then {
            [_who, { player setDir (_this select 1); player setPosASL (_this select 0); player setVelocity [0, 0, 0]; true }, [_pos, (_bearing + 180) mod 360]] call skd_fnc_on;
            ["server", { ((getPosASL (_this select 1)) distance (_this select 0)) < 2.5 }, format ["the server has %1 where it was put", _who], 10, [_pos, [_who] call skd_fnc_player]] call skd_fnc_waitUntil;
            private _f = [_who, { diag_frameNo }] call skd_fnc_on;
            [_who, { diag_frameNo > (_this select 0) + 40 }, "forty frames pass", 5, [_f]] call skd_fnc_waitUntil;
            _stood = [_who, { abs (((getPosASL player) select 2) - ((_this select 0) select 2)) < 0.3 }, [_pos]] call skd_fnc_on;
        };
    };
    if (!_stood) then { [format ["%1 put at, and where it is", _who], [_pos, [_who, { getPosASL player }] call skd_fnc_on]] call skd_fnc_evidence };
    [_stood, "==", true, format ["%1 stands where it was put", _who]] call skd_fnc_expect;
    [_pos, _block]
}];

// (body) Waits up to 10 s until the machine of player _who has _obj where the check aims: a ray
// there from _from to _to meets it. On a dedicated server an object the check made reaches the
// player's machine a moment later, and a hook thrown before it is there flies on through where it
// stands (US-001-1, r-20261210-073655-11: the first throw of a fresh session touched the ground
// 14 m beyond the shop's roof). Returns whether it arrived, and lists what the ray meets when not.
// A catch round throws anyway, as a throw that touches away from its aim is not judged; a single
// catch ("catchAt") fails as its staging.
_m set ["seen", {
    params ["_who", "_obj", "_from", "_to"];
    private _ok = [_who, {
        params ["_id", "_from", "_to"];
        private _o = _id call BIS_fnc_objectFromNetId;
        !isNull _o && { ([["GEOM", "VIEW"], ["FIRE", "GEOM"]] findIf { ((lineIntersectsSurfaces [_from, _to, objNull, objNull, true, 16, _x select 0, _x select 1]) findIf { ((_x select 2) isEqualTo _o) || { (_x select 3) isEqualTo _o } }) >= 0 }) >= 0 }
    }, format ["%1 has the target to throw at", _who], 10, [_obj call BIS_fnc_netId, _from, _to]] call skd_fnc_tryWaitUntil;
    if (!_ok) then {
        [format ["%1 does not have the target where the check aims: object, ray from, to, and what the ray meets there", _who], [_who, {
            params ["_id", "_from", "_to"];
            [_id call BIS_fnc_objectFromNetId, _from, _to, (lineIntersectsSurfaces [_from, _to, objNull, objNull, true, 16, "GEOM", "VIEW"]) apply { [_x select 0, _x select 2, _x select 3] }]
        }, [_obj call BIS_fnc_netId, _from, _to]] call skd_fnc_on] call skd_fnc_evidence;
    };
    _ok
}];

// (any) Whether a lip "lips" found on _obj, the hook travelling the way _dir, is a real lip as
// ROPE-03 holds the rock cliff to its bar: the face meets a level top (normal z at least the
// top-normal setting) the top-depth setting deep at a corner, its height 0.05 m, 0.1 m and the
// top depth behind the lip within 0.05 m of each other and of the lip's, so the top does not
// round over to the lip; and it drops sheer, nothing within the drop setting below the lip 0.3 m
// out from it, so the face does not lean out below it. A lip that fails either is a rough
// rounded rock, not held to the bar (plan/deferred/06-rough-rounded-rocks.md).
_m set ["realLip", {
    params ["_obj", "_entry", "_dir"];
    private _acc = call skd_lib_acceptance_m01;
    private _lip = _entry select 0;
    private _zl = _lip select 2;
    private _d = [sin _dir, cos _dir, 0];
    private _nz = missionNamespace getVariable ["agh_edgeTopNormal", 0.8];
    private _depth = missionNamespace getVariable ["agh_edgeTopDepth", 0.15];
    private _dropH = missionNamespace getVariable ["agh_edgeDrop", 1.5];
    private _hs = [];
    {
        private _at = _lip vectorAdd (_d vectorMultiply _x);
        private _h = [[_at select 0, _at select 1, _zl + 0.5], [_at select 0, _at select 1, _zl - 0.5], _obj] call (_acc get "rayOn");
        _hs pushBack ([-1e9, (_h select 0) select 2] select (_h isNotEqualTo [] && { ((_h select 1) select 2) >= _nz }));
    } forEach [0.05, 0.1, _depth];
    private _flat = ((selectMax _hs) - (selectMin _hs)) < 0.05 && { (selectMax _hs) < _zl + 0.1 } && { (selectMin _hs) > _zl - 0.1 };
    private _out = _lip vectorAdd (_d vectorMultiply -0.3);
    private _sheer = !([[_out select 0, _out select 1, _zl - 0.05], [_out select 0, _out select 1, _zl - _dropH]] call (_acc get "rayAny"));
    _flat && _sheer
}];

// (any) Whether the hook touched _obj at _c where ROPE-03 gives no edge whatever lies near, the
// hook travelling the way _dir: "underside" for a surface that faces more than 30 degrees below
// level, "runs on" for a face that runs on higher than the catch height above the touched point,
// which ROPE-03 counts the flat wall face, a miss target; "flies on" for a touch just above a top
// whose arrival, given as the hook's velocity _vel, meets nothing within 1 m on (ROPE-03, a miss);
// "" otherwise. The touch is on a top
// when a ray down 0.03 m out from it meets a level surface from 0.2 m under it to 0.05 m above
// it. It is on an
// underside when a ray up and in from 0.3 m below and 0.3 m out meets, within 0.05 m of it, a
// surface whose normal z is under -0.5. A face runs on when level rays toward it 0.3 m, 0.6 m
// and the catch height plus 0.15 m above the touch each meet a face (normal z under the
// top-normal setting) within 0.1 m, along the way the hook travels, of the face a level ray at the
// touch's height meets: the same face, not one set back behind a top.
_m set ["noEdge", {
    params ["_obj", "_c", "_dir", ["_vel", []]];
    private _acc = call skd_lib_acceptance_m01;
    private _d = [sin _dir, cos _dir, 0];
    private _nz = missionNamespace getVariable ["agh_edgeTopNormal", 0.8];
    private _ch = missionNamespace getVariable ["agh_edgeCatchHeight", 1];
    private _o = _c vectorAdd (_d vectorMultiply -0.03);
    private _down = [[_o select 0, _o select 1, (_c select 2) + 0.3], [_o select 0, _o select 1, (_c select 2) - 0.3], _obj] call (_acc get "rayOn");
    // "flies on": a touch reported just above a level top, up to 0.2 m, whose arrival, the hook's
    // velocity at the touch, runs on from it 1 m and meets nothing on the geometry LOD, is on no
    // surface (ROPE-03, M17-005): the hook flies on, as over the sill of the open north window of
    // Land_Cargo_Patrol_V1_F, and it is a miss. The ray passes through the loose rope's drawn
    // pieces (rope.p3d), the bare hook and the missed hook's holder, which lie along the hook's
    // own way and are no surface the hook met (spec/07, section 6.1).
    private _fliesOn = {
        params ["_from", "_to"];
        private _own = {
            private _o = _this;
            !isNull _o && { (_o isKindOf "agh_hook_holder") || { private _m = toLower ((getModelInfo _o) select 1); ("rope.p3d" in _m) || { "hook_bare" in _m } } }
        };
        private _hits = (lineIntersectsSurfaces [_from, _to, objNull, objNull, true, 16, "GEOM", "VIEW"]) select { !((_x select 2) call _own) && { !((_x select 3) call _own) } };
        _hits isEqualTo [] && { !(terrainIntersectASL [_from, _to]) }
    };
    if (count _vel == 3 && { (vectorMagnitude _vel) > 0.1 } && { _down isNotEqualTo [] } && { ((_down select 1) select 2) >= _nz } && { ((_c select 2) - ((_down select 0) select 2)) < 0.2 } && { ((_c select 2) - ((_down select 0) select 2)) > 0 } && { [_c, _c vectorAdd ((vectorNormalized _vel) vectorMultiply 1)] call _fliesOn }) exitWith { "flies on" };
    // The game gives a touch on the fire geometry, which can lie up to some 0.2 m off the geometry
    // LOD's surface (below), so a touch up to 0.2 m above a level top, or 0.05 m under it, is on it;
    // a touch on an underside has its own top above it, further than that.
    if (_down isNotEqualTo [] && { ((_down select 1) select 2) >= _nz } && { ((_c select 2) - ((_down select 0) select 2)) < 0.2 } && { ((_c select 2) - ((_down select 0) select 2)) > -0.05 }) exitWith { "" };
    private _up = [(_c vectorAdd (_d vectorMultiply -0.3)) vectorAdd [0, 0, -0.3], (_c vectorAdd (_d vectorMultiply 0.1)) vectorAdd [0, 0, 0.1], _obj] call (_acc get "rayOn");
    if (_up isNotEqualTo [] && { ((_up select 1) select 2) < -0.5 } && { ((_up select 0) distance _c) < 0.05 }) exitWith { "underside" };
    // The face touched, on the geometry LOD: the game gives a touch on the fire geometry, which
    // can lie up to some 0.2 m behind the geometry LOD's face (Land_Cargo_Patrol_V1_F's north face).
    private _f = [_c vectorAdd (_d vectorMultiply -0.5), _c vectorAdd (_d vectorMultiply 0.5), _obj] call (_acc get "rayOn");
    _f = if (_f isEqualTo []) then { _c } else { _f select 0 };
    private _on = true;
    {
        if (_on) then {
            private _from = (_c vectorAdd (_d vectorMultiply -0.5)) vectorAdd [0, 0, _x];
            private _h = [_from, _from vectorAdd _d, _obj] call (_acc get "rayOn");
            _on = _h isNotEqualTo [] && { abs (((_h select 0) vectorDiff _f) vectorDotProduct _d) < 0.1 } && { ((_h select 1) select 2) < _nz };
        };
    } forEach [0.3, 0.6, _ch + 0.15];
    ["", "runs on"] select _on
}];

// (any) Whether the top of a lip "lips" found, _entry, the hook travelling the way _dir, lies
// under a hook thrown at it whichever of the check's three approaches it comes from: on the way
// it is pulled back, from where it is aimed to the lip, straight on and 45 degrees either way, a
// ray down every 0.05 m, from 1 m above the lip to 0.3 m below it, meets _obj, but for one ray in
// a row, a gap narrower than 0.1 m (ROPE-03). A column that runs along a beam over an opening, as
// the middle of the south side of Land_Cargo_Patrol_V1_F's platform runs along the 0.06 m beam
// beside its ladder hatch, is a top only straight on: from 45 degrees the hook meets the beam's
// side over the hatch, with no top below it (M01-007). A top lower than the lip, the floor behind
// a railing, parapet or sill, holds. US-025-4 keeps by it; the rock cliff keeps by "realLip",
// whose narrow tops a hook from 45 degrees can leave at a corner and still touch where aimed.
_m set ["topEachWay", {
    params ["_obj", "_entry", "_dir"];
    private _acc = call skd_lib_acceptance_m01;
    _entry params ["_lip", "_top"];
    if (_top isEqualTo [] || { (_top select 2) < (_lip select 2) - 0.1 }) exitWith { true };
    private _zl = _lip select 2;
    private _d = [sin _dir, cos _dir, 0];
    private _back = ((_top vectorDiff _lip) vectorDotProduct _d) max 0;
    private _ok = true;
    {
        private _way = [sin (_dir + _x), cos (_dir + _x), 0];
        private _len = (_back / cos _x) - 0.02;
        private _gap = 0;
        for "_t" from 0 to _len step 0.05 do {
            if (_ok) then {
                private _p = _top vectorAdd (_way vectorMultiply -_t);
                private _h = [[_p select 0, _p select 1, _zl + 1], [_p select 0, _p select 1, _zl - 0.3], _obj] call (_acc get "rayOn");
                if (_h isNotEqualTo []) then { _gap = 0 } else { _gap = _gap + 1 };
                if (_gap > 1) then { _ok = false };
            };
        };
    } forEach [0, 45, -45];
    _ok
}];

// (body) Throws the short hook at a lip of _obj that "lips" finds, the way each of _dirs
// (degrees, the way the hook travels), between _z0 and _z1 ASL: the lowest lip that _keep
// ([obj, lip, dir] call _keep, true by default) holds, in the first of the columns _sides that
// has one; onto the top 0.3 m behind the lip and onto the face 0.3 m below it, straight on and 45
// degrees either way, from 6 m. Returns [throws judged, throws not judged, throws made, throws
// that touched where ROPE-03 gives no edge], each throw as [label, dir, approach, kind, target,
// contact, decision, origin], the last also with "noEdge"'s answer. A throw is judged when it touched
// within 0.6 m of its aim, and not on an underside or a face that runs on ("noEdge"): ROPE-03
// gives those no edge, so the check holds such a throw to miss, and lists it apart.
_m set ["catchRound", {
    params ["_label", "_obj", "_dirs", "_z0", "_z1", ["_sides", [0, 1, -1, 2, -2]], ["_keep", { true }]];
    private _acc = call skd_lib_acceptance_m01;
    private _judged = [];
    private _off = [];
    private _wall = [];
    private _made = 0;
    {
        private _dir = _x;
        private _lip = [];
        {
            if (_lip isEqualTo []) then {
                // A lip with neither a top nor a face to aim at gives no throw, so the search goes on.
                private _found = ([_obj, _dir, _x, _z0, _z1] call (_acc get "lips")) select { ((_x select 1) isNotEqualTo [] || { (_x select 2) isNotEqualTo [] }) && { [_obj, _x, _dir] call _keep } };
                if (_found isNotEqualTo []) then { _lip = _found select 0 };
            };
        } forEach _sides;
        if (_lip isEqualTo []) then {
            _off pushBack [_label, _dir, "", "no lip found by the check", [], [], []];
        } else {
            _lip params ["_l", "_top", "_face"];
            {
                private _a = _x;
                {
                    _x params ["_kind", "_target"];
                    if (_target isNotEqualTo []) then {
                        // Onto a top the hook comes down from 1.5 m above it, aimed 0.1 m into the
                        // surface, so it does not skim over a narrow top; onto a face, from 1 m.
                        private _below = 1;
                        if (_kind isEqualTo "top") then { _target = _target vectorAdd [0, 0, -0.1]; _below = 1.5 };
                        (["p1", _target, _dir + 180 + _a, 6, _below] call (_acc get "stand")) params ["", "_block"];
                        private _way = [sin (_dir + _a), cos (_dir + _a), 0];
                        if (_kind isEqualTo "top") then {
                            ["p1", _obj, _target vectorAdd [0, 0, 1], _target vectorAdd [0, 0, -0.5]] call (_acc get "seen");
                        } else {
                            ["p1", _obj, _target vectorAdd (_way vectorMultiply -1), _target vectorAdd (_way vectorMultiply 0.7)] call (_acc get "seen");
                        };
                        private _seen = count (["server", "agh_decided"] call skd_fnc_events);
                        private _heard = ["server", { count (["agh_decided"] call ((call skd_lib_acceptance_m01) get "heard")) }] call skd_fnc_on;
                        private _shot = ["p1", "agh_hook_short", _target] call (_acc get "throw");
                        // A throw the server never decides is listed as one the mod got wrong: the
                        // hook neither catches nor falls (THR-02, THR-03).
                        private _got = ["server", { params ["_n"]; count (["agh_decided"] call ((call skd_lib_acceptance_m01) get "heard")) > _n }, "the server decides the throw", 8, [_heard]] call skd_fnc_tryWaitUntil;
                        private _dec = if (_got) then { [_seen] call (_acc get "decided") } else { [objNull, "agh_hook_short", "no decision", ""] };
                        if (!isNull _block) then { deleteVehicle _block };
                        _made = _made + 1;
                        private _contact = _shot select 1;
                        // Where the hook left the hand, as the report's origin the server pulls toward.
                        private _row = [_label, _dir, _a, _kind, _target, _contact select [1, 5], _dec, (_shot select 0) select 1];
                        private _onObj = ((_contact select 2) distance _target) < 0.6;
                        if (!_onObj) then {
                            _off pushBack _row;
                        } else {
                            private _no = [_obj, _contact select 2, _dir + _a, _contact select 5] call (_acc get "noEdge");
                            if (_no isEqualTo "") then { _judged pushBack _row } else { _wall pushBack (_row + [_no]) };
                        };
                        if ((_dec select 2) isEqualTo "catch") then {
                            call (_acc get "takeDown");
                        } else {
                            ["server", { { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder"); true }] call skd_fnc_on;
                        };
                    };
                } forEach [["top", _top], ["face", _face]];
            } forEach [0, 45, -45];
        };
    } forEach _dirs;
    [_judged, _off, _made, _wall]
}];

// (body) p1 throws the short hook at _target on _obj (objNull for the ground) from _dist m the
// way _bearing, its feet _below m under the target, and the server decides. Returns [label,
// contact, decision, missed hooks lying with the short hook in them, ropes up, touched _obj];
// every missed hook and rope it left is gone again after.
_m set ["throwOnce", {
    params ["_label", "_obj", "_target", "_bearing", ["_below", 1], ["_dist", 6]];
    private _acc = call skd_lib_acceptance_m01;
    [count _target, "==", 3, format ["the check finds a point of the %1 to aim at", _label]] call skd_fnc_expect;
    (["p1", _target, _bearing, _dist, _below] call (_acc get "stand")) params ["", "_block"];
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = ["p1", "agh_hook_short", _target] call (_acc get "throw");
    private _dec = [_seen] call (_acc get "decided");
    if (!isNull _block) then { deleteVehicle _block };
    // The missed hook is made on the server after the decision; it is waited for, not assumed.
    ["server", { count (allMissionObjects "agh_hook_holder") + count (allMissionObjects "agh_anchor") > 0 }, "a missed hook or a rope", 3] call skd_fnc_tryWaitUntil;
    private _left = ["server", { [{ (magazineCargo _x) isEqualTo ["agh_hook_short"] } count (allMissionObjects "agh_hook_holder"), count (allMissionObjects "agh_anchor")] }] call skd_fnc_on;
    private _contact = _shot select 1;
    private _onObj = if (isNull _obj) then { isNull (_contact select 4) && { ((_contact select 2) distance _target) < 1 } } else { ((_contact select 4) isEqualTo _obj) || { ((_contact select 2) distance _target) < 0.5 } };
    call (_acc get "takeDown");
    ["server", { { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder"); true }] call skd_fnc_on;
    [_label, _contact select [1, 4], _dec, _left select 0, _left select 1, _onObj]
}];

// (any) Where a ray from _from toward _to first meets _obj, or _to itself when it meets nothing.
_m set ["surface", {
    params ["_from", "_to", "_obj"];
    private _acc = call skd_lib_acceptance_m01;
    private _hit = [_from, _to, _obj] call (_acc get "rayOn");
    if (_hit isEqualTo []) exitWith { _to };
    _hit select 0
}];

// (any) A point of _obj a hook thrown from the way _bearing can touch: horizontal rays toward it
// every 0.1 m across, out to 3 m either side of its position, and every 0.3 m up from _z0 to
// _z1 ASL, on the fire geometry, which a projectile meets, and else on the geometry LOD. Of the
// points met, the one nearest the object's position across, then the lowest. [] when none.
_m set ["aimPoint", {
    params ["_obj", "_bearing", "_z0", "_z1"];
    private _b = [sin _bearing, cos _bearing, 0];
    private _n = [cos _bearing, -(sin _bearing), 0];
    private _c = getPosASL _obj;
    private _best = [];
    {
        private _lod = _x;
        if (_best isEqualTo []) then {
            for "_i" from 0 to 60 do {
                private _side = (ceil (_i / 2)) * 0.1 * ([1, -1] select (_i mod 2 == 0));
                if (_best isEqualTo []) then {
                    for "_z" from _z0 to _z1 step 0.3 do {
                        if (_best isEqualTo []) then {
                            private _from = (_c vectorAdd (_b vectorMultiply 15)) vectorAdd (_n vectorMultiply _side);
                            _from set [2, _z];
                            private _to = (_c vectorAdd (_b vectorMultiply -15)) vectorAdd (_n vectorMultiply _side);
                            _to set [2, _z];
                            private _h = (lineIntersectsSurfaces [_from, _to, objNull, objNull, true, 4, _lod, "NONE"]) select { ((_x select 2) isEqualTo _obj) || { (_x select 3) isEqualTo _obj } };
                            if (_h isNotEqualTo []) then { _best = (_h select 0) select 0 };
                        };
                    };
                };
            };
        };
    } forEach ["FIRE", "GEOM"];
    _best
}];

// (body) For each [class, dirs, object dir, columns, kind, keep] of _targets, in a step of its
// own: the object stands on the open ground at X, Y, and catchRound throws at it; the object goes
// again. The kind of target (ROPE-03) is the class unless given; keep picks the lips held to the
// bar (catchRound). Then the check judges, once every target was thrown at: every target has
// judged throws; of each kind's judged throws at least 95 in 100 caught (US-025 criterion 3,
// ROPE-03's bar, read on the throws of the one run); and no throw that touched an underside or a
// face running on above the catch height caught, as ROPE-03 gives those no edge. Returns [[class, catchRound's result,
// kind], ...].
_m set ["catchTargets", {
    params ["_targets"];
    private _acc = call skd_lib_acceptance_m01;
    ["server", { ["agh_decided"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;
    // The check moves the thrower from block to block by a rock or a building some 70 times, and
    // the engine pushes a unit put against a surface out of it. Hurt so, a unit with ACE's
    // medical falls unconscious and throws no more (r-20261210-070941-8, Land_BluntRock_spike):
    // the thrower takes no damage while the check stages its throws, which hold the hook's
    // decision and not the thrower's health. "cleanup" gives it back.
    ["p1", { player allowDamage false; true }] call skd_fnc_on;
    private _x0 = _acc get "X";
    private _y0 = _acc get "Y";
    private _g = getTerrainHeightASL [_x0, _y0];
    private _all = [];
    {
        _x params ["_class", "_dirs", ["_objDir", 0], ["_sides", [0, 1, -1, 2, -2]], ["_kind", ""], ["_keep", { true }]];
        if (_kind isEqualTo "") then { _kind = _class };
        [format ["%1: throws at its lips", _class], {
            params ["_class", "_dirs", "_objDir", "_x0", "_y0", "_g", "_all", "_sides", "_kind", "_keep"];
            private _acc = call skd_lib_acceptance_m01;
            private _obj = [_class, [_x0, _y0, _g], _objDir] call skd_fnc_create;
            // What harms the target while the check throws at it: each hit, [selection, damage,
            // source, projectile], and whether it was destroyed.
            acc_m01_harm = [];
            _obj addEventHandler ["HandleDamage", { params ["", "_sel", "_dmg", "_src", "_proj"]; if (count acc_m01_harm < 50) then { acc_m01_harm pushBack [_sel, _dmg, typeOf _src, _proj] }; nil }];
            _obj addEventHandler ["Killed", { params ["", "_src", "_inst"]; acc_m01_harm pushBack ["killed", typeOf _src, typeOf _inst] }];
            private _top = _g + 2 * ((((boundingBoxReal _obj) select 1) select 2) max 1) + 1;
            private _r = [_class, _obj, _dirs, _g + 0.3, _top, _sides, _keep] call (_acc get "catchRound");
            if (acc_m01_harm isNotEqualTo [] || { isNull _obj } || { !alive _obj }) then {
                [format ["%1: what harmed it while the check threw at it, and whether it stands", _class], [acc_m01_harm, !isNull _obj && { alive _obj }, if (isNull _obj) then { [] } else { getPosASL _obj }]] call skd_fnc_evidence;
            };
            deleteVehicle _obj;
            _all pushBack [_class, _r, _kind];
            private _missed = (_r select 0) select { !(((_x select 6) select 2) isEqualTo "catch") };
            [format ["%1 (%2): throws made, judged, judged that did not catch, not judged, where ROPE-03 gives no edge", _class, _kind], [_r select 2, count (_r select 0), _missed, _r select 1, _r select 3]] call skd_fnc_evidence;
        }, [_class, _dirs, _objDir, _x0, _y0, _g, _all, _sides, _kind, _keep]] call skd_fnc_step;
    } forEach _targets;
    ["every target has judged throws, each kind catches at the bar, and no wall face catches", {
        params ["_all"];
        private _off = [];
        private _wall = [];
        private _kinds = createHashMap;
        {
            _x params ["_class", "_r", "_kind"];
            _off append (_r select 1);
            _wall append (_r select 3);
            private _k = _kinds getOrDefault [_kind, [0, 0]];
            private _caught = { ((_x select 6) select 2) isEqualTo "catch" } count (_r select 0);
            _kinds set [_kind, [(_k select 0) + _caught, (_k select 1) + count (_r select 0)]];
        } forEach _all;
        // A throw that touches more than 0.6 m from where it was aimed, through a railing's gap or a
        // window, is the check's aim and is not judged; it is listed, and every target must have
        // throws that touched where they were aimed.
        ["throws that touched more than 0.6 m from their aim, and sides where the check finds no lip, not judged", _off] call skd_fnc_evidence;
        private _rates = [];
        { _rates pushBack [_x, _y select 0, _y select 1] } forEach _kinds;
        ["per kind of target: [kind, judged throws caught, judged throws]", _rates] call skd_fnc_evidence;
        [(_all select { ((_x select 1) select 0) isEqualTo [] }) apply { _x select 0 }, "==", [], "every target has throws that touch where they are aimed (the check's aim)"] call skd_fnc_expect;
        [_rates select { ((_x select 1) * 100) < ((_x select 2) * 95) }, "==", [], "of each kind's judged throws at least 95 in 100 catch (US-025 criterion 3, ROPE-03), [kind, caught, judged]"] call skd_fnc_expect;
        [_wall select { ((_x select 6) select 2) isEqualTo "catch" }, "==", [], "no throw that touched an underside, a face running on above the catch height, or just above a top it flies on over, catches (ROPE-03), [target, dir, approach, kind, aimed at, contact, decision, origin, why no edge]"] call skd_fnc_expect;
    }, [_all]] call skd_fnc_step;
    _all
}];

// (body) The last agh_decided the server raised, waiting up to _ceiling s for the one after
// the _seen it had: [unit, itemClass, "catch" | "miss", reason]. Needs agh_decided recorded on
// the server.
_m set ["decided", {
    params ["_seen", ["_ceiling", 8]];
    private _t = ["server", "agh_decided"] call skd_fnc_events;
    if (count _t > _seen) exitWith { (_t select _seen) get "args" };
    ["server", "agh_decided", _ceiling, _seen] call skd_fnc_waitEvent
}];

// (body) Takes down every rope up with the mod's own retrieve: p1, off any rope, stands at the
// rope's bottom, in reach of its line, and retrieves it; the server has it down.
_m set ["takeDown", {
    private _anchors = ["server", { allMissionObjects "agh_anchor" }] call skd_fnc_on;
    // p1 is put at _pos and tries to retrieve once the server has it within 1.5 m of there; the
    // engine may push a unit out of a rock or a wall, so the place is not held to the centimetre.
    private _try = {
        params ["_a", "_pos", "_label"];
        ["p1", { player setPosASL (_this select 0); player setVelocity [0, 0, 0]; true }, [_pos]] call skd_fnc_on;
        private _there = ["server", { ((getPosASL (_this select 1)) distance (_this select 0)) < 1.5 }, format ["the server has p1 %1", _label], 5, [_pos, ["p1"] call skd_fnc_player]] call skd_fnc_tryWaitUntil;
        if (_there) then { ["p1", { [player, _this select 0] call agh_fnc_retrieve; true }, [_a]] call skd_fnc_on };
        _there && { ["server", { isNull (_this select 0) }, format ["the rope is taken down %1", _label], 5, [_a]] call skd_fnc_tryWaitUntil }
    };
    {
        private _a = _x;
        // 1 m out from the rope's bottom, away from the face, within the retrieve reach.
        private _ends = ["server", {
            private _b = (_this select 0) getVariable ["agh_bottomASL", getPosASL (_this select 0)];
            private _f = (_this select 0) getVariable ["agh_facing", getDir (_this select 0)];
            private _o = _b vectorAdd [sin _f, cos _f, 0];
            private _p = getPosASL (_this select 0);
            [[_o select 0, _o select 1, getTerrainHeightASL _o], _p vectorAdd [-0.8 * sin _f, -0.8 * cos _f, 0.05]]
        }, [_a]] call skd_fnc_on;
        // A rope whose bottom p1 cannot stand by, in the air or inside the object, is taken down
        // from the top behind its lip, within the retrieve reach of its anchor.
        if !([_a, _ends select 0, "by the rope's bottom"] call _try) then {
            [_a, _ends select 1, "on the top behind the lip"] call _try;
        };
        ["server", { isNull (_this select 0) }, "the rope is taken down", 5, [_a]] call skd_fnc_waitUntil;
    } forEach _anchors;
    ["server", { allMissionObjects "agh_anchor" }, "==", [], "no rope is up", 5] call skd_fnc_expectOn;
    // Out of the way of the next target and of the check's rays.
    private _acc = call skd_lib_acceptance_m01;
    private _away = [_acc get "X", (_acc get "Y") - 40];
    ["p1", _away + [getTerrainHeightASL _away], 0] call skd_fnc_place;
}];

// (body) Registers the cleanup on a watching player _who that ends what "watchDrawn",
// "watchHolders" and "listen" started there.
_m set ["cleanupWatch", {
    params ["_who"];
    [{
        if (!isNil "acc_m01_drawnEh") then { removeMissionEventHandler ["EachFrame", acc_m01_drawnEh]; acc_m01_drawnEh = nil };
        if (!isNil "acc_m01_holdersEh") then { removeMissionEventHandler ["EachFrame", acc_m01_holdersEh]; acc_m01_holdersEh = nil };
        call ((call skd_lib_acceptance_m01) get "unlisten");
    }, [], _who] call skd_fnc_cleanup;
}];

// (body) Registers the cleanups every check of M01 needs: on p1, every rope up is retrieved by
// the mod's own retrieve and the unit's hooks taken away; on the server, every missed hook left
// on the ground is deleted and the thrown hook's launch speed set back to its default.
_m set ["cleanup", {
    [{
        {
            private _b = _x getVariable ["agh_bottomASL", getPosASL _x];
            player setPosASL [_b select 0, _b select 1, getTerrainHeightASL _b];
            [player, _x] call agh_fnc_retrieve;
        } forEach (allMissionObjects "agh_anchor");
        if (!isNil "acc_m01_firedEh") then { player removeEventHandler ["Fired", acc_m01_firedEh]; acc_m01_firedEh = nil };
        if (!isNil "acc_m01_drawnEh") then { removeMissionEventHandler ["EachFrame", acc_m01_drawnEh]; acc_m01_drawnEh = nil };
        if (!isNil "acc_m01_holdersEh") then { removeMissionEventHandler ["EachFrame", acc_m01_holdersEh]; acc_m01_holdersEh = nil };
        call ((call skd_lib_acceptance_m01) get "unlisten");
        player allowDamage true;
    }, [], "p1"] call skd_fnc_cleanup;
    [{
        call ((call skd_lib_acceptance_m01) get "unlisten");
        { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder");
        // The default of section 1 of spec/04, "Thrown hook launch speed" (M17-019).
        if (agh_throwSpeed != 14) then { ["agh_throwSpeed", 14, 1, "server"] call CBA_settings_fnc_set };
        if (agh_ropeLengthShort != 15) then { ["agh_ropeLengthShort", 15, 1, "server"] call CBA_settings_fnc_set };
    }, [], "server"] call skd_fnc_cleanup;
}];

_m
