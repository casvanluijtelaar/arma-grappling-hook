// @check SPK-07 Ropes laid over every target of ROPE-03, a balcony, a railing, a pitched roof, a tower on legs and a wall under 0.2 m, at three spacings: none through anything solid, hooks caught, climbers faced to the wall
// @tags backend backend-m14 backend-rope SPK-07 ROPE-10 ROPE-03 PERF-06
// @setups sp-cba dedicated-hc-cba
// @timeout 1800

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// SPK-07 step 4 (plan/implementation-plan.md, section 4). The same throws every run, computed (backend_lay, "throws" and
// "fly"), are laid by agh_fnc_layAdvance as the server's queue does, at 0.25, 0.5 and 1 m between rays. A throw is
// expected to catch where it is aimed at an edge the oracle found, touches the target within 0.6 m of its aim, the
// target is one a hook holds on, and nothing higher than the catch height stands between the touch and the lip (ROPE-03). The rock
// cliff is judged at its real lips, as ROPE-03 holds it to its bar there; the throws at its rough ones are told apart. What a rope passes through is kept with the object, its thickness and whether the
// trace looks past it (a fence, a tree, what moves); through a fence or a railing thinner than 0.1 m does not count.

call skd_lib_backend_lay;
private _objs = [];
private _throws = [];
["the targets and the throws at them", {
    _objs = [bk_lay get "targets"] call (bk_lay get "row");
    private _lips = [];
    private _on = [];
    {
        _x params ["_o", "_cls", "_target"];
        private _n = _forEachIndex;
        private _bare = false;
        isNil { _lips pushBack [_cls, ([_o] call (bk_lay get "lips")) apply { [((_x select 0) select 2) - getTerrainHeightASL (_x select 0), _x select 1] }] };
        _bare = ((_lips select -1) select 1) isEqualTo [];
        private _all = [_o] call (bk_lay get "throws");
        {
            _x params ["_from", "_aim", "_up", "_what", "_lip", "_yaw"];
            private _f = [];
            isNil { _f = [_from, _aim, _up] call (bk_lay get "fly") };
            if (_f isEqualTo []) then { continue };
            private _expect = !_bare && { _what != "over" } && { (_f select 0) distance _aim < 0.6 } && { (_f select 3) isEqualTo _o } && { [_o] call agh_fnc_isEdgeHost };
            private _rough = false;
            if (_expect) then {
                isNil {
                    if ([_from, _f] call (bk_lay get "runsOn")) then { _expect = false; _on pushBack [count _throws, _cls, _what, _lip, _yaw] };
                    if (_target == "rock cliff" && { !([_from, _aim, (([_o] call (bk_lay get "lips")) select _lip)] call (bk_lay get "realLip")) }) then { _rough = _expect; _expect = false };
                };
            };
            private _old = false;
            if (_expect || _rough) then { isNil { _old = ([_f select 0, _f select 2, _from, objNull, _f select 3] call agh_fnc_findEdge) select 0 } };
            _throws pushBack [_n, _from, _f, _what, _lip, _yaw, _expect, _old, _rough];
        } forEach _all;
    } forEach _objs;
    ["each target's lips: m above the ground, outward", _lips] call skd_fnc_evidence;
    ["aimed at an edge, but something higher than the catch height stands before it: throw, target, aim, lip, yaw", _on] call skd_fnc_evidence;
    ["throws", count _throws] call skd_fnc_evidence;
    [count _throws, ">=", 300, "at least 300 throws"] call skd_fnc_expect;
}] call skd_fnc_step;

