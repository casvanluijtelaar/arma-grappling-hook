// @check ROPE-11 A loose rope in flight and as it falls stays joined between its pieces, no segment spins about its length, and a frame costs under 2 ms
// @tags backend backend-m17 backend-throw ROPE-11 C18 PERF-02 US-076
// @setups sp-cba
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ROPE-11 and C18 (docs/thrown-hook.md, "The loose rope"), PERF-02, the user's G7 look at US-076 of 2026-12-19: the
// rope in flight jittered, came apart between its pieces and its pieces turned oddly. p1 throws the long hook 18 m
// over open ground. Each frame until it lies, p1's machine logs the drawn loose rope: the most any piece's drawn
// start lies from the drawn end of the piece before it, and the most any drawn segment turned about its own length
// since the frame before. Every frame the pieces are joined within 0.02 m, and no segment turns more than 5 degrees
// about its length. Once it lies, the rope's worst frame, every piece due to be drawn again, costs under 2 ms.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
[{ if (!isNil "bk_jointEh") then { removeMissionEventHandler ["EachFrame", bk_jointEh]; bk_jointEh = nil } }, [], "p1"] call skd_fnc_cleanup;

["p1 throws the long hook over open ground; its machine logs the drawn rope each frame", {
    private _g = getTerrainHeightASL [1100, 1100];
    [[1100, 1100, _g], 0] call (bk_throw get "stand");
    ["p1", {
        params ["_u"];
        _u removeMagazines "agh_hook_long"; _u addMagazine "agh_hook_long";
        bk_jointLog = [];
        bk_jointEh = addMissionEventHandler ["EachFrame", {
            if (count agh_loose == 0 || { count bk_jointLog > 1200 }) exitWith {};
            private _l = (values agh_loose) select 0;
            if !(_l get "moving") exitWith {};
            private _pool = _l get "pool";
            private _keys = keys _pool;
            _keys sort false;
            private _gap = 0;
            private _turn = 0;
            for "_j" from 1 to (count _keys - 1) do {
                _gap = _gap max (((_pool get (_keys select _j)) select 1) distance ((_pool get (_keys select (_j - 1))) select 2));
            };
            {
                {
                    private _u = vectorUp _x;
                    private _d = vectorDir _x;
                    private _pv = _x getVariable ["bk_jointDir", []];
                    if (_pv isNotEqualTo []) then {
                        // Its dir of the frame before, carried by the turn of its up since; what is left is its turn
                        // about its own length.
                        _pv params ["_pd", "_pu"];
                        private _ax = _pu vectorCrossProduct _u;
                        private _s = vectorMagnitude _ax;
                        if (_s > 0.0001) then {
                            private _k = _ax vectorMultiply (1 / _s);
                            private _c = _pu vectorDotProduct _u;
                            _pd = (_pd vectorMultiply _c) vectorAdd ((_k vectorCrossProduct _pd) vectorMultiply _s) vectorAdd (_k vectorMultiply ((_k vectorDotProduct _pd) * (1 - _c)));
                        };
                        _turn = _turn max acos ((((vectorNormalized _pd) vectorDotProduct _d) min 1) max -1);
                    };
                    _x setVariable ["bk_jointDir", [_d, _u]];
                } forEach ((_pool get _x) select 0);
            } forEach _keys;
            bk_jointLog pushBack [_l get "state", _gap, _turn, count _keys];
        }];
        true
    }, [_p1]] call skd_fnc_on;
    (["agh_hook_long", [1100, 1118, getTerrainHeightASL [1100, 1118]], 45] call (bk_throw get "decideP1")) params ["_t", "_dec", "_anchors", "_holders"];
    [_dec select 2, "==", "miss", "the hook misses on open ground"] call skd_fnc_expect;
    private _h = _holders select 0;
    ["p1", { params ["_h"]; private _k = _h getVariable ["agh_loose_key", -1]; _k >= 0 && { !((agh_loose getOrDefault [_k, createHashMap]) getOrDefault ["moving", true]) } }, "p1's loose rope lies at rest", 30, [_h]] call skd_fnc_waitUntil;
    private _log = ["p1", { removeMissionEventHandler ["EachFrame", bk_jointEh]; bk_jointEh = nil; bk_jointLog }] call skd_fnc_on;
    private _fly = _log select { (_x select 0) isEqualTo "flying" };
    private _gap = 0; private _turn = 0; private _most = 0;
    { _gap = _gap max (_x select 1); _turn = _turn max (_x select 2); _most = _most max (_x select 3) } forEach _log;
    ["frames logged, of them in flight, the widest gap between pieces (m), the most a segment turned about its length (deg), the most pieces", [count _log, count _fly, _gap, _turn, _most]] call skd_fnc_evidence;
    [count _fly, ">=", 10, "the flight is logged"] call skd_fnc_expect;
    [_gap, "<", 0.02, "every frame the drawn pieces are joined"] call skd_fnc_expect;
    [_turn, "<", 5, "no segment turns about its length from one frame to the next"] call skd_fnc_expect;
    private _m = ["p1", {
        params ["_h"];
        private _l = agh_loose get (_h getVariable "agh_loose_key");
        // Every piece due to be drawn again, as while the whole rope falls. Timed unscheduled, as the frame runs
        // it, over 20 such frames, as the game's clock counts in steps near 1 ms.
        private _ms = 0;
        isNil {
            private _t0 = diag_tickTime;
            for "_k" from 1 to 20 do {
                { (_l get "pool") set [_x, [_y select 0, [], []]] } forEach +(_l get "pool");
                [_l] call agh_fnc_loosePose;
            };
            _ms = (diag_tickTime - _t0) * 1000 / 20;
        };
        [count (_l get "points"), _ms]
    }, [_h]] call skd_fnc_on;
    ["the long loose rope's points, its worst frame's ms", _m] call skd_fnc_evidence;
    [_m select 1, "<", 2, "the loose rope's worst frame costs under 2 ms (PERF-02)"] call skd_fnc_expect;
    [{ deleteVehicle (_this select 0) }, [_h], "server"] call skd_fnc_cleanup;
}] call skd_fnc_step;
