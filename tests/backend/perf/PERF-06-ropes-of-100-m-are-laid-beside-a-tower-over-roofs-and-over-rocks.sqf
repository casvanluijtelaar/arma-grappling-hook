// @check PERF-06 Ropes of 100 m beside a tower, over a town's roofs and over large rocks: what their trace, their state and their drawing cost beside ropes of 30 m on the same flights
// @tags backend backend-m07 backend-lay backend-perf PERF-06 PERF-01 PERF-04 ROPE-10
// @setups sp-cba dedicated-hc-cba
// @timeout 600

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// What no other test covers: a rope longer than 30 m. SPK-07-many reads the queue on objects one at a time, 30 m of
// rope at each; here the flights go up and down a tower of 53 m, 40 m to 90 m over six houses in a row and as far over
// rocks, as only the grapple gun's hook flies, and each is laid at 30 m and at 100 m. What is asserted is that every
// flight leaves its rope, that one hook's rope is up within FB-01's 1 s, and that a rope is drawn with no more objects than
// PERF-01 allows. What the laying costs the server, its frame rate and its longest frame, and how long the last of ten
// waits, are read and reported and hold nothing (PERF-06).

call skd_lib_backend_lay;
private _fps = diag_fps;
private _u = ["p1"] call skd_fnc_player;
private _wasLong = agh_ropeLengthLong;
[{ agh_ropeLengthLong = _this select 0 }, [_wasLong], "server"] call skd_fnc_cleanup;
[{ agh_lay_log = nil }, [], "server"] call skd_fnc_cleanup;
// [name, origin, flight]
private _flights = [];
["the tower, the houses and the rocks in a row, and the flights", {
    private _objs = [[
        ["Land_MultistoryBuilding_03_F", "tower"],
        ["Land_i_Shop_01_V1_F", "town"], ["Land_i_House_Big_02_V1_F", "town"], ["Land_i_House_Small_01_V1_F", "town"],
        ["Land_i_Stone_HouseBig_V1_F", "town"], ["Land_i_House_Big_01_V1_F", "town"], ["Land_i_Shop_01_V1_F", "town"],
        ["Land_SharpRock_monolith", "rock"], ["Land_BluntRock_wallH", "rock"]
    ], 2600, 1200, 8] call (bk_lay get "row");
    private _box = {
        params ["_o"];
        (boundingBoxReal _o) params ["_mn", "_mx"];
        (getPosATL _o) params ["_x", "_y"];
        [_x, _y + (_mn select 1), _y + (_mx select 1), getTerrainHeightASL [_x, _y], (_o modelToWorldWorld [0, 0, _mx select 2]) select 2, _x + (_mn select 0)]
    };
    private _add = {
        params ["_name", "_from", "_aim", "_up"];
        private _f = [];
        isNil { _f = [_from, _aim, _up] call (bk_lay get "fly") };
        if (_f isNotEqualTo []) then { _flights pushBack [_name, _from, _f] };
    };
    ([(_objs select 0) select 0] call _box) params ["_tx", "_south", "_north", "_ground"];
    ["tower, from the ground 25 m off at its face 40 m up", [_tx, _south - 25, _ground + 1.6], [_tx, _south, _ground + 40], false] call _add;
    ["tower, from the ground 40 m off at its face 25 m up", [_tx + 3, _south - 40, _ground + 1.6], [_tx + 3, _south, _ground + 25], false] call _add;
    ["tower, from its roof to the ground 50 m out", [_tx, _south + 0.5, _ground + 54.6], [_tx, _south - 50, _ground], false] call _add;
    ["tower, from its roof to the ground 70 m out", [_tx + 3, _north - 0.5, _ground + 54.6], [_tx + 3, _north + 70, _ground], false] call _add;
    ([(_objs select 1) select 0] call _box) params ["", "", "", "_tg", "", "_west"];
    {
        _x params ["_far", "_dy"];
        [format ["town, %1 m along the roofs", _far], [_west - 7.5, 2600 + _dy, _tg + 1.6], [_west + _far, 2600 + _dy, _tg], true] call _add;
    } forEach [[40, 0], [60, 2], [75, -2], [88, 0]];
    {
        ([(_objs select _x) select 0] call _box) params ["_rx", "_rs", "_rn", "_rg"];
        [format ["rock %1, over it to the ground 85 m off", _forEachIndex + 1], [_rx, _rs - 30, _rg + 1.6], [_rx, _rs + 55, _rg], true] call _add;
    } forEach [7, 8];
    ["the flights: name, m across the ground, the height it touched at", _flights apply { [_x select 0, (_x select 1) distance2D ((_x select 2) select 0), (((_x select 2) select 0) select 2) - _ground] }] call skd_fnc_evidence;
    [count _flights, "==", 10, "ten flights that touch something"] call skd_fnc_expect;
}] call skd_fnc_step;