// Every spacing is read before any is judged: [spacing, share of the ropes through something solid, share of the landings
// at an edge that catch, the same for today's edge check, facings more than 10 degrees off the nearest wall and off every wall within 0.1 m,
// upright parts, the kinds of target under 95%].
private _judged = [];
{
    private _spacing = _x;
    [format ["%1 m between rays", _spacing], {
        private _rows = _objs apply { [_x select 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] };
        private _through = [];
        private _wide = [];
        private _missed = [];
        private _off = [];
        private _noFace = [];
        private _bends = [0, 0, 0, 0, 0];
        private _sum = 0;
        private _most = [0, 0, ""];
        private _phases = createHashMap;
        private _units = [0, 0];
        private _unitMs = [0, 0];
        private _parts = 0;
        private _rocks = [0, 0, 0];
        private _fence = 0;
        private _fire = 0;
        {
            _x params ["_n", "_from", "_f", "_what", "_lip", "_yaw", "_expect", "_old", "_isRough"];
            private _id = _forEachIndex;
            isNil {
                ([_from, _f, _spacing] call (bk_lay get "lay")) params ["_l", "_ms", "_turns"];
                private _row = _rows select _n;
                private _add = { params ["_i", "_v"]; _row set [_i, (_row select _i) + _v] };
                [1, 1] call _add;
                (_l get "result") params [["_c", []], ["_spare", 0], ["_p", []]];
                if (_expect) then {
                    [2, 1] call _add;
                    if (_l get "caught") then { [3, 1] call _add } else { _missed pushBack [_id, (_rows select _n) select 0, _what, _lip, _yaw, _f select 0] };
                    if (_old) then { [4, 1] call _add };
                };
                if (_isRough) then { _rocks = [(_rocks select 0) + 1, (_rocks select 1) + parseNumber (_l get "caught"), (_rocks select 2) + parseNumber _old] };
                if (((_objs select _n) select 2) == "wire fence" && { _l get "caught" }) then { _fence = _fence + 1 };
                [5, _l get "rays"] call _add;
                _row set [6, (_row select 6) max (_l get "rays")];
                [7, _ms] call _add;
                _row set [8, (_row select 8) max _ms];
                {
                    _x params ["_on", "_u", "_t"];
                    if (_t > (_most select 0)) then { _most = [_t, _u, _on] };
                    private _sum = _phases getOrDefault [_on, [0, 0, 0], true];
                    _sum set [0, (_sum select 0) + _u];
                    _sum set [1, (_sum select 1) + _t];
                    _sum set [2, (_sum select 2) max _t];
                } forEach _turns;
                _units = [(_units select 0) + (_l get "units"), (_units select 1) max (_l get "units")];
                _unitMs = [(_unitMs select 0) + _ms, 0];
                { _sum = _sum + (_x select 0) + 2 * (_x select 1) + 3 * (_x select 2) - 3 * getTerrainHeightASL _x } forEach _c;
                private _t = [_c, _l get "past"] call (bk_lay get "through");
                private _solid = _t select { !(_x select 4) && { (_x select 3) < 0 || { (_x select 3) >= 0.1 } } };
                if (_t isNotEqualTo []) then {
                    [9, 1] call _add;
                    if (_solid isNotEqualTo []) then {
                        [10, 1] call _add;
                        _through pushBack [_id, (_rows select _n) select 0, _what, _lip, _yaw, _l get "caught", _solid apply { [_x select 0, _x select 2, _x select 3] }, _c];
                    } else {
                        private _thin = _t select 0;
                        _wide pushBack [_id, (_rows select _n) select 0, _what, _lip, _yaw, _thin select 2, _thin select 3, _thin select 4];
                    };
                };
                if (([_c, _l get "past", "FIRE"] call (bk_lay get "through")) findIf { !(_x select 4) } >= 0) then { _fire = _fire + 1 };
                {
                    _parts = _parts + 1;
                    ([_c, _x] call (bk_lay get "facingOff")) params ["_w", "_any"];
                    if (_w >= 0) then {
                        _off pushBack [_w, _any, _id, (_rows select _n) select 0, _what, _yaw, _x, _c select (_x select 0), _c select (_x select 1)];
                    } else { _noFace pushBack [_id, (_rows select _n) select 0, _x, _what] };
                } forEach _p;
                {
                    private _b = _x;
                    private _k = [10, 20, 45, 80, 181] findIf { _b < _x };
                    _bends set [_k, (_bends select _k) + 1];
                } forEach ([_c] call (bk_lay get "bends"));
            };
        } forEach _throws;
        _off sort false;
        private _wanted = 0;
        private _caught = 0;
        private _old = 0;
        { _wanted = _wanted + (_x select 2); _caught = _caught + (_x select 3); _old = _old + (_x select 4) } forEach _rows;
        ["target, throws, expected to catch, caught, caught by today's edge check, rays mean, rays most, trace ms mean, ms most, through anything, through something solid", _rows apply {
            private _r = +_x;
            private _k = 1 max (_r select 1);
            _r set [5, (_r select 5) / _k];
            _r set [7, (_r select 7) / _k];
            _r
        }] call skd_fnc_evidence;
        ["ropes through something solid: throw, target, aim, lip, yaw, caught, [where, model, thickness], corners", _through] call skd_fnc_evidence;
        ["ropes through a fence or something under 0.1 m: throw, target, aim, lip, yaw, model, thickness, looked past", _wide] call skd_fnc_evidence;
        ["expected to catch and did not: throw, target, aim, lip, yaw, touched", _missed] call skd_fnc_evidence;
        ["upright parts, those with no wall near them, the facings more than 10 degrees off", [_parts, _noFace, _off select { (_x select 0) > 10 }, { (_x select 0) <= 10 } count _off, count _off]] call skd_fnc_evidence;
        ["corners by the angle they turn: under 10, 20, 45, 80 and over", _bends] call skd_fnc_evidence;
        ["ropes that meet the fire geometry", _fire] call skd_fnc_evidence;
        ["landings at rough rock lips, not held to the bar: all, caught, today's edge check", _rocks] call skd_fnc_evidence;
        ["hooks at the wire fence that catch", _fence] call skd_fnc_evidence;
        [_fence, "==", 0, "no hook catches on the wire fence"] call skd_fnc_expect;
        ["units of work a rope mean and most, the dearest slice as ms, units and phase, microseconds a unit, ms a rope, the sum of all corners", [(_units select 0) / count _throws, _units select 1, _most, (_unitMs select 0) * 1000 / (_units select 0), (_unitMs select 0) / count _throws, _sum]] call skd_fnc_evidence;
        ["each phase: units, microseconds a unit, dearest slice ms", (keys _phases) apply { private _p = _phases get _x; [_x, _p select 0, (_p select 1) * 1000 / ((_p select 0) max 0.1), _p select 2] }] call skd_fnc_evidence;
        private _kinds = createHashMap;
        {
            private _k = (_objs select _forEachIndex) select 2;
            private _s = _kinds getOrDefault [_k, [0, 0, 0], true];
            { _s set [_forEachIndex, (_s select _forEachIndex) + _x] } forEach (_x select [2, 3]);
        } forEach _rows;
        private _shares = (keys _kinds) apply { (_kinds get _x) params ["_w", "_c", "_o"]; [_x, _w, _c / (_w max 1), _o / (_w max 1)] };
        ["each kind of target: landings at an edge, share caught, share today's edge check catches", _shares] call skd_fnc_evidence;
        _judged pushBack [_spacing, (count _through) / count _throws, _caught / (_wanted max 1), _old / (_wanted max 1), { (_x select 0) > 10 } count _off, { (_x select 1) > 10 } count _off, _parts, _shares select { (_x select 1) > 0 && { (_x select 2) < 0.95 } }];
    }] call skd_fnc_step;
} forEach [0.25, 0.5, 1];
["the bar of SPK-07 at every spacing", {
    ["spacing, share through something solid, share caught, today's edge check, facings over 10 degrees off the nearest wall, off every wall within 0.1 m, upright parts, kinds under 95%", _judged] call skd_fnc_evidence;
    // A bar the spike misses is a reading, reported with the result (docs/milestones/m14.md); what the mod's own spacing
    // holds is asserted, so that a change to the port that costs it shows.
    ["the spacings that miss a bar: through something solid, a kind of target under 95%, a facing off every wall within 0.1 m", [
        _judged select { (_x select 1) > 0.01 } apply { _x select 0 }, _judged select { (_x select 7) isNotEqualTo [] } apply { _x select 0 }, _judged select { (_x select 5) > 0 } apply { [_x select 0, _x select 5] }
    ]] call skd_fnc_evidence;
    private _own = _judged select { (_x select 0) == agh_lay_spacing };
    [count _own, "==", 1, "the mod's spacing was read"] call skd_fnc_expect;
    (_own select 0) params ["", "_solid", "", "", "", "_offAll", "", "_low"];
    [_solid, "<=", 0.01, "at most one rope in a hundred through something solid"] call skd_fnc_expect;
    [_low, "==", [], "at least 95% of the landings at an edge of every kind of target catch"] call skd_fnc_expect;
    [_offAll, "<=", 3, "no more upright parts face off every wall near them than the three of the result"] call skd_fnc_expect;
}] call skd_fnc_step;
