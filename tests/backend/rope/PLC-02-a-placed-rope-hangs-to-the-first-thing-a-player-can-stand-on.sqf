// @check PLC-02 A placed rope goes straight down the drop, over what nobody can stand on, and ends at the first thing a player can stand on, at every lip of every target, and is counted, drawn, retrieved from any point, and offered to get on where its part is in reach
// @tags backend backend-m14 backend-rope PLC-01 PLC-02 PERF-08 US-027 ROPE-10 ROPE-01 RET-01 RET-02 CFG-03 PR-05 PR-10 FB-02 PERF-01
// @setups sp-cba dedicated-hc-cba
// @timeout 900

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// A rope with no arc (docs/placed-rope.md). No other test covers it:
// SPK-07-ropes and THR-03-every-hook-leaves-a-rope lay ropes from a flight. It reads ropes from every lip the oracle of
// backend_lay finds on its targets by that oracle's own rays, and plays one placed by p1 above a ledge: its state, the
// count from the moment it is granted, its drawing, the two actions at its hook, on the ledge, at its coil and out of
// reach, a retrieve with no room for the item, what a rope at rest leaves running, and where "Place hook" is offered.

call skd_lib_backend_rope;
call skd_lib_backend_lay;
call (bk_rope get "cleanup");
["server", "agh_soundPlayed"] call skd_fnc_record;
["server", "agh_ropeLaid"] call skd_fnc_record;
[{
    call (bk_lay get "clear");
    { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder");
}, [], "server"] call skd_fnc_cleanup;

["from every lip of every target, through nothing solid and down to the first thing to stand on", {
    private _objs = [bk_lay get "targets"] call (bk_lay get "row");
    private _rows = [];
    private _bad = [];
    private _short = [];
    {
        _x params ["_o", "_cls", "_target"];
        if (_target in ["wire fence", "slope"]) then { continue };
        {
            _x params ["_lip", "_u"];
            private _i = _forEachIndex;
            isNil {
                private _count = agh_ropeCount;
                private _l = [objNull, "agh_hook_long", _lip, ((_u select 0) atan2 (_u select 1) + 360) mod 360, 30, "placed"] call agh_fnc_layFromLip;
                agh_lay_queue = agh_lay_queue select { !(_x isEqualRef _l) };
                agh_ropeCount = _count;
                private _n = 0;
                while { (_l get "stage") isNotEqualTo "done" && { _n < 500 } } do { [_l, 50] call agh_fnc_layAdvance; _n = _n + 1 };
                (_l get "result") params [["_c", []], ["_spare", -1], ["_parts", []]];
                private _solid = ([_c, _l get "past"] call (bk_lay get "through")) select { !(_x select 4) && { (_x select 3) < 0 || { (_x select 3) >= 0.1 } } };
                private _end = if (_c isEqualTo []) then { 0 } else { (_c select -1) select 2 };
                // Whether the oracle's own rays find a level way on for the stand depth where the rope ends, 0.3 m and 0.6 m out.
                private _stood = _c isNotEqualTo [] && { ([0.3, 0.6] findIf {
                    private _q = (_c select -1) vectorAdd (_u vectorMultiply _x);
                    private _h = [_q vectorAdd [0, 0, 1], _q vectorAdd [0, 0, -1]] call (bk_lay get "ray");
                    _h isEqualTo [] || { ((_h select 1) select 2) < 0.6 }
                }) < 0 };
                _rows pushBack [_cls, _i, count _c, count _parts, _spare, _l get "units", _end - (getPosASL _o select 2), _stood];
                if (_solid isNotEqualTo []) then { _bad pushBack [_cls, _i, _solid, _c] };
                // The rope starts at the lip, has a part down from it, never goes up again, and crosses nothing on its way that
                // is flatter than it climbs for the stand depth: there it ends.
                private _wrong = _c isEqualTo [] || { (_c select 0) distance _lip > 0.3 } || { _parts isEqualTo [] };
                private _run = 0;
                for "_k" from 1 to (count _c - 1) do {
                    private _d = (_c select _k) vectorDiff (_c select (_k - 1));
                    private _across = vectorMagnitude [_d select 0, _d select 1, 0];
                    if (_d select 2 > 0.05) then { _wrong = true };
                    _run = if (abs (_d select 2) > 1.2 * _across) then { 0 } else { _run + _across };
                    if (_run >= 0.6 && { _k > 1 }) then { _wrong = true };
                };
                if (_wrong) then { _short pushBack [_cls, _i, _lip, _c, _parts] };
            };
        } forEach ([_o] call (bk_lay get "lips"));
    } forEach _objs;
    ["target, lip, corners, parts, m left over, units of work, m its end is over the target's foot, whether it ends where one can stand", _rows] call skd_fnc_evidence;
    ["through something solid", _bad] call skd_fnc_evidence;
    ["not from the lip down to the first thing to stand on", _short] call skd_fnc_evidence;
    [count _rows, ">", 40, "more than forty lips"] call skd_fnc_expect;
    [count _bad / count _rows, "<=", 0.01, "at most one in a hundred through something solid (ROPE-10)"] call skd_fnc_expect;
    [_short, "==", [], "each runs from its lip down and across nothing one can stand on"] call skd_fnc_expect;
    [({ _x select 7 } count _rows) / count _rows, ">=", 0.9, "nine in ten end where one can stand"] call skd_fnc_expect;
    [{ (_x select 0) isEqualTo "Land_i_House_Big_02_V1_F" && { (_x select 6) > 2 } } count _rows, ">", 0, "some of the house's end on its balconies or a lower roof"] call skd_fnc_expect;
    { deleteVehicle (_x select 0) } forEach _objs;
}] call skd_fnc_step;

// Two containers on a third that stands 1.2 m further out to the south: a ledge 2.6 m up under a lip 7.8 m up.
private _x0 = 1000;
private _y0 = 1040;
private _ground = getTerrainHeightASL [_x0, _y0];
private _south = 0;
private _topZ = 0;
private _ledgeZ = 0;
private _p1 = ["p1"] call skd_fnc_player;
["p1 places a hook above a ledge", {
    private _boxes = [];
    for "_i" from 0 to 2 do {
        private _c = ["Land_Cargo20_military_green_F", [_x0, _y0, _ground], 0] call skd_fnc_create;
        _c enableSimulationGlobal false;
        (boundingBoxReal _c) params ["_mn", "_mx"];
        _c setPosASL [_x0, _y0 - ([0, 1.2] select (_i == 0)), _ground + _i * 2.59 - (_mn select 2) * 0];
        _boxes pushBack _c;
    };
    private _down = { params ["_x", "_y"]; ((([[_x, _y, _ground + 30], [_x, _y, _ground - 1]] call (bk_lay get "ray")) select 0) select 2) };
    _topZ = [_x0, _y0] call _down;
    private _face = [[_x0, _y0 - 10, _topZ - 0.3], [_x0, _y0, _topZ - 0.3]] call (bk_lay get "ray");
    _south = (_face select 0) select 1;
    _ledgeZ = [_x0, _south - 0.5] call _down;
    ["the ground, the ledge, the top, the south face", [_ground, _ledgeZ, _topZ, _south]] call skd_fnc_evidence;
    [_topZ - _ledgeZ, ">", 4, "the top stands over the ledge"] call skd_fnc_expect;
    [_ledgeZ - _ground, ">", 2, "the ledge stands over the ground"] call skd_fnc_expect;
    ["p1", { (([[_this select 0, _this select 1, 40], [_this select 0, _this select 1, 0]] call { params ["_a", "_b"]; lineIntersectsSurfaces [_a, _b, objNull, objNull, true, 1, "GEOM", "VIEW"] }) param [0, [[0, 0, 0]]]) select 0 select 2 > (_this select 2) - 0.1 }, "p1 has the containers", 20, [_x0, _y0, _topZ]] call skd_fnc_waitUntil;
    // Every frame: hooks in the queue, ropes up, the count.
    bk_counts = [];
    bk_countEh = addMissionEventHandler ["EachFrame", {
        private _n = [count agh_lay_queue, { !(_x getVariable ["agh_rope_removed", false]) } count (allMissionObjects "agh_anchor"), agh_ropeCount];
        if ((bk_counts param [count bk_counts - 1, []]) isNotEqualTo _n) then { bk_counts pushBack _n };
    }];
    [{ removeMissionEventHandler ["EachFrame", bk_countEh] }, [], "server"] call skd_fnc_cleanup;
    bk_a = ["p1", "agh_hook_long", [_x0, _south + 0.6, _topZ], 180] call (bk_rope get "place");
    ["hooks in the queue, ropes up, the count, as they changed", bk_counts] call skd_fnc_evidence;
    [bk_counts findIf { (_x select 0) + (_x select 1) != (_x select 2) }, "==", -1, "the rope counts from the moment the server takes it (CFG-03)"] call skd_fnc_expect;
    [bk_counts findIf { (_x select 0) == 1 }, ">=", 0, "it was laid through the queue"] call skd_fnc_expect;
}] call skd_fnc_step;

["it hangs to the ledge and ends there", {
    private _c = bk_a getVariable "agh_corners";
    private _parts = bk_a getVariable "agh_parts";
    ["corners, parts, left over", [_c, _parts, bk_a getVariable "agh_spare"]] call skd_fnc_evidence;
    [["agh_holder", "agh_holderPart", "agh_length", "agh_caught", "agh_item", "agh_source"] apply { bk_a getVariable _x }, "==",
        [objNull, -1, 30, true, "agh_hook_long", "placed"], "holder, its part, length, catch, item and source"] call skd_fnc_expect;
    [count _parts, "==", 1, "one part to climb"] call skd_fnc_expect;
    [((_parts select 0) select 0) select 2, "~=", [_topZ, 0.1], "from the lip"] call skd_fnc_expect;
    [((_parts select 0) select 1) select 2, "~=", [_ledgeZ, 0.1], "to the ledge"] call skd_fnc_expect;
    [round ((_parts select 0) select 2), "==", 180, "it faces out over the drop"] call skd_fnc_expect;
    [(_c select -1) distance [_x0, _south, _ledgeZ], "<", 0.2, "it ends on the ledge, straight below the lip"] call skd_fnc_expect;
    private _len = 0;
    for "_i" from 1 to (count _c - 1) do { _len = _len + ((_c select _i) distance (_c select (_i - 1))) };
    [_len + (bk_a getVariable "agh_spare"), "~=", [30, 0.05], "its way and what is left over are its length"] call skd_fnc_expect;
    [(["server", "agh_soundPlayed"] call skd_fnc_events) apply { (_x get "args") select 0 }, "==", ["agh_snd_cling"], "one cling"] call skd_fnc_expect;
    [bk_a, ["p1"]] call (bk_rope get "expectDrawn");
    ["pieces p1 draws it with, s from the grant until it was up", [["p1", { count ((_this select 0) getVariable "agh_ropeDrawn") - 1 }, [bk_a]] call skd_fnc_on, ((["server", "agh_ropeLaid"] call skd_fnc_events) select 0) get "args"]] call skd_fnc_evidence;
    [["p1", { count ((_this select 0) getVariable "agh_ropeDrawn") - 1 }, [bk_a]] call skd_fnc_on, "<=", 100 + count _c, "a piece for each 0.3 m, and one more a straight at most (PERF-01)"] call skd_fnc_expect;
    [[agh_lay_eh, agh_lay_queue], "==", [-1, []], "nothing of the laid rope runs on the server"] call skd_fnc_expect;
    [["p1", { agh_rope_drawEh }] call skd_fnc_on, "==", -1, "nor on p1"] call skd_fnc_expect;
}] call skd_fnc_step;

["it is retrieved within reach of any point of it, and offered to get on only within reach of a part", {
    private _acts = { ["p1", { params ["_u"]; ["STR_agh_rope_actionGetOn", "STR_agh_rope_actionRetrieve"] apply { [_u, localize _x] call (call skd_lib_backend_rope get "offered") } }, [_p1]] call skd_fnc_on };
    {
        _x params ["_name", "_pos", "_in", "_on"];
        if (isNull bk_a || { bk_a getVariable ["agh_rope_removed", false] }) then {
            bk_a = ["p1", "agh_hook_long", [_x0, _south + 0.6, _topZ], 180] call (bk_rope get "place");
        };
        ["p1", _pos, 0] call skd_fnc_place;
        ["server", { (getPosASL (_this select 0)) distance (_this select 1) < 0.3 }, format ["the server has p1 there, %1", _name], 10, [_p1, _pos]] call skd_fnc_waitUntil;
        ["p1", { agh_rope_cache set [0, -1] }] call skd_fnc_on;
        [call _acts, "==", [_on, _in], _name + ": get on offered, retrieve offered"] call skd_fnc_expect;
        ["p1", "agh_refused"] call skd_fnc_record;
        private _n = count (["p1", "agh_refused"] call skd_fnc_events);
        if (!_on) then {
            ["p1", { _this call agh_fnc_getOn }, [_p1, bk_a]] call skd_fnc_on;
            private _no = ["p1", "agh_refused", 5, _n] call skd_fnc_waitEvent;
            [_no select 1, "==", "outOfReach", _name + ": the server lets nobody on"] call skd_fnc_expect;
            _n = _n + 1;
        };
        if (_in) then { ["p1", bk_a] call (bk_rope get "retrieve") } else {
            ["p1", { _this call agh_fnc_retrieve }, [_p1, bk_a]] call skd_fnc_on;
            private _no = ["p1", "agh_refused", 5, _n] call skd_fnc_waitEvent;
            [_no select 1, "==", "outOfReach", _name + ": refused"] call skd_fnc_expect;
        };
    } forEach [
        ["on the ground, 4 m from its coil", [_x0, _south - 4, _ground], false, false],
        ["on the ledge, 1.5 m beside it", [_x0 + 1.5, _south - 0.6, _ledgeZ], true, true],
        ["on the ground under the ledge, beside it", [_x0 + 1.4, _south - 2.3, _ground], false, false],
        ["on the ledge at its coil", [_x0, _south - 0.8, _ledgeZ], true, true],
        ["on the top at its hook", [_x0 - 1, _south + 1, _topZ], true, true]
    ];
}] call skd_fnc_step;

["place hook is offered at an edge and nowhere else, within a second of coming to it, and standing still causes no look", {
    ["p1", { _this call (call skd_lib_backend_rope get "give") }, [_p1, ["agh_hook_long"]]] call skd_fnc_on;
    private _edge = [_x0, _south + 0.6, _topZ];
    private _open = [_x0, _south - 12, _ground];
    {
        _x params ["_name", "_pos", "_want"];
        // Seconds from standing there until the menu says so.
        private _s = ["p1", {
            params ["_u", "_pos", "_want"];
            private _offered = call skd_lib_backend_rope get "offered";
            _u setDir 180;
            _u setPosASL _pos;
            private _t = diag_tickTime;
            waitUntil { ([_u, "Place hook (30 m)"] call _offered) isEqualTo _want || { diag_tickTime - _t > 5 } };
            diag_tickTime - _t
        }, [_p1, _pos, _want], 10] call skd_fnc_on;
        ["s until it is right " + _name, _s] call skd_fnc_evidence;
        [_s, "<", 1, format ["%1 it is offered: %2", _name, _want]] call skd_fnc_expect;
    } forEach [["on open ground", _open, false], ["at the edge", _edge, true], ["on open ground again", _open, false], ["back at the edge", _edge, true]];
    [["p1", { [_this select 0, "Place hook (15 m)"] call (call skd_lib_backend_rope get "offered") }, [_p1]] call skd_fnc_on, "==", false, "at the edge the length p1 does not carry is not offered"] call skd_fnc_expect;
    // A look writes where it looked from: a mark beside it stays while p1 stands still, over three times the time between
    // two looks, and goes as p1 turns.
    [["p1", {
        params ["_u"];
        waitUntil { agh_place_eh < 0 && { vectorMagnitude velocity _u < 0.05 } && { (getPosASL _u) distance (agh_place_at select 1) < 0.05 } };
        agh_place_at = [_u, (getPosASL _u) vectorAdd [0, 0, 0.01], getDir _u];
        private _mark = +agh_place_at;
        private _t = diag_tickTime;
        waitUntil { agh_place_at isNotEqualTo _mark || { diag_tickTime - _t > 1.6 } };
        private _still = agh_place_at isEqualTo _mark;
        _u setDir 150;
        _t = diag_tickTime;
        waitUntil { agh_place_at isNotEqualTo _mark || { diag_tickTime - _t > 5 } };
        [_still, agh_place_at isNotEqualTo _mark]
    }, [_p1], 20] call skd_fnc_on, "==", [true, true], "standing still causes no look, and turning does"] call skd_fnc_expect;
}] call skd_fnc_step;

["a hook chosen for the throw is placed from the scroll menu, by its length", {
    ["p1", { _this call (call skd_lib_backend_rope get "give"); (_this select 0) selectThrowable "agh_hook_long" }, [_p1, ["agh_hook_short", "agh_hook_long"]]] call skd_fnc_on;
    ["server", { ["agh_hook_short", "agh_hook_long"] arrayIntersect magazines (_this select 0) isEqualTo ["agh_hook_short", "agh_hook_long"] }, "the server sees p1 carry both", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", [_x0, _south + 0.6, _topZ], 180] call skd_fnc_place;
    ["server", { (getPosASL (_this select 0)) distance (_this select 1) < 0.3 }, "the server has p1 at the edge", 10, [_p1, [_x0, _south + 0.6, _topZ]]] call skd_fnc_waitUntil;
    ["p1", { params ["_u"]; [(currentThrowable _u) select 0] + (["Place hook (15 m)", "Place hook (30 m)"] apply { [_u, _x] call (call skd_lib_backend_rope get "offered") }) }, "==",
        ["agh_hook_long", true, true], "p1 has the hook of 30 m chosen, and each length is offered", 5, [_p1]] call skd_fnc_expectOn;
    ["p1", {
        params ["_u"];
        private _id = (actionIDs _u) select ((actionIDs _u) findIf { ((_u actionParams _x) select 0) isEqualTo "Place hook (30 m)" });
        (_u actionParams _id) params ["", "_code", "_args"];
        if (_code isEqualType "") then { _code = compile _code };
        [_u, _u, _id, _args] call _code;
        true
    }, [_p1]] call skd_fnc_on;
    ["server", { count (allMissionObjects "agh_anchor") == 1 }, "its rope is up", 10] call skd_fnc_waitUntil;
    bk_a = (allMissionObjects "agh_anchor") select 0;
    [["agh_item", "agh_length"] apply { bk_a getVariable _x }, "==", ["agh_hook_long", 30], "it is the hook of 30 m"] call skd_fnc_expect;
    ["p1", { params ["_u"]; [magazines _u select { "agh_" in _x }, (throwables _u) select { "agh_" in (_x select 0) } apply { _x select 0 }] }, "==", [["agh_hook_short"], ["agh_hook_short"]],
        "p1 has the hook of 15 m left, and only that one to throw", 10, [_p1]] call skd_fnc_expectOn;
    ["p1", bk_a] call (bk_rope get "retrieve");
}] call skd_fnc_step;

["the hidden classes of release 0.1.0 are placed as the hooks they became and give those back", {
    {
        _x params ["_old", "_item", "_length", "_title"];
        ["p1", { _this call (call skd_lib_backend_rope get "give") }, [_p1, [_old]]] call skd_fnc_on;
        ["p1", [_x0, _south + 0.6, _topZ], 180] call skd_fnc_place;
        ["p1", { _this call (call skd_lib_backend_rope get "offered") }, "==", true, format ["%1 is offered to place", _old], 5, [_p1, _title]] call skd_fnc_expectOn;
        bk_a = ["p1", _old, [_x0, _south + 0.6, _topZ], 180] call (bk_rope get "place");
        [["agh_item", "agh_length", "agh_source"] apply { bk_a getVariable _x }, "==", [_item, _length, "placed"], format ["%1 leaves the rope of %2", _old, _item]] call skd_fnc_expect;
        ["p1", { !((_this select 1) in items (_this select 0)) }, "it is taken from p1", 10, [_p1, _old]] call skd_fnc_waitUntil;
        ["p1", bk_a] call (bk_rope get "retrieve");
    } forEach [["agh_placed_short", "agh_hook_short", 15, "Place hook (15 m)"], ["agh_placed_long", "agh_hook_long", 30, "Place hook (30 m)"]];
}] call skd_fnc_step;

["with no room for it the hook lies at the feet, as a missed hook does", {
    bk_a = ["p1", "agh_hook_long", [_x0, _south + 0.6, _topZ], 180] call (bk_rope get "place");
    ["p1", { params ["_u"]; removeAllWeapons _u; removeUniform _u; removeVest _u; removeBackpackGlobal _u }, [_p1]] call skd_fnc_on;
    ["server", { !((_this select 0) canAdd "agh_hook_long") }, "p1 has room for nothing", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", [_x0 + 0.6, _south - 0.7, _ledgeZ], 0] call skd_fnc_place;
    ["server", { (getPosASL (_this select 0)) distance2D (_this select 1) < 0.3 }, "the server has p1 there", 10, [_p1, [_x0 + 0.6, _south - 0.7, _ledgeZ]]] call skd_fnc_waitUntil;
    ["p1", { _this call agh_fnc_retrieve }, [_p1, bk_a]] call skd_fnc_on;
    ["server", { (allMissionObjects "agh_hook_holder") findIf { _x getVariable ["agh_hook_laid", false] } >= 0 }, "the hook lies flat", 15] call skd_fnc_waitUntil;
    private _h = (allMissionObjects "agh_hook_holder") select 0;
    [magazineCargo _h, "==", ["agh_hook_long"], "it is the hook placed"] call skd_fnc_expect;
    [_h distance2D _p1, "<", 2, "at p1's feet"] call skd_fnc_expect;
    [agh_ropeCount, "==", 0, "the rope is down"] call skd_fnc_expect;
}] call skd_fnc_step;