private _names = ["agh_holder", "agh_holderPart", "agh_length", "agh_caught", "agh_corners", "agh_spare", "agh_bottomASL", "agh_parts", "agh_item", "agh_source", "agh_rope_from", "agh_rope_hangs", "agh_facing"];
private _none = 0;
private _mostObjs = 0;
// The most objects of a rope over what PERF-01 allows it.
private _over = -1e6;
// The longest wait of one hook, s.
private _wait = 0;
private _drawn = { params ["_n"]; ["p1", { count agh_rope_drawn == (_this select 0) }, format ["p1 draws %1 ropes", _n], 20, [_n]] call skd_fnc_waitUntil };
// What p1 pays to draw each rope anew: [objects of it that are rope, ms working it out, ms drawing].
private _drawCost = {
    ["p1", {
        agh_rope_list apply {
            bk_a = _x;
            [bk_a] call agh_fnc_ropeUndraw;
            bk_a setVariable ["agh_rope_laid", nil];
            private _pose = (diag_codePerformance [{ [bk_a] call agh_fnc_layPose }, [], 1]) select 0;
            private _draw = (diag_codePerformance [{ [bk_a] call agh_fnc_ropeDraw }, [], 1]) select 0;
            [count ((agh_rope_drawn get (netId bk_a)) get "laid"), _pose, _draw]
        }
    }, [], 30] call skd_fnc_on
};
{
    private _length = _x;
    [format ["each flight alone, %1 m of rope", _length], {
        agh_ropeLengthLong = _length;
        private _busy = [];
        private _frames = [];
        private _rows = _flights apply {
            _x params ["_name", "_from", "_f"];
            agh_lay_log = [];
            private _l = ([[[_from, _f]], 0, _u] call (bk_lay get "land")) select 0;
            private _log = +agh_lay_log;
            agh_lay_log = nil;
            private _a = _l getOrDefault ["anchor", objNull];
            if (isNull _a) exitWith { _none = _none + 1; [_name, "no rope"] };
            [1] call _drawn;
            (([] call _drawCost) select 0) params ["_objects", "_pose", "_draw"];
            _mostObjs = _mostObjs max _objects;
            // A straight has at most four, and one more for each 9 m; the coil one for each 9 m and at most 29; and the hook.
            _over = _over max (_objects - 4 * count (_a getVariable "agh_corners") - 2 * ceil (_length / 9) - 30);
            _busy append ((_log apply { _x select 0 }) select { _x > 0 });
            _frames append (_log apply { _x select 5 });
            private _still = _l get (["landedAt", "stillAt"] select (_l getOrDefault ["dropped", false]));
            _wait = _wait max ((_l get "laidAt") - _still);
            private _ms = 0;
            { _ms = _ms + (_x select 0) } forEach _log;
            private _state = _names apply { _a getVariable _x };
            private _row = [_name, _l get "caught", count (_a getVariable "agh_corners"), count (_a getVariable "agh_parts"), round (_a getVariable "agh_spare"), round (_l get "units"), _ms,
                selectMax (_log apply { _x select 0 }), (_l get "laidAt") - _still, selectMax (_log apply { _x select 8 }), count str _state, _objects, _pose, _draw];
            call (bk_lay get "clear");
            [0] call _drawn;
            _row
        };
        ["name, caught, corners, parts, m left over, units, ms of trace in all, most ms in a frame, s from lying still until laid, ms putting it up, characters of its state, objects, ms working out the pose, ms drawing", _rows] call skd_fnc_evidence;
        ["one hook: longest wait, s; ms of trace in a frame, mean and most", [selectMax (_rows select { count _x > 2 } apply { _x select 8 }), _busy call BIS_fnc_arithmeticMean, selectMax _busy]] call skd_fnc_evidence;
        ["the server while it lays one: frames a second, longest frame, ms", [1000 / (_frames call BIS_fnc_arithmeticMean), selectMax _frames]] call skd_fnc_evidence;
    }] call skd_fnc_step;
} forEach [30, 100];

