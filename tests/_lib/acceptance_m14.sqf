// SPDX-License-Identifier: GPL-2.0-or-later
// The test developer's helpers of M14, compiled on every machine as skd_lib_acceptance_m14.
// `call skd_lib_acceptance_m14` returns a HashMap of code: what the checks by story share
// (tests/acceptance/docs/suite.md). Written from the contract alone: spec/07-tech-stack.md,
// section 6, docs/placed-rope.md, docs/thrown-hook.md, docs/climbing.md and the stories.
// Keys marked (body) run in a check's body; (any) on any machine; (p1) on p1's.

private _m = createHashMap;

// (body) The start of a story: M06's cleanup, which takes every rope, hook and loose rope away on
// the server; the check's handlers of M01 and M17 end; the game's ambient animals off, whose
// wandering stalls a reset; agh_decided recorded on the server; p1 whole, rested and unarmed but
// for what _mags and _weapons name.
_m set ["begin", {
    params [["_mags", []], ["_weapons", []]];
    call ((call skd_lib_acceptance_m06) get "cleanup");
    [{
        { if (!isNil _x) then { player removeEventHandler ["Fired", missionNamespace getVariable _x]; missionNamespace setVariable [_x, nil] } } forEach ["acc_m01_firedEh", "acc_m17_firedEh"];
        { if (!isNil _x) then { removeMissionEventHandler ["EachFrame", missionNamespace getVariable _x]; missionNamespace setVariable [_x, nil] } } forEach ["acc_m17_trackEh", "acc_m14_eachEh"];
        { if (!isNil _x) then { removeMissionEventHandler ["Draw3D", missionNamespace getVariable _x]; missionNamespace setVariable [_x, nil] } } forEach ["acc_m17_drawEh", "acc_m14_drawEh"];
        call ((call skd_lib_acceptance_m01) get "unlisten");
        call ((call skd_lib_acceptance_m02) get "unlisten");
        player allowDamage true;
        player setCaptive false;
    }, [], "p1"] call skd_fnc_cleanup;
    ["server", "agh_decided"] call skd_fnc_record;
    ["p1", {
        params ["_mags", "_weapons"];
        enableEnvironment [false, true];
        removeAllWeapons player;
        { player removeMagazine _x } forEach (magazines player);
        { player removeItem _x } forEach (items player);
        { player addMagazine _x } forEach (_mags select { isClass (configFile >> "CfgMagazines" >> _x) });
        { player addItem _x } forEach (_mags select { !isClass (configFile >> "CfgMagazines" >> _x) });
        { player addWeapon _x } forEach _weapons;
        if (_weapons isNotEqualTo []) then { player selectWeapon (_weapons select 0) };
        call ((call skd_lib_acceptance_m00) get "heal");
        call ((call skd_lib_acceptance_m02) get "rested")
    }, [_mags, _weapons]] call skd_fnc_on;
}];

// (any) What this machine reads of the rope _a: [caught, corners, parts, spare, hangs, holder,
// the holder's part, item].
_m set ["read", {
    params ["_a"];
    ["agh_caught", "agh_corners", "agh_parts", "agh_spare", "agh_rope_hangs", "agh_holder", "agh_holderPart", "agh_item"] apply { _a getVariable [_x, objNull] }
}];

// (any) Whether two readings are the same, every number within 1 cm: a number loses its last digits between machines.
_m set ["alike", {
    params ["_a", "_b"];
    if (_a isEqualType [] && { _b isEqualType [] }) exitWith {
        private _f = (call skd_lib_acceptance_m14) get "alike";
        count _a == count _b && { private _same = true; { if !([_x, _b select _forEachIndex] call _f) exitWith { _same = false } } forEach _a; _same }
    };
    if (_a isEqualType 0 && { _b isEqualType 0 }) exitWith { abs (_a - _b) < 0.01 };
    _a isEqualTo _b
}];

// (body) The ropes up on the server.
_m set ["ropes", { ["server", { (allMissionObjects "agh_anchor") select { !isNil { _x getVariable "agh_parts" } } }] call skd_fnc_on }];

