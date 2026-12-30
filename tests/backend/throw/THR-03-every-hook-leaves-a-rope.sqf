// @check THR-03 Every hook thrown or fired leaves a rope, from the edge it holds on or from where it lies still, with one cling where it touched, and a forged landing leaves none
// @tags backend backend-m14 backend-throw THR-03 ROPE-11 FB-01 ROPE-05 RET-01 CFG-03 ROPE-07 THR-02 GUN-04 GL-01 GL-02 FB-02 SIG-01 AUTH-03 US-001 US-017 US-025 US-061 ROPE-03 PERF-06
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-two-cba
// @timeout 900

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Step 2 of M14's build (plan/milestones/m14.md), the landing from a real throw or shot to the
// rope. No other test covers it: SPK-07's checks hand computed landings to the server and read the trace, and
// US-061-forged-landing-reports reads which reports answer a throw. It holds the outcome
// and the one cling of each landing, the hook that falls past what holds none and lies on the ground, a hook that never
// lies still, the check of the claimed flight against what a modified client sends and against hooks really thrown and
// fired, and what making the hook that falls costs apart from the trace. Of each rope it holds the state a check may read
// (spec/07-tech-stack.md, section 6.4), that p1 draws it as the server poses it, that p1 shows one rope and one hook in
// every frame from the throw on (ROPE-11), and that a lying hook's rope is counted, retrieved from its hook and its coil
// and, when its anchor is deleted, leaves its hook where it lay. With a second player in the game, p2 stands by: it shows one
// rope and one hook in every frame too, draws each rope as the server poses it, and takes p1's rope back from its middle.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call skd_lib_backend_gun;
call skd_lib_backend_lay;
call (bk_rope get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
private _others = (call (bk_rope get "players")) - ["p1"];
{ [_x, [1012, 1033, getTerrainHeightASL [1012, 1033]], 270] call skd_fnc_place } forEach _others;
{ ["server", _x] call skd_fnc_record } forEach ["agh_decided", "agh_soundPlayed", "agh_ropeLaid"];
// Every hook the server lets fall, as it is made: [hook, where, its class].
bk_fell = [];
bk_fellEh = ["agh_rope_missed", { params ["_h"]; bk_fell pushBack [_h, getPosASL _h, typeOf _h] }] call CBA_fnc_addEventHandler;
[{
    agh_lay_log = nil;
    ["agh_rope_missed", bk_fellEh] call CBA_fnc_removeEventHandler;
    call (bk_lay get "clear");
    { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder");
}, [], "server"] call skd_fnc_cleanup;

private _s = call (bk_throw get "stack");
private _ground = _s get "ground";
private _topZ = _s get "topZ";
private _southY = _s get "southY";
agh_lay_log = [];

// [name, code, args, machine code answers] call _landed: runs the throw or shot on p1 and waits for its rope. Returns
// [what the code gave, decided, laid, clings, hooks that fell, the anchor's state].
private _landed = {
    params ["_name", "_code", "_args"];
    private _n = ["agh_decided", "agh_soundPlayed", "agh_ropeLaid"] apply { count (["server", _x] call skd_fnc_events) };
    private _f = count bk_fell;
    { [_x, { [_this select 0] call (call skd_lib_backend_lay get "seenStart"); true }, [_x != "p1"]] call skd_fnc_on } forEach (["p1"] + _others);
    private _t = createHashMapFromArray (["p1", _code, _args, 40] call skd_fnc_on);
    private _laid = ["server", "agh_ropeLaid", 25, _n select 2] call skd_fnc_waitEvent;
    bk_a = _laid select 0;
    ["p1", { !isNil { (_this select 0) getVariable "agh_ropeDrawn" } && { count agh_loose == 0 } }, _name + ": p1 shows the rope and nothing of the hook in flight", 5, [bk_a]] call skd_fnc_waitUntil;
    private _seen = ["p1", { call (call skd_lib_backend_lay get "seenStop") }] call skd_fnc_on;
    [_name + ": loose ropes, laid ropes and hooks p1 shows, and for how many frames", _seen] call skd_fnc_evidence;
    [_seen select { ((_x select 0) select 0) + ((_x select 0) select 1) != 1 }, "==", [], _name + ": one rope in every frame, loose or laid"] call skd_fnc_expect;
    [_seen select { ((_x select 0) select 2) != 1 }, "==", [], _name + ": one hook in every frame"] call skd_fnc_expect;
    {
        [_x, { !isNil { (_this select 0) getVariable "agh_ropeDrawn" } && { count agh_loose == 0 } }, format ["%1: %2 shows the rope and nothing of the hook in flight", _name, _x], 5, [bk_a]] call skd_fnc_waitUntil;
        private _far = [_x, { call (call skd_lib_backend_lay get "seenStop") }] call skd_fnc_on;
        [format ["%1: loose ropes, laid ropes and hooks %2 shows, and for how many frames", _name, _x], _far] call skd_fnc_evidence;
        [_far isNotEqualTo [] && { (_far findIf { ((_x select 0) select 0) + ((_x select 0) select 1) != 1 || { ((_x select 0) select 2) != 1 } }) < 0 }, "==", true, format ["%1: %2 sees one rope and one hook in every frame", _name, _x]] call skd_fnc_expect;
    } forEach _others;
    private _new = { params ["_ev", "_from"]; ((["server", _ev] call skd_fnc_events) select [_from]) apply { _x get "args" } };
    [_t, ["agh_decided", _n select 0] call _new, _laid, ["agh_soundPlayed", _n select 1] call _new, bk_fell select [_f],
        ["agh_corners", "agh_spare", "agh_parts", "agh_caught"] apply { bk_a getVariable _x }]
};
private _throw = {
    params ["_name", "_mag", "_stand", "_dir", "_target", "_angle"];
    [_stand, _dir] call (bk_throw get "stand");
    [_name, { _this call (call skd_lib_backend_throw get "throw") }, [_p1, _mag, _target, _angle]] call _landed
};
// [name, item, landing, "catch" or "rest"] call _judge: what holds of every landing.
private _judge = {
    params ["_name", "_item", "_r", "_want"];
    _r params ["_t", "_dec", "_laid", "_snd", "_fell", "_rope"];
    private _touched = (_t getOrDefault ["report", []]) param [3, (_t getOrDefault ["hit", []]) param [0, []]];
    [_name + ": touched, fell from, rope's corners, length left over, s from lying still", [_touched, _fell apply { _x select 1 }, _rope select 0, _rope select 1, _laid select 1]] call skd_fnc_evidence;
    [_dec, "==", [[_p1, _item, _want, ""]], _name + ": decided once, " + _want] call skd_fnc_expect;
    [_rope select 3, "==", _want == "catch", _name + ": the rope's own mark of a catch"] call skd_fnc_expect;
    [_snd apply { _x select 0 }, "==", ["agh_snd_cling"], _name + ": one cling and no other sound"] call skd_fnc_expect;
    if (_touched isNotEqualTo []) then { [((_snd select 0) select 1) distance _touched, "<", 0.1, _name + ": the cling plays where the hook touched"] call skd_fnc_expect };
    [_fell apply { _x select 2 }, "==", _fell apply { "agh_hook_falling" }, _name + ": the falling hook is no ground holder to take from"] call skd_fnc_expect;
    ["server", { (_this findIf { !isNull (_x select 0) }) < 0 }, _name + ": the falling hook goes", 5, _fell] call skd_fnc_waitUntil;
    private _c = _rope select 0;
    [["agh_holder", "agh_holderPart", "agh_length", "agh_item", "agh_source"] apply { bk_a getVariable _x }, "==",
        [objNull, -1, createHashMapFromArray [["agh_hook_short", 15], ["agh_hook_long", 30], ["agh_gunhook_long", 100], ["agh_40mm", 100]] get _item, _item, ["thrown", "gun", "40mm"] select ((["agh_gunhook_long", "agh_40mm"] find _item) + 1)], _name + ": holder, its part, length, item and source"] call skd_fnc_expect;
    [bk_a getVariable "agh_bottomASL", "==", _c select -1, _name + ": the bottom is the rope's last corner"] call skd_fnc_expect;
    [(getPosASL bk_a) distance (_c select 0), "<", 0.05, _name + ": the anchor is at the hook"] call skd_fnc_expect;
    [(_rope select 2) findIf { _x params ["_top", "_bottom", "_out"]; (_top select 2) - (_bottom select 2) < 1.4 || { !(_out isEqualType 0) } }, "==", -1, _name + ": each part has a top over its bottom and a facing"] call skd_fnc_expect;
    [bk_a, ["p1"] + _others] call (bk_rope get "expectDrawn");
    // The hook at the end the rope leaves, the rope tied at its eye.
    ["p1", {
        params ["_a"];
        private _hook = (agh_rope_drawn get (netId _a)) get "hook";
        [(_hook modelToWorldVisualWorld [0, 0, 0]) distance ((_a getVariable "agh_ropeDrawn") select 0), (vectorUp _hook) select 2]
    }, [bk_a]] call skd_fnc_on params ["_eye", "_up"];
    [_eye, "<", 0.35, _name + ": the rope leaves the hook at its eye"] call skd_fnc_expect;
    if (_want == "catch") then { [_up, "<", -0.9, _name + ": its shank hangs down the face"] call skd_fnc_expect } else { [abs _up, "<", 0.5, _name + ": it lies along the ground"] call skd_fnc_expect };
    _rope select 0
};

// A 40mm grapple round loaded and fired from the MX 3GL, on p1.
private _fire40 = {
    params ["_u", "_target"];
    private _mx = ["arifle_MX_GL_F", "GL_3GL_F", "Single"];
    [_u, _mx select 0, _mx select 1] call (call skd_lib_backend_gun get "armLauncher");
    [_u, _target, _mx] call (call skd_lib_backend_gun get "fire")
};

["a hook onto a top and one below a lip hold on the edge", {
    {
        _x params ["_name", "_target", "_angle", "_lip"];
        private _r = [_name, "agh_hook_short", [1000, 1030, _ground], 0, _target, _angle] call _throw;
        private _c = [_name, "agh_hook_short", _r, "catch"] call _judge;
        [(_c select 0) distance _lip, "<", 0.5, _name + ": the rope starts at the lip"] call skd_fnc_expect;
        [count (_r select 4), "==", 0, _name + ": no hook falls"] call skd_fnc_expect;
    } forEach [
        ["on the top", [998, _southY + 1, _topZ], 45, [998, _southY, _topZ]],
        ["on the face", [1001, _southY - 0.05, _topZ - 0.3], 0, [1001, _southY, _topZ]]
    ];
}] call skd_fnc_step;

["a hook with no edge near falls and its rope is laid from where it lies, thrown and fired", {
    private _r = ["bare face", "agh_hook_long", [1000, 1030, _ground], 0, [1000, _southY, _ground + 2.6], 45] call _throw;
    private _c = ["bare face", "agh_hook_long", _r, "rest"] call _judge;
    [count (_r select 4), "==", 1, "bare face: one hook falls"] call skd_fnc_expect;
    [abs (((_c select 0) select 2) - _ground), "<", 0.3, "bare face: the rope starts on the ground"] call skd_fnc_expect;
    _r = ["open ground", "agh_hook_short", [1000, 1030, _ground], 180, [1000, 1021, _ground], 45] call _throw;
    _c = ["open ground", "agh_hook_short", _r, "rest"] call _judge;
    // The rope runs back toward the thrower.
    [((_c select -1) select 1) > ((_c select 0) select 1), "==", true, "open ground: the rope runs back toward the thrower"] call skd_fnc_expect;
    [[1000, 1030, _ground], 0] call (bk_throw get "stand");
    // The gun's hidden round of release 0.1.0 is the gun's round (spec/07-tech-stack.md, section 6.1).
    ["p1", { [_this select 0, "agh_gunhook_short"] call (call skd_lib_backend_gun get "arm") }, [_p1]] call skd_fnc_on;
    _r = ["shot at the bare face", { _this call (call skd_lib_backend_gun get "fire") }, [_p1, [1000, _southY, _ground + 2.6]]] call _landed;
    _c = ["shot at the bare face", "agh_gunhook_long", _r, "rest"] call _judge;
    [abs (((_c select 0) select 2) - _ground), "<", 0.3, "shot at the bare face: the rope starts on the ground"] call skd_fnc_expect;
    // The seam between the stack's two containers, 2.6 m up: a hook in it falls in front of them and not inside one.
    [((_c select 0) select 1) < _southY, "==", true, "shot at the seam: the rope starts in front of the face"] call skd_fnc_expect;
    // The 40mm round takes the same way from its contact on (GL-02).
    [[1000, 1030, _ground], 0] call (bk_throw get "stand");
    _r = ["40mm round at the lip", _fire40, [_p1, [1001, _southY - 0.05, _topZ - 0.3]]] call _landed;
    _c = ["40mm round at the lip", "agh_40mm", _r, "catch"] call _judge;
    [(_c select 0) distance [1001, _southY, _topZ], "<", 0.5, "40mm round at the lip: the rope starts at the lip"] call skd_fnc_expect;
    _r = ["40mm round at the bare face", _fire40, [_p1, [1000, _southY, _ground + 2.6]]] call _landed;
    ["40mm round at the bare face", "agh_40mm", _r, "rest"] call _judge;
}] call skd_fnc_step;

["a lying hook's rope is counted, retrieved from its hook and from its coil, and broken leaves its hook where it lay", {
    call (bk_lay get "clear");
    ["server", { agh_ropeCount == 0 }, "no rope is counted", 5] call skd_fnc_waitUntil;
    {
        private _where = _x;
        private _r = ["to retrieve " + _where, "agh_hook_long", [1000, 1030, _ground], 180, [1000, 1021, _ground], 45] call _throw;
        [agh_ropeCount, "==", 1, "the rope counts"] call skd_fnc_expect;
        private _c = (_r select 5) select 0;
        if (_where == "broken") then {
            deleteVehicle bk_a;
            ["server", { agh_ropeCount == 0 && { count (allMissionObjects "agh_hook_holder") == 1 } }, "broken, the rope is off the count and its hook is one to take", 5] call skd_fnc_waitUntil;
            private _h = (allMissionObjects "agh_hook_holder") select 0;
            [magazineCargo _h, "==", ["agh_hook_long"], "it is the hook thrown"] call skd_fnc_expect;
            [_h distance ASLToAGL (_c select 0), "<", 1, "where the rope's hook lay"] call skd_fnc_expect;
            deleteVehicle _h;
        } else {
            private _pos = switch (_where) do {
                case "its hook": { (_c select 0) vectorAdd [0, -1.5, 0] };
                case "its coil": { (_c select -1) vectorAdd [0, 2.2, 0] };
                default { (((_c select 0) vectorAdd (_c select -1)) vectorMultiply 0.5) vectorAdd [1.5, 0, 0] };
            };
            private _who = ["p1", _others param [0, "p1"]] select (_where == "its middle");
            [_who, { player removeMagazines "agh_hook_long"; if (backpack player isEqualTo "") then { player addBackpack "B_AssaultPack_rgr" } }] call skd_fnc_on;
            [_who, _pos, 0] call skd_fnc_place;
            [_where + ": m from the middle's player to the rope's two ends", [_pos distance (_c select 0), _pos distance (_c select -1)]] call skd_fnc_evidence;
            [_who, bk_a] call (bk_rope get "retrieve");
        };
        { [_x, { count agh_rope_drawn == 0 && { isNull ((agh_rope_list - [objNull]) param [0, objNull]) } }, _x + " draws and lists it no more", 5] call skd_fnc_waitUntil } forEach (["p1"] + _others);
    } forEach ["its hook", "its coil", "its middle", "broken"];
    { [_x, [1012, 1033, _ground], 270] call skd_fnc_place } forEach _others;
}] call skd_fnc_step;

["a hook that hits a vehicle, a person, a fence, a tree or a bush goes on to the ground", {
    private _z = _ground;
    private _truck = ["B_Truck_01_transport_F", [1040, 1030, _z], 90] call skd_fnc_create;
    private _car = ["B_MRAP_01_F", [1060, 1030, _z], 90] call skd_fnc_create;
    private _fence = ["Land_New_WiredFence_5m_F", [1080, 1030, _z], 0] call skd_fnc_create;
    private _man = (createGroup [west, true]) createUnit ["B_Soldier_F", ASLToAGL [1100, 1030, _z], [], 0, "CAN_COLLIDE"];
    _man disableAI "ALL";
    _man allowDamage false;
    private _tree = createSimpleObject ["a3\plants_f\tree\t_ficusb1s_f.p3d", [1120, 1030, _z]];
    private _bush = createSimpleObject ["a3\plants_f\bush\b_ficusc1s_f.p3d", [1140, 1030, _z]];
    private _all = [_truck, _car, _fence, _man, _tree, _bush];
    bk_things = _all;
    [{ { deleteVehicle _x } forEach bk_things }, [], "server"] call skd_fnc_cleanup;
    ["p1", { (_this findIf { isNull _x || { ((getPosASL _x) distance2D [1090, 1030]) > 60 } }) < 0 }, "p1 has them all", 30, _all] call skd_fnc_waitUntil;
    // The hook flies through the wire of the fence: it is thrown at a post.
    private _post = [];
    for "_i" from -26 to 26 do {
        private _at = [1080 + _i / 10, 1030, _z + 1.2];
        private _hit = lineIntersectsSurfaces [_at vectorAdd [0, -2, 0], _at vectorAdd [0, 2, 0], objNull, objNull, true, 1, "FIRE", "NONE"];
        if (_hit isNotEqualTo [] && { ((_hit select 0) select 2) isEqualTo _fence }) then { _post pushBack (_i / 10) };
    };
    ["where along the fence something stops a hook, m from its middle", _post] call skd_fnc_evidence;
    [count _post, ">", 0, "the fence has something a hook hits"] call skd_fnc_expect;
    ["server", { vectorMagnitude velocity (_this select 0) < 0.05 && { vectorMagnitude velocity (_this select 1) < 0.05 } }, "the vehicles stand still", 20, [_truck, _car]] call skd_fnc_waitUntil;
    {
        _x params ["_name", "_o", "_up", "_angle"];
        (getPosASL _o) params ["_x0", "_y0"];
        if (_o isEqualTo _fence) then { _x0 = _x0 + (_post select 0) };
        private _r = [_name, "agh_hook_long", [_x0, _y0 - 9, _z], 0, [_x0, _y0, _z + _up], _angle] call _throw;
        private _touched = ((_r select 0) get "report") param [5, objNull];
        [_name + ": what the hook touched first", [str _touched, _touched isEqualTo _o]] call skd_fnc_evidence;
        [(((_r select 0) get "report") select 3) select 2, ">", _z + 0.3, _name + ": the hook hits it and not the ground"] call skd_fnc_expect;
        private _c = [_name, "agh_hook_long", _r, "rest"] call _judge;
        [(_c select 0) select 2, "~=", [_z, 0.3], _name + ": the rope starts on the ground"] call skd_fnc_expect;
        [_c findIf { (_x select 2) > _z + 0.3 }, "==", -1, _name + ": no part of the rope lies on it"] call skd_fnc_expect;
    } forEach [
        ["the truck's top", _truck, 3.2, 60], ["the car's roof", _car, 2.2, 60], ["the car's side", _car, 1, 20],
        ["the fence", _fence, 1.2, 20], ["the soldier", _man, 1.2, 20], ["the tree's trunk", _tree, 1.5, 20], ["the bush", _bush, 0.6, 20]
    ];
}] call skd_fnc_step;

["a hook that never lies still leaves its rope after the wait", {
    private _eh = addMissionEventHandler ["EachFrame", {
        { if (!isNull (_x select 0)) then { (_x select 0) setPosASL ((getPosASL (_x select 0)) vectorAdd [[0.05, -0.05] select (diag_frameNo mod 2), 0, 0]) } } forEach bk_fell;
    }];
    private _t0 = time;
    private _r = ["kept moving", "agh_hook_short", [1000, 1030, _ground], 180, [1000, 1021, _ground], 45] call _throw;
    removeMissionEventHandler ["EachFrame", _eh];
    ["kept moving", "agh_hook_short", _r, "rest"] call _judge;
    ["s from the throw until its rope", time - _t0] call skd_fnc_evidence;
    [time - _t0, ">", 10, "the server waited for it to lie still"] call skd_fnc_expect;
}] call skd_fnc_step;

["a landing the hook could not have flown to leaves no rope and is a miss, and one that gives no arrival is dropped", {
    [[1000, 1030, _ground], 225] call (bk_throw get "stand");
    private _hand = [1000, 1030, _ground + 1.5];
    {
        _x params ["_name", "_touched", "_shift", "_arrival"];
        private _o = [{ createHashMapFromArray (["p1", { _this call (call skd_lib_backend_throw get "throw") }, _this, 30] call skd_fnc_on) },
            [_p1, "agh_hook_short", [], 45, ["agh_hook_short", _touched, _shift, _arrival]]] call (bk_throw get "outcome");
        _o params ["", "_dec", "_anchors", "_holders", "_snd"];
        [_dec, "==", [[_p1, "agh_hook_short", "miss", "outOfReach"]], _name + ": a miss, out of reach"] call skd_fnc_expect;
        [count _anchors, "==", 0, _name + ": no rope"] call skd_fnc_expect;
        [_holders apply { magazineCargo _x }, "==", [["agh_hook_short"]], _name + ": the missed hook holds the hook thrown"] call skd_fnc_expect;
        [_snd apply { _x select 0 }, "==", ["agh_snd_cling"], _name + ": one cling"] call skd_fnc_expect;
        { deleteVehicle _x } forEach _holders;
    } forEach [
        ["60 m off, faster than a throw", _hand vectorAdd [0, -60, -1.5], [0, 0, 0], [0, -25, -12.4]],
        ["on the lip, come in from behind it", [998, _southY + 0.5, _topZ], [0, 0, 0], [0, -8, -6]],
        ["an origin 6 m off", [1006, _southY + 0.5, _topZ], [6, 0, 0], [0, 6, -6]]
    ];
    // A 40mm round is judged by its own speed: the landing of a shot from the gun is no landing of the round's (AUTH-03).
    private _o = [{ ["p1", {
        params ["_u", "_touched"];
        bk_forge = [_u, "FiredMan", {
            params ["_u", "", "", "", "_ammo", "", "_p"];
            if (_ammo != "agh_ammo_40mm") exitWith {};
            _u removeEventHandler ["FiredMan", _thisID];
            [_u, "agh_40mm", getPosASL _p, _thisArgs, [0, 0, 1], objNull, [0, -22, -22.4]] remoteExecCall ["agh_fnc_srvLanding", 2];
        }, _touched] call CBA_fnc_addBISEventHandler;
        private _mx = ["arifle_MX_GL_F", "GL_3GL_F", "Single"];
        [_u, _mx select 0, _mx select 1] call (call skd_lib_backend_gun get "armLauncher");
        [_u, [], _mx] call (call skd_lib_backend_gun get "fire")
    }, _this, 40] call skd_fnc_on }, [_p1, [1000, 1030 - 98, _ground]]] call (bk_throw get "outcome");
    _o params ["", "_dec", "_anchors", "_holders"];
    [_dec, "==", [[_p1, "agh_40mm", "miss", "outOfReach"]], "40mm round 98 m off: a miss, out of reach"] call skd_fnc_expect;
    [[count _anchors, _holders apply { magazineCargo _x }], "==", [0, [["agh_40mm"]]], "40mm round 98 m off: no rope, and the missed hook holds the round"] call skd_fnc_expect;
    { deleteVehicle _x } forEach _holders;
    ["p1", { count agh_loose == 0 }, "40mm round 98 m off: its own hook and loose rope go from p1", 20] call skd_fnc_waitUntil;
    [[1000, 1030, _ground], 225] call (bk_throw get "stand");
    private _n = count (["server", "agh_decided"] call skd_fnc_events);
    private _r = ["no arrival, then the hook's own", { _this call (call skd_lib_backend_throw get "throw") },
        [_p1, "agh_hook_short", [], 45, ["agh_hook_short", [998, _southY + 0.5, _topZ]]]] call _landed;
    ["no arrival, then the hook's own", "agh_hook_short", _r, "rest"] call _judge;
    [((_r select 5) select 0) findIf { (_x select 2) > _ground + 1 }, "==", -1, "the rope lies by the hook's own landing and not where the dropped report said"] call skd_fnc_expect;
}] call skd_fnc_step;

["no hook really thrown or fired is refused, and what the check reads of each", {
    private _rows = [];
    private _carried = [];
    // [origin, touched, arrival] of each landing the server took, as it is in the queue.
    bk_took = [];
    private _eh = addMissionEventHandler ["EachFrame", {
        { if !(_x getOrDefault ["bk_took", false]) then { _x set ["bk_took", true]; bk_took pushBack [_x get "origin", _x get "touched", _x get "toward"] } } forEach agh_lay_queue;
    }];
    private _read = {
        params ["_name", "_r", "_most"];
        [count bk_took, "==", 1, _name + ": the server took one landing"] call skd_fnc_expect;
        private _back = ((bk_took select 0) + [1.1 * _most]) call agh_fnc_flightBack;
        bk_took = [];
        _rows pushBack [_name, (_r select 1) apply { _x select [2, 2] }, _back, (_back select 1) / _most];
        [((_r select 1) param [0, []]) param [2, ""], "in", ["catch", "rest"], _name + ": the hook is not refused"] call skd_fnc_expect;
    };
    {
        private _r = [format ["throw at %1 degrees", _x], "agh_hook_short", [1000, 1030, _ground], 180, [1000, 1000, _ground], [0, -14 * cos _x, 14 * sin _x]] call _throw;
        [format ["throw at %1 degrees", _x], _r, agh_throwSpeed] call _read;
    } forEach [-60, -15, -5, 0, 10, 30, 60, 85];
    {
        [[1000, 1030, _ground], 180] call (bk_throw get "stand");
        ["p1", { [_this select 0, "agh_gunhook_long"] call (call skd_lib_backend_gun get "arm") }, [_p1]] call skd_fnc_on;
        private _r = [format ["shot %1 m off", _x], { _this call (call skd_lib_backend_gun get "fire") }, [_p1, [1000, 1030 - _x, _ground]]] call _landed;
        [format ["shot %1 m off", _x], _r, agh_gunSpeed] call _read;
    } forEach [4, 20, 60, 95];
    {
        [[1000, 1030, _ground], 180] call (bk_throw get "stand");
        private _r = [format ["40mm round %1 m off", _x], _fire40, [_p1, [1000, 1030 - _x, _ground]]] call _landed;
        [format ["40mm round %1 m off", _x], _r, agh_40mmSpeed] call _read;
    } forEach [4, 45];
    // Thrown while the thrower is carried along, as from a run or off the back of something that drives: the hook flies
    // as the game throws it, unsteered. The speed it is taken to have left with is read and not judged.
    {
        _x params ["_way", "_vel"];
        [[1000, 1030, _ground], 180] call (bk_throw get "stand");
        ["p1", { bk_carry = _this; bk_carryEh = addMissionEventHandler ["EachFrame", { player setVelocity [bk_carry select 0, bk_carry select 1, (velocity player) select 2] }]; true }, _vel] call skd_fnc_on;
        [{ removeMissionEventHandler ["EachFrame", missionNamespace getVariable ["bk_carryEh", -1]] }, [], "p1"] call skd_fnc_cleanup;
        private _name = "thrown while carried " + _way;
        private _r = [_name, { private _t = _this call (call skd_lib_backend_throw get "throw"); removeMissionEventHandler ["EachFrame", bk_carryEh]; bk_carryEh = -1; player setVelocity [0, 0, 0]; _t }, [_p1, "agh_hook_short", [], 45]] call _landed;
        [_name + ": what it touched", ((_r select 0) get "report") param [3, []]] call skd_fnc_evidence;
        private _n = count _rows;
        [_name, _r, agh_throwSpeed] call _read;
        _carried pushBack (_rows deleteAt _n);
    } forEach [["ahead at 6 m/s", [0, -6, 0]], ["back at 6 m/s", [0, 6, 0]], ["to the side at 6 m/s", [6, 0, 0]]];
    ["thrown from a mover: outcome, [how near the claimed flight passes the origin, m, speed there], that speed over the launch speed", _carried] call skd_fnc_evidence;
    // A hook that glances off, or is gone in the air, reads no velocity it came in with: the thrower's machine works the
    // arrival out from the launch (agh_fnc_hookContact), by the way flown across the ground or, near straight up, by the
    // time. No throw here makes the engine raise either event, and it raises none for a hook a script deletes, so the
    // contact is handed over as those events do, 1 s into the flight, with a velocity that points up and away.
    ["p1", {
        bk_cut = addMissionEventHandler ["EachFrame", {
            private _p = bk_throwState getOrDefault ["proj", objNull];
            if (!isNull _p && { time - ((_p getVariable ["agh_throw", []]) param [4, time]) > 1 }) then {
                [_p, getPosASL _p, [0, 0, 1], objNull, [9, 9, 30], true] call agh_fnc_hookContact;
            };
        }];
    }] call skd_fnc_on;
    [{ removeMissionEventHandler ["EachFrame", bk_cut] }, [], "p1"] call skd_fnc_cleanup;
    {
        private _name = format ["throw at %1 degrees, turned after 1 s", _x];
        private _r = [_name, "agh_hook_short", [1000, 1030, _ground], 180, [1000, 1000, _ground], [0, -14 * cos _x, 14 * sin _x]] call _throw;
        [((_r select 0) get "report"), "==", [], _name + ": it touched nothing"] call skd_fnc_expect;
        [_name, _r, agh_throwSpeed] call _read;
    } forEach [30, 85];
    removeMissionEventHandler ["EachFrame", _eh];
    ["throw or shot, outcome, [how near the claimed flight passes the origin, m, speed there], that speed over the launch speed", _rows] call skd_fnc_evidence;
    [_rows select { ((_x select 2) select 0) > 0.5 || { (_x select 3) > 1.05 } }, "==", [], "each flight passes within 0.5 m of its origin, at no more than a twentieth over the launch speed"] call skd_fnc_expect;
}] call skd_fnc_step;

["what making the hook that falls costs", {
    private _made = (agh_lay_log select { _x select 3 }) apply { _x select 7 };
    private _after = [];
    { if (_x select 3 && { _forEachIndex + 1 < count agh_lay_log }) then { _after pushBack ((agh_lay_log select (_forEachIndex + 1)) select 5) } } forEach agh_lay_log;
    ["ms of making each hook that falls; mean, most", [_made, _made call BIS_fnc_arithmeticMean, selectMax _made]] call skd_fnc_evidence;
    ["ms of the frame that made each", _after] call skd_fnc_evidence;
    [count _made, "==", count bk_fell - 5, "each hook that fell for a rope was timed, the four misses and the broken rope's hook apart"] call skd_fnc_expect;
}] call skd_fnc_step;
