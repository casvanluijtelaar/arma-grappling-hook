// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// call agh_fnc_layTick, on the server, each frame while a hook's landing is in the queue (SPK-07). The landings are
// traced longest ready first, a hook that fell being ready once it lies, AGH_LAY_SLICE units of work at a time, a unit
// being about a ray with the script around it, until this frame's slices took agh_lay_ms ms; one more may begin just
// before that, so the frame's most is that and the dearest slice. diag_codePerformance times each slice, as
// diag_tickTime moves in steps of up to 1 ms; where it runs nothing, a unit counts as AGH_LAY_UNIT_MS. A hook with no
// lip near falls and slides (agh_fnc_hookFall) past what holds none (agh_fnc_layAside), where it
// touched and wherever it comes to lie. It lies still once it has not moved 1 cm for AGH_LAY_STILL s; its trace begins
// AGH_LAY_SETTLE s into that, is thrown away if the hook moves on, and leaves its rope only when the hook lies still. One
// that has not come to lie still within AGH_LAY_FALL_MAX s is taken to lie on what is straight below it then, so every
// hook leaves its rope. The frame that lets a hook fall or puts a rope up traces no further. Where agh_lay_log is an
// array, a check's, each frame adds [ms of the trace, units, landings in the queue, whether it let a hook fall,
// whether it put a rope up, ms of the frame before, the dearest slice as [ms, stage, phase], ms of making the hook
// that falls, ms of putting the rope up on the server].
#include "..\script_component.hpp"

private _left = agh_lay_ms;
private _over = [];
private _traced = 0;
private _dear = [0, "", ""];
private _units = 0;
private _fell = false;
private _placed = false;
private _made = 0;
private _put = 0;
private _at0 = count agh_lay_queue;
private _order = [];
{ _order pushBack [_x get "stillAt", _forEachIndex] } forEach agh_lay_queue;
_order sort true;
{
    private _l = _x;
    if ((_l get "stage") isEqualTo "fall") then {
        private _holder = _l get "holder";
        if (isNull _holder) then {
            // Something else took the hook: it leaves no rope, and none is counted.
            if (_l getOrDefault ["dropped", false]) exitWith {
                _over pushBack _l;
                agh_ropeCount = agh_ropeCount - 1;
                publicVariable "agh_ropeCount";
            };
            // The hook the server lets fall, made once in a frame.
            if (_left <= 0) exitWith {};
            private _make = {
                private _l = _this;
                private _n = _l get "normal";
                private _p = (_l get "touched") vectorAdd (if (vectorMagnitude _n > 0.5) then { (vectorNormalized _n) vectorMultiply 0.15 } else { [0, 0, 0.15] });
                // A touch in a seam, as between two stacked containers, can have its way out lead into the solid beside it:
                // that hook falls from in front of the seam, on the side it came from.
                private _front = (_l get "touched") vectorDiff ((vectorNormalized (_l get "toward")) vectorMultiply 0.3);
                private _from = [_front, _p] select (([_front, _p, _l get "ign", [], []] call agh_fnc_layPast) isEqualTo []);
                private _q = [_from, _l get "ign"] call agh_fnc_layAside;
                private _h = if (_q isEqualTo _p) then { ["", _l get "touched", _n] call agh_fnc_hookFall } else { ["", _q, [0, 0, 1]] call agh_fnc_hookFall };
                ["agh_rope_missed", [_h]] call CBA_fnc_globalEvent;
                _l set ["holder", _h];
            };
            if (isNil "agh_lay_log") then { _l call _make } else { _made = (diag_codePerformance [_make, _l, 1]) select 0 };
            _holder = _l get "holder";
            // Where no code can be timed, none ran.
            if (isNull _holder) then { _l call _make; _holder = _l get "holder" };
            _l set ["fellAt", time];
            _l set ["dropped", true];
            _l set ["seen", getPosASL _holder];
            _l set ["stillAt", time];
            _left = 0;
            _fell = true;
        } else {
            private _p = getPosASL _holder;
            if (time - (_l get "fellAt") > AGH_LAY_FALL_MAX) exitWith {
                private _under = [_p vectorAdd [0, 0, 0.3], _p vectorAdd [0, 0, -1000], _l get "ign", [], []] call agh_fnc_layPast;
                _l set ["rest", if (_under isEqualTo []) then { _p } else { _under select 0 }];
                _l set ["forced", true];
                _l set ["stillAt", time];
                _l set ["stage", "trace"];
            };
            if (_p distance (_l get "seen") > 0.01) then {
                _l set ["seen", _p];
                _l set ["stillAt", time];
            } else {
                if (time - (_l get "stillAt") >= AGH_LAY_SETTLE) then {
                    private _q = [_p, _l get "ign"] call agh_fnc_layAside;
                    if (_q isEqualTo _p) then {
                        _l set ["rest", _p];
                        _l set ["stage", "trace"];
                    } else {
                        _holder setPosASL _q;
                        _holder setVelocity [0, 0, -0.1];
                        _l set ["seen", _q];
                        _l set ["stillAt", time];
                    };
                };
            };
        };
    } else {
        private _holder = _l getOrDefault ["holder", objNull];
        if (!isNull _holder && { !(_l getOrDefault ["forced", false]) } && { getPosASL _holder distance (_l get "seen") > 0.01 }) then {
            _l set ["seen", getPosASL _holder];
            _l set ["stillAt", time];
            _l set ["trace", createHashMap];
            _l set ["result", []];
            _l set ["caught", false];
            _l set ["stage", "fall"];
        };
    };
    while { _left > 0 && { (_l get "stage") in ["touch", "above", "try", "trace"] } } do {
        private _on = [_l get "stage", (_l get "trace") getOrDefault ["phase", ""]];
        agh_lay_took = -1;
        private _ms = (diag_codePerformance [{ agh_lay_took = _this call agh_fnc_layAdvance }, [_l, AGH_LAY_SLICE], 1]) select 0;
        if (agh_lay_took < 0) then {
            agh_lay_took = [_l, AGH_LAY_SLICE] call agh_fnc_layAdvance;
            _ms = AGH_LAY_UNIT_MS * agh_lay_took;
        };
        _traced = _traced + _ms;
        _units = _units + agh_lay_took;
        _left = _left - _ms;
        if (_ms > (_dear select 0)) then { _dear = [_ms] + _on };
    };
    if (_left > 0 && { (_l get "stage") isEqualTo "done" } && { !(_l getOrDefault ["dropped", false]) || { time - (_l get "stillAt") >= AGH_LAY_STILL } }) then {
        if (isNil "agh_lay_log") then { [_l] call agh_fnc_layPlace } else {
            _put = (diag_codePerformance [{ _this call agh_fnc_layPlace }, [_l], 1]) select 0;
            if (isNil { _l get "anchor" }) then { [_l] call agh_fnc_layPlace };
        };
        _over pushBack _l;
        _left = 0;
        _placed = true;
    };
} forEach (_order apply { agh_lay_queue select (_x select 1) });
if (_over isNotEqualTo []) then { agh_lay_queue = agh_lay_queue select { private _l = _x; (_over findIf { _x isEqualRef _l }) < 0 } };
if (!isNil "agh_lay_log") then { agh_lay_log pushBack [_traced, _units, _at0, _fell, _placed, diag_deltaTime * 1000, _dear, _made, _put] };
if (agh_lay_queue isEqualTo [] && { agh_lay_eh >= 0 }) then {
    removeMissionEventHandler ["EachFrame", agh_lay_eh];
    agh_lay_eh = -1;
};