// (body) The rope that comes up besides those in _before, laid, within _ceiling s, and drawn on p1's
// machine. Returns its anchor, or objNull with _must false and none.
_m set ["newRope", {
    params ["_before", ["_ceiling", 15], ["_must", true]];
    private _code = { ((allMissionObjects "agh_anchor") - (_this select 0)) findIf { !isNil { _x getVariable "agh_parts" } } >= 0 };
    if !(["server", _code, "a new rope is laid", _ceiling, [_before]] call skd_fnc_tryWaitUntil) exitWith {
        if (_must) then { [false, "==", true, format ["a rope is up within %1 s", _ceiling]] call skd_fnc_expect };
        objNull
    };
    private _a = ((call ((call skd_lib_acceptance_m14) get "ropes")) - _before) select 0;
    ["p1", { ((_this select 0) getVariable ["agh_ropeDrawn", []]) isNotEqualTo [] }, "p1 draws the rope", 15, [_a]] call skd_fnc_waitUntil;
    ["the rope: [caught, corners, parts, spare, hangs, holder, part, item]", ["server", { _this call ((call skd_lib_acceptance_m14) get "read") }, [_a]] call skd_fnc_on] call skd_fnc_evidence;
    _a
}];

// (body) p1 at _pos ASL facing _dir places the hook _item from the scroll menu, a hidden class of 0.1.0 as well,
// and it leaves the inventory. Returns the anchor.
_m set ["place", {
    params ["_pos", "_dir", ["_item", "agh_hook_long"]];
    private _before = ["server", { allMissionObjects "agh_anchor" }] call skd_fnc_on;
    ["p1", {
        params ["_i"];
        if !(_i in (magazines player + items player)) then { if (isClass (configFile >> "CfgMagazines" >> _i)) then { player addMagazine _i } else { player addItem _i } };
        _i in (magazines player + items player)
    }, "==", true, format ["p1 carries %1", _item], 5, [_item]] call skd_fnc_expectOn;
    private _count = { params ["_i"]; { _x isEqualTo _i } count (magazines player + items player) };
    private _n = ["p1", _count, [_item]] call skd_fnc_on;
    ["p1", _pos, _dir] call skd_fnc_place;
    ["p1", ["p1"] call skd_fnc_player, ["Place hook (30 m)", "Place hook (15 m)"] select ("short" in _item), 10] call skd_fnc_useAction;
    private _a = [_before] call ((call skd_lib_acceptance_m14) get "newRope");
    ["p1", _count, "==", _n - 1, format ["%1 leaves p1's inventory", _item], 5, [_item]] call skd_fnc_expectOn;
    _a
}];

// (body) p1 holds the rope key _key until its climb state is one of _states, and lets the key go.
// Returns the climb state then.
_m set ["until", {
    params ["_key", "_states", ["_ceiling", 60]];
    ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) in (_this select 0) }, format ["%1 held brings p1 to one of %2", _key, _states], _ceiling, [_states]] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }] call skd_fnc_on
}];

// (body) p1 is off the rope _a and on its feet at _z ASL, within 0.3 m, and the rope is up, free and
// lies as _was, its "read" from before p1 got on.
_m set ["offOnto", {
    params ["_a", "_z", "_was", "_what"];
    private _ok = ["p1", {
        (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" && { isNull (player getVariable ["agh_onRope", objNull]) } && { isNull objectParent player } && { abs (((getPosASL player) select 2) - (_this select 0)) < 0.3 } && { vectorMagnitude velocity player < 0.3 } && { isTouchingGround player }
    }, format ["p1 is on its feet, off the rope (%1)", _what], 12, [_z]] call skd_fnc_tryWaitUntil;
    private _now = ["p1", { [player getVariable ["agh_climbState", "OFF"], getPosASL player, stance player, animationState player, damage player] }] call skd_fnc_on;
    [format ["%1: [climb state, feet, stance, state, damage], the height asked for", _what], [_now, _z]] call skd_fnc_evidence;
    [_ok, "==", true, format ["p1 is on its feet there, off the rope (%1)", _what]] call skd_fnc_expect;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "==", true, format ["the rope is free (%1)", _what], 5, [_a]] call skd_fnc_expectOn;
    ["server", { ((_this select 0) call ((call skd_lib_acceptance_m14) get "read")) select [0, 5] }, "==", _was select [0, 5], format ["the rope lies as it lay (%1)", _what], 5, [[_a]]] call skd_fnc_expectOn;
    _now
}];

