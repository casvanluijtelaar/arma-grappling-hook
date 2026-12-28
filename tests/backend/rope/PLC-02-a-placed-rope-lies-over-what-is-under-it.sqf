// @check PLC-02 With the laid rope on a placed rope goes straight out over the drop and lies over what is under it to the foot of the last drop, at every lip of every target, and is counted, drawn, retrieved from any point and never offered to get on
// @tags backend backend-m14 backend-rope PLC-02 ROPE-10 ROPE-01 RET-01 RET-02 CFG-03 PR-05 PR-10 FB-02 PERF-01
// @setups sp-cba dedicated-hc-cba
// @timeout 900

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Step 3 of M14's build (plan/milestones/m14.md) for a rope with no arc, with agh_lay_live on. No other test covers it:
// SPK-07-ropes and THR-03-every-hook-leaves-a-rope lay ropes from a flight. It reads ropes from every lip the oracle of
// backend_lay finds on its targets by that oracle's own rays, and plays one placed by p1 over a ledge: its state, the
// count from the moment it is granted, its drawing, the two actions at its hook, on the ledge, at its coil and out of
// reach, a retrieve with no room for the item, and what a rope at rest leaves running.

call skd_lib_backend_rope;
call skd_lib_backend_lay;
call (bk_rope get "cleanup");
["server", "agh_soundPlayed"] call skd_fnc_record;
["server", "agh_ropeLaid"] call skd_fnc_record;
[{
    agh_lay_live = false;
    publicVariable "agh_lay_live";
    call (bk_lay get "clear");
    { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder");
}, [], "server"] call skd_fnc_cleanup;

["from every lip of every target, through nothing solid and down to the foot", {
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
                private _l = [objNull, "agh_placed_long", _lip, ((_u select 0) atan2 (_u select 1) + 360) mod 360, 30, "placed"] call agh_fnc_layFromLip;
                agh_lay_queue = agh_lay_queue select { !(_x isEqualRef _l) };
                agh_ropeCount = _count;
                private _n = 0;
                while { (_l get "stage") isNotEqualTo "done" && { _n < 500 } } do { [_l, 50] call agh_fnc_layAdvance; _n = _n + 1 };
                (_l get "result") params [["_c", []], ["_spare", -1], ["_parts", []]];
                private _solid = ([_c, _l get "past"] call (bk_lay get "through")) select { !(_x select 4) && { (_x select 3) < 0 || { (_x select 3) >= 0.1 } } };
                _rows pushBack [_cls, _i, count _c, count _parts, _spare, _l get "units"];
                if (_solid isNotEqualTo []) then { _bad pushBack [_cls, _i, _solid, _c] };
                // The rope ends at its lowest, starts at the lip and has a part down from it.
                private _low = selectMin (_c apply { _x select 2 });
                if (_c isEqualTo [] || { ((_c select -1) select 2) > _low + 0.05 } || { (_c select 0) distance _lip > 0.3 } || { _parts isEqualTo [] }) then { _short pushBack [_cls, _i, _lip, _c, _parts] };
            };
        } forEach ([_o] call (bk_lay get "lips"));
    } forEach _objs;
    ["target, lip, corners, parts, m left over, units of work", _rows] call skd_fnc_evidence;
    ["through something solid", _bad] call skd_fnc_evidence;
    ["not from the lip down to its lowest", _short] call skd_fnc_evidence;
    [count _rows, ">", 40, "more than forty lips"] call skd_fnc_expect;
    [count _bad / count _rows, "<=", 0.01, "at most one in a hundred through something solid (ROPE-10)"] call skd_fnc_expect;
    [_short, "==", [], "each runs from its lip down to the foot"] call skd_fnc_expect;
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
["p1 places a hook over a ledge", {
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
    agh_lay_live = true;
    publicVariable "agh_lay_live";
    ["p1", { agh_lay_live }, "p1 has the switch on", 10] call skd_fnc_waitUntil;
    // Every frame: hooks in the queue, ropes up, the count.
    bk_counts = [];
    bk_countEh = addMissionEventHandler ["EachFrame", {
        private _n = [count agh_lay_queue, { !(_x getVariable ["agh_rope_removed", false]) } count (allMissionObjects "agh_anchor"), agh_ropeCount];
        if ((bk_counts param [count bk_counts - 1, []]) isNotEqualTo _n) then { bk_counts pushBack _n };
    }];
    [{ removeMissionEventHandler ["EachFrame", bk_countEh] }, [], "server"] call skd_fnc_cleanup;
    bk_a = ["p1", "agh_placed_long", [_x0, _south + 0.6, _topZ], 180] call (bk_rope get "place");
    ["hooks in the queue, ropes up, the count, as they changed", bk_counts] call skd_fnc_evidence;
    [bk_counts findIf { (_x select 0) + (_x select 1) != (_x select 2) }, "==", -1, "the rope counts from the moment the server takes it (CFG-03)"] call skd_fnc_expect;
    [bk_counts findIf { (_x select 0) == 1 }, ">=", 0, "it was laid through the queue"] call skd_fnc_expect;
}] call skd_fnc_step;

