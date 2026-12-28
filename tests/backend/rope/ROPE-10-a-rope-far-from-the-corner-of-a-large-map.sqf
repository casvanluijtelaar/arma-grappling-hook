// @check ROPE-10 Over 30 km from the corner of a large map a laid rope is traced and drawn as it is near one: at most one in a hundred through anything solid, hooks caught, each piece drawn clear of the plain face it hangs on, and a hook really thrown there leaves its rope
// @tags backend backend-m14 backend-rope ROPE-10 ROPE-03 ROPE-11 THR-03
// @setups sp-altis-cba sp-cba
// @timeout 600

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Step 3 of M14's build (plan/milestones/m14.md). No other test runs on a map this large, where the engine holds a
// position to 2 mm, as much as the trace keeps a corner off its edge. On VR the same is read, as what it is judged beside.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call skd_lib_backend_lay;
call (bk_rope get "cleanup");
["server", "agh_ropeLaid"] call skd_fnc_record;
private _far = worldName == "Altis";
private _x0 = [1200, 26800] select _far;
private _y0 = [2600, 24600] select _far;
private _p1 = ["p1"] call skd_fnc_player;
private _objs = [];
[{ agh_lay_live = false; publicVariable "agh_lay_live"; call (bk_lay get "clear"); { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder") }, [], "server"] call skd_fnc_cleanup;

["the server lays ropes over four targets", {
    private _use = ["Land_i_Shop_01_V1_F", "Land_i_House_Big_02_V1_F", "Land_CncWall4_F", "Land_Cargo20_military_green_F"];
    _objs = [(bk_lay get "targets") select { (_x select 0) in _use }, _y0, _x0] call (bk_lay get "row");
    ["where they stand", _objs apply { getPosASL (_x select 0) }] call skd_fnc_evidence;
    if (_far) then { [vectorMagnitude ((getPosASL (_objs select 0 select 0)) select [0, 2]) , ">", 30000, "over 30 km from the corner"] call skd_fnc_expect };
    // One spot of ground to stand on beside them, so p1's machine has them and draws the ropes.
    ["p1", [_x0, _y0 - 25, getTerrainHeightASL [_x0, _y0 - 25]], 0] call skd_fnc_place;
    private _flights = [];
    {
        _x params ["_o"];
        {
            _x params ["_from", "_aim", "_up", "_what", "_lip", "_yaw"];
            if (_what == "top 1.5" || { abs _yaw == 60 }) then { continue };
            private _f = [_from, _aim, _up] call (bk_lay get "fly");
            if (_f isNotEqualTo []) then { 
                // A hook at a face is to catch where it touched near its aim and nothing higher stands before the lip (ROPE-03).
                private _want = false;
                if (_what == "face" && { (_f select 3) isEqualTo _o } && { (_f select 0) distance _aim < 0.6 }) then { isNil { _want = !([_from, _f] call (bk_lay get "runsOn")) } };
                _flights pushBack [_from, _f, _what, _o, _want];
            };
        } forEach ([_o] call (bk_lay get "throws"));
    } forEach _objs;
    private _landings = [];
    // In lots of twelve, as each may leave no more than the limit allows and the wait of land has a ceiling.
    private _through = [];
    private _off = [];
    private _caught = [0, 0];
    private _parts = 0;
    private _n = 0;
    while { _n < count _flights } do {
        private _lot = _flights select [_n, 12];
        _n = _n + 12;
        private _some = [_lot apply { _x select [0, 2] }, 0, _p1] call (bk_lay get "land");
        [_some findIf { isNull (_x getOrDefault ["anchor", objNull]) }, "==", -1, "every landing left its rope"] call skd_fnc_expect;
        ["p1", { (_this select 0) findIf { isNil { _x getVariable "agh_ropeDrawn" } } < 0 }, "p1 draws them", 10, [_some apply { _x get "anchor" }]] call skd_fnc_waitUntil;
        isNil {
            {
                private _l = _x;
                (_lot select _forEachIndex) params ["", "", "_what", "_o", "_want"];
                private _a = _l get "anchor";
                private _c = _a getVariable "agh_corners";
                if (_want) then { _caught = [(_caught select 0) + 1, (_caught select 1) + parseNumber (_l get "caught")] };
                private _solid = ([_c, _l get "past"] call (bk_lay get "through")) select { !(_x select 4) && { (_x select 3) < 0 || { (_x select 3) >= 0.1 } } };
                if (_solid isNotEqualTo []) then { _through pushBack [typeOf _o, _what, _solid, _c] };
                // Each drawn point of each upright part, away from its ends, against the face its climber looks at.
                {
                    _x params ["_top", "_bottom", "_out"];
                    private _u = [sin _out, cos _out, 0];
                    {
                        if ((_x select 2) > (_top select 2) - 0.3 || { (_x select 2) < (_bottom select 2) + 0.3 } || { _x distance2D _top > 0.3 }) then { continue };
                        private _hit = [_x vectorAdd (_u vectorMultiply 0.5), _x vectorAdd (_u vectorMultiply -0.5)] call (bk_lay get "ray");
                        if (_hit isEqualTo [] || { (_hit select 2) isNotEqualTo _o }) then { continue };
                        _parts = _parts + 1;
                        _off pushBack [((_x vectorDiff (_hit select 0)) vectorDotProduct _u), typeOf _o, _what, _x];
                    } forEach (_a getVariable "agh_ropeDrawn");
                } forEach (_a getVariable "agh_parts");
            } forEach _some;
        };
        ["p1", [_x0, _y0 - 25, getTerrainHeightASL [_x0, _y0 - 25]], 0] call skd_fnc_place;
        call (bk_lay get "clear");
    };
    _off sort true;
    ["ropes, those through something solid", [count _flights, _through]] call skd_fnc_evidence;
    ["hooks at a face under a lip: thrown, caught", _caught] call skd_fnc_evidence;
    ["drawn points beside a face, m off it: target, how many, nearest, a tenth, middle, nine tenths, farthest", _objs apply {
        private _cls = _x select 1;
        private _of = _off select { (_x select 1) == _cls };
        private _n = count _of;
        [_cls, _n] + ([0, 0.1, 0.5, 0.9, 1] apply { (_of param [floor (_x * (_n - 1)), [-1]]) select 0 })
    }] call skd_fnc_evidence;
    // The shop and the house have sills, signs and eaves on their faces; the wall and the container are plain.
    _off = _off select { (_x select 1) in ["Land_CncWall4_F", "Land_Cargo20_military_green_F"] };
    [count _flights, ">", 40, "more than forty ropes"] call skd_fnc_expect;
    [count _through / count _flights, "<=", 0.01, "at most one in a hundred through something solid"] call skd_fnc_expect;
    [(_caught select 1) / (_caught select 0), ">=", 0.95, "hooks at a face under a lip catch"] call skd_fnc_expect;
    [count _off, ">", 100, "over a hundred drawn points were read"] call skd_fnc_expect;
    [(_off select 0) select 0, ">", 0, "none is drawn in a plain face"] call skd_fnc_expect;
    // The container's face is ribbed and the wall leans back under its lip, so a rope that hangs straight touches neither all
    // the way down.
    [(_off select floor (count _off / 10)) select 0, "<", 0.03, "the nearest tenth of them within 3 cm of it"] call skd_fnc_expect;
}] call skd_fnc_step;

["a hook p1 throws there leaves its rope", {
    agh_lay_live = true;
    publicVariable "agh_lay_live";
    ["p1", { agh_lay_live }, "p1 has the switch on", 10] call skd_fnc_waitUntil;
    private _box = (_objs select { (_x select 1) == "Land_Cargo20_military_green_F" }) select 0 select 0;
    private _lip = (([_box] call (bk_lay get "lips")) select { ((_x select 1) select 1) < -0.5 }) select 0 select 0;
    private _at = [_lip select 0, (_lip select 1) - 9, getTerrainHeightASL [_lip select 0, (_lip select 1) - 9]];
    [_at, 0] call (bk_throw get "stand");
    private _n = count (["server", "agh_ropeLaid"] call skd_fnc_events);
    ["p1", { _this call (call skd_lib_backend_throw get "throw") }, [_p1, "agh_hook_long", _lip vectorAdd [0, 0, -0.3], 45], 40] call skd_fnc_on;
    private _laid = ["server", "agh_ropeLaid", 25, _n] call skd_fnc_waitEvent;
    private _a = _laid select 0;
    [_a getVariable "agh_caught", "==", true, "it holds on the lip"] call skd_fnc_expect;
    [abs (((getPosASL _a) select 2) - (_lip select 2)), "<", 0.05, "at the lip's height"] call skd_fnc_expect;
    [_a, ["p1"]] call (bk_rope get "expectDrawn");
}] call skd_fnc_step;
