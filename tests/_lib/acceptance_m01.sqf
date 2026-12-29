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
// aim (tests/acceptance/docs/m01-suite.md, "Aiming"). A target with a fourth value, true, is
// lobbed at: the high arc through it, which comes down steeply behind a parapet. With a number for _target the throw goes at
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
                private _d = (acc_m01_target select [0, 3]) vectorDiff _p0;
                private _dx = sqrt (((_d select 0) ^ 2) + ((_d select 1) ^ 2));
                private _dz = _d select 2;
                private _disc = (_v ^ 4) - _g * (_g * (_dx ^ 2) + 2 * _dz * (_v ^ 2));
                private _th = atan (((_v ^ 2) + ([-1, 1] select (acc_m01_target param [3, false])) * sqrt (_disc max 0)) / (_g * (_dx max 0.01)));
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

_m