["it hangs to the ledge, lies over it and hangs to the ground", {
    private _c = bk_a getVariable "agh_corners";
    private _parts = bk_a getVariable "agh_parts";
    ["corners, parts, left over", [_c, _parts, bk_a getVariable "agh_spare"]] call skd_fnc_evidence;
    [["agh_holder", "agh_holderPart", "agh_length", "agh_caught", "agh_item", "agh_source"] apply { bk_a getVariable _x }, "==",
        [objNull, -1, 30, true, "agh_placed_long", "placed"], "holder, its part, length, catch, item and source"] call skd_fnc_expect;
    [count _parts, "==", 2, "two parts to climb"] call skd_fnc_expect;
    [((_parts select 0) select 0) select 2, "~=", [_topZ, 0.1], "the first from the lip"] call skd_fnc_expect;
    [((_parts select 0) select 1) select 2, "~=", [_ledgeZ, 0.1], "to the ledge"] call skd_fnc_expect;
    [((_parts select 1) select 0) select 2, "~=", [_ledgeZ, 0.1], "the second from the ledge"] call skd_fnc_expect;
    [((_parts select 1) select 1) select 2, "~=", [_ground, 0.1], "to the ground"] call skd_fnc_expect;
    [_parts apply { round (_x select 2) }, "==", [180, 180], "both face out over the drop"] call skd_fnc_expect;
    [(_c select -1) distance2D [_x0, _south - 1.2], "<", 0.2, "it ends at the foot of the drop"] call skd_fnc_expect;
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

["it is retrieved within reach of any point of it, and nobody is offered to get on", {
    private _acts = { ["p1", { params ["_u"]; ["STR_agh_rope_actionGetOn", "STR_agh_rope_actionRetrieve"] apply { [_u, localize _x] call (call skd_lib_backend_rope get "offered") } }, [_p1]] call skd_fnc_on };
    {
        _x params ["_name", "_pos", "_in"];
        if (isNull bk_a || { bk_a getVariable ["agh_rope_removed", false] }) then {
            bk_a = ["p1", "agh_placed_long", [_x0, _south + 0.6, _topZ], 180] call (bk_rope get "place");
        };
        ["p1", _pos, 0] call skd_fnc_place;
        ["server", { (getPosASL (_this select 0)) distance (_this select 1) < 0.3 }, format ["the server has p1 there, %1", _name], 10, [_p1, _pos]] call skd_fnc_waitUntil;
        ["p1", { agh_rope_cache set [0, -1] }] call skd_fnc_on;
        [call _acts, "==", [false, _in], _name + ": get on offered, retrieve offered"] call skd_fnc_expect;
        ["p1", "agh_refused"] call skd_fnc_record;
        private _n = count (["p1", "agh_refused"] call skd_fnc_events);
        ["p1", { _this call agh_fnc_getOn }, [_p1, bk_a]] call skd_fnc_on;
        private _no = ["p1", "agh_refused", 5, _n] call skd_fnc_waitEvent;
        [_no select 1, "==", "outOfReach", _name + ": the server lets nobody on"] call skd_fnc_expect;
        if (_in) then { ["p1", bk_a] call (bk_rope get "retrieve") } else {
            ["p1", { _this call agh_fnc_retrieve }, [_p1, bk_a]] call skd_fnc_on;
            _no = ["p1", "agh_refused", 5, _n + 1] call skd_fnc_waitEvent;
            [_no select 1, "==", "outOfReach", _name + ": refused"] call skd_fnc_expect;
        };
    } forEach [
        ["4 m from its coil", [_x0, _south - 5.9, _ground], false],
        ["on the ledge, 1.5 m beside it", [_x0 + 1.5, _south - 0.6, _ledgeZ], true],
        ["at its foot, beside it", [_x0 + 1.4, _south - 2.3, _ground], true],
        ["at its coil", [_x0, _south - 3.5, _ground], true],
        ["on the top at its hook", [_x0 - 1, _south + 1, _topZ], true]
    ];
}] call skd_fnc_step;

["with no room for it the hook lies at the feet, as a missed hook does", {
    bk_a = ["p1", "agh_placed_long", [_x0, _south + 0.6, _topZ], 180] call (bk_rope get "place");
    ["p1", { params ["_u"]; removeAllWeapons _u; removeUniform _u; removeVest _u; removeBackpackGlobal _u }, [_p1]] call skd_fnc_on;
    ["server", { !((_this select 0) canAdd "agh_placed_long") }, "p1 has room for nothing", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", [_x0, _south - 2.2, _ground], 0] call skd_fnc_place;
    ["server", { (getPosASL (_this select 0)) distance2D (_this select 1) < 0.3 }, "the server has p1 there", 10, [_p1, [_x0, _south - 2.2, _ground]]] call skd_fnc_waitUntil;
    ["p1", { _this call agh_fnc_retrieve }, [_p1, bk_a]] call skd_fnc_on;
    ["server", { (allMissionObjects "agh_hook_holder") findIf { _x getVariable ["agh_hook_laid", false] } >= 0 }, "the hook lies flat", 15] call skd_fnc_waitUntil;
    private _h = (allMissionObjects "agh_hook_holder") select 0;
    [itemCargo _h, "==", ["agh_placed_long"], "it is the hook placed"] call skd_fnc_expect;
    [_h distance2D _p1, "<", 2, "at p1's feet"] call skd_fnc_expect;
    [agh_ropeCount, "==", 0, "the rope is down"] call skd_fnc_expect;
}] call skd_fnc_step;