// (body) p1 gets on the rope _a with the scroll menu from _pos ASL facing _dir, and the server has it on
// the part _part (-1 for any). Returns its climb state.
_m set ["getOn", {
    params ["_a", "_pos", "_dir", ["_part", -1]];
    [_pos, _dir] call ((call skd_lib_acceptance_m02) get "getOnAt");
    private _r = ["server", { [(_this select 0) getVariable ["agh_holder", objNull], (_this select 0) getVariable ["agh_holderPart", -1]] }, [_a]] call skd_fnc_on;
    [_r select 0, "==", ["p1"] call skd_fnc_player, "the server has p1 on this rope"] call skd_fnc_expect;
    if (_part >= 0) then { [_r select 1, "==", _part, format ["p1 is on part %1 of the rope, the one it faces", _part]] call skd_fnc_expect };
    ["p1", { player getVariable ["agh_climbState", "OFF"] }] call skd_fnc_on
}];

// (server) How many points of the rope _a, as the server poses it, lie more than 0.1 m inside one of _boxes,
// each [least x, most x, least y, most y, least z, most z] ASL, and how many lie within 50 m of the map's
// origin.
_m set ["inside", {
    params ["_a", "_boxes"];
    private _in = 0;
    private _origin = 0;
    {
        _x params ["_px", "_py", "_pz"];
        if (_px < 50 && { _py < 50 }) then { _origin = _origin + 1 };
        if ((_boxes findIf { _px > (_x select 0) + 0.1 && { _px < (_x select 1) - 0.1 } && { _py > (_x select 2) + 0.1 } && { _py < (_x select 3) - 0.1 } && { _pz > (_x select 4) + 0.1 } && { _pz < (_x select 5) - 0.1 } }) >= 0) then { _in = _in + 1 };
    } forEach ([_a] call agh_fnc_ropePose);
    [_in, _origin]
}];

// (body) `[x, y, z] call`: a VR block, 10.5 m across and 9 m high, its foot there ASL, on p1's machine too.
// Returns its box as "inside" takes it.
_m set ["block", {
    params ["_px", "_py", "_pz"];
    ["Land_VR_Block_04_F", [_px, _py, _pz]] call ((call skd_lib_acceptance_m02) get "make");
    [_px - 5.25, _px + 5.25, _py - 5.25, _py + 5.25, _pz, _pz + 9]
}];

// (body) Every rope and hook gone from the server, for the next throw of the same check.
_m set ["clean", {
    ["server", { call ((call skd_lib_acceptance_m06) get "clear"); { deleteVehicle _x } forEach (allMissionObjects "agh_hook_falling"); true }] call skd_fnc_on;
    ["server", { (allMissionObjects "agh_anchor") isEqualTo [] }, "no rope is up", 10] call skd_fnc_waitUntil;
}];