{
    _x params ["_length", "_what", "_every"];
    [format ["%1, %2 m of rope", _what, _length], {
        agh_ropeLengthLong = _length;
        agh_lay_log = [];
        private _landings = [_flights apply { _x select [1, 2] }, _every, _u] call (bk_lay get "land");
        private _log = +agh_lay_log;
        agh_lay_log = nil;
        private _late = _landings apply { (_x getOrDefault ["laidAt", 1e6]) - (_x get (["landedAt", "stillAt"] select (_x getOrDefault ["dropped", false]))) };
        _none = _none + ({ _x > 1e3 } count _late);
        private _trace = _log apply { _x select 0 };
        ["frames of trace, most ms in one, longest wait of a rope, s", [count _trace, selectMax _trace, selectMax _late]] call skd_fnc_evidence;
        private _frames = _log apply { _x select 5 };
        ["the server while it lays ten: frames a second, longest frame, ms", [1000 / (_frames call BIS_fnc_arithmeticMean), selectMax _frames]] call skd_fnc_evidence;
        ["ms of making each hook that falls: mean, most", (_log select { _x select 3 } apply { _x select 7 }) call { [_this call BIS_fnc_arithmeticMean, selectMax _this] }] call skd_fnc_evidence;
        ["ms of putting each rope up: mean, most", (_log select { _x select 4 } apply { _x select 8 }) call { [_this call BIS_fnc_arithmeticMean, selectMax _this] }] call skd_fnc_evidence;
        [10] call _drawn;
        private _cost = [] call _drawCost;
        _mostObjs = _mostObjs max selectMax (_cost apply { _x select 0 });
        ["p1: objects, ms working out the pose mean and most, ms drawing mean and most", [
            _cost apply { _x select 0 },
            (_cost apply { _x select 1 }) call BIS_fnc_arithmeticMean, selectMax (_cost apply { _x select 1 }),
            (_cost apply { _x select 2 }) call BIS_fnc_arithmeticMean, selectMax (_cost apply { _x select 2 })
        ]] call skd_fnc_evidence;
        call (bk_lay get "clear");
        [0] call _drawn;
    }] call skd_fnc_step;
} forEach [[30, "ten hooks in one frame", 0], [100, "ten hooks within a second", 0.1], [100, "ten hooks in one frame", 0]];

["every hook left its rope, one alone within 1 s, and none is drawn with more objects than PERF-01 allows", {
    [_none, "==", 0, "landings with no rope"] call skd_fnc_expect;
    [_wait, "<=", 1, "s from lying still to its rope, the longest of one hook alone (FB-01)"] call skd_fnc_expect;
    ["the server's frames a second before any rope was laid", _fps] call skd_fnc_evidence;
    ["the most objects of one rope", _mostObjs] call skd_fnc_evidence;
    [_over, "<=", 0, "objects of a rope over what its length and corners allow"] call skd_fnc_expect;
}] call skd_fnc_step;