// (body) p1 throws the hook _item at _target ("throw" of M01) and the server decides it. Returns [the shot,
// the decision [unit, item, "catch" | "rest" | "miss", reason]], the decision "undecided" when none comes
// within 25 s, a fall of 10 s among them (THR-03).
_m set ["thrown", {
    params ["_item", "_target"];
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    ["server", { ["agh_decided"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;
    private _shot = ["p1", _item, _target] call ((call skd_lib_acceptance_m01) get "throw");
    private _got = ["server", { (["agh_decided"] call ((call skd_lib_acceptance_m01) get "heard")) isNotEqualTo [] }, "the server decides the hook", 25] call skd_fnc_tryWaitUntil;
    [_shot, if (_got) then { [_seen] call ((call skd_lib_acceptance_m01) get "decided") } else { [objNull, _item, "undecided", ""] }]
}];

// (p1) Starts keeping, over every frame drawn, the farthest north a drawn joint of _unit's hands, feet, head,
// pelvis and chest came, in acc_m14_joints: [y ASL, joint, frames]. For a face that p1 hangs south of.
_m set ["joints", {
    params ["_unit"];
    acc_m14_joints = [-1e9, "", 0];
    acc_m14_jointsUnit = _unit;
    if (!isNil "acc_m14_drawEh") then { removeMissionEventHandler ["Draw3D", acc_m14_drawEh] };
    acc_m14_drawEh = addMissionEventHandler ["Draw3D", {
        {
            private _y = (acc_m14_jointsUnit modelToWorldVisualWorld (acc_m14_jointsUnit selectionPosition _x)) select 1;
            if (_y > acc_m14_joints select 0) then { acc_m14_joints set [0, _y]; acc_m14_joints set [1, _x] };
        } forEach ["lefthand", "righthand", "leftfoot", "rightfoot", "head", "pelvis", "spine3"];
        acc_m14_joints set [2, (acc_m14_joints select 2) + 1];
    }];
    true
}];

// (body) Ends "joints": no drawn joint came through the face whose plane is y = _fy.
_m set ["jointsOut", {
    params ["_fy", "_what"];
    private _r = ["p1", { removeMissionEventHandler ["Draw3D", acc_m14_drawEh]; acc_m14_drawEh = nil; acc_m14_joints }] call skd_fnc_on;
    [format ["%1: the farthest in a drawn joint came, [m in the wall, joint, frames]", _what], [(_r select 0) - _fy, _r select 1, _r select 2]] call skd_fnc_evidence;
    [_r select 2, ">", 50, "the frames were read"] call skd_fnc_expect;
    [(_r select 0) - _fy, "<=", 0, format ["%1: no hand, foot or body goes into the wall", _what]] call skd_fnc_expect;
}];

// (p1) Starts counting the drawn frames in which a boot of p1's is 1.5 cm or more inside the face y = _fy of M00's
// blocks, in acc_m14_boots: [frames, frames with a boot in, frames in which the same rays 0.2 m out meet p1's body].
// Rays along the face against p1's fire geometry, which moves with the drawn limbs, the blocks ignored: a joint
// lies inside the boot and does not show where the boot ends.
_m set ["boots", {
    params ["_fy"];
    acc_m14_wall = [];
    { { acc_m14_wall pushBackUnique (_x select 2) } forEach (lineIntersectsSurfaces [[100.4, _fy - 1.25, _x], [100.4, _fy + 1.25, _x], player, objNull, true, 1, "GEOM", "VIEW"]) } forEach [((getPosASL player) select 2) + 0.5, (getTerrainHeightASL [100, _fy]) + 2];
    acc_m14_wall params [["_w1", objNull], ["_w2", objNull]];
    acc_m14_boots = [0, 0, 0];
    acc_m14_eachArgs = [_fy, _w1, _w2];
    if (!isNil "acc_m14_eachEh") then { removeMissionEventHandler ["EachFrame", acc_m14_eachEh] };
    acc_m14_eachEh = addMissionEventHandler ["EachFrame", {
        acc_m14_eachArgs params ["_fy", "_w1", "_w2"];
        private _j = ["leftfoot", "rightfoot", "lefttoebase", "righttoebase"] apply { player modelToWorldVisualWorld (player selectionPosition _x) };
        private _x0 = selectMin (_j apply { _x select 0 }) - 0.4;
        private _x1 = selectMax (_j apply { _x select 0 }) + 0.4;
        private _z0 = selectMin (_j apply { _x select 2 }) - 0.12;
        private _z1 = selectMax (_j apply { _x select 2 }) + 0.12;
        acc_m14_boots set [0, (acc_m14_boots select 0) + 1];
        {
            private _y = _fy + (_x select 0);
            private _hit = false;
            for "_z" from _z0 to _z1 step 0.03 do {
                if (((lineIntersectsSurfaces [[_x0, _y, _z], [_x1, _y, _z], _w1, _w2, true, 5, "FIRE", "GEOM"]) findIf { (_x select 2) isEqualTo player }) >= 0) exitWith { _hit = true };
            };
            if (_hit) then { acc_m14_boots set [_x select 1, (acc_m14_boots select (_x select 1)) + 1] };
        } forEach [[0.015, 1], [-0.2, 2]];
    }];
    true
}];
// (body) Ends "boots" and holds that no boot went into the wall.
_m set ["bootsOut", {
    params ["_what"];
    private _r = ["p1", { removeMissionEventHandler ["EachFrame", acc_m14_eachEh]; acc_m14_eachEh = nil; acc_m14_boots }] call skd_fnc_on;
    [format ["%1: [frames, frames with a boot in the wall, frames the rays met p1 0.2 m out]", _what], _r] call skd_fnc_evidence;
    [_r select 2, ">", 30, "the rays meet p1's body at the wall"] call skd_fnc_expect;
    [_r select 1, "==", 0, format ["%1: no boot goes into the wall", _what]] call skd_fnc_expect;
}];

// (body) p1's frame log since tick _t has no frame off the rope.
_m set ["stayedOn", {
    params ["_t", "_what"];
    ["p1", { count (([_this select 0] call ((call skd_lib_acceptance_m02) get "since")) select { !(_x select 5) }) }, "==", 0, format ["%1: p1 stays on the rope", _what], 1, [_t]] call skd_fnc_expectOn;
}];

// (body) p1 comes to rest on the rope.
_m set ["rest", { ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 25] call skd_fnc_waitUntil }];

// (body) p1 climbs over with the climb over key.
_m set ["over", { ["p1", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey }];

_m
