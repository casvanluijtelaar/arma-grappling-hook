// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// call agh_fnc_layTick, on the server, each frame while a hook's landing is in the queue (SPK-07). The landings are
// traced longest ready first, a hook that fell being ready once it lies, AGH_LAY_SLICE units of work at a time, a unit
// being about a ray with the script around it, until this frame's slices took agh_lay_ms ms; one more may begin just
// before that, so the frame's most is that and the dearest slice. diag_codePerformance times each slice, as
// diag_tickTime moves in steps of up to 1 ms; where it runs nothing, a unit counts as AGH_LAY_UNIT_MS. A hook with no
// lip near falls as a missed hook does (agh_fnc_missedHook). It lies still once it has not moved 1 cm for
// AGH_LAY_STILL s; its trace begins AGH_LAY_SETTLE s into that, is thrown away if the hook moves on, and leaves its rope
// only when the hook lies still. The frame that lets a hook fall or puts a rope up traces no further. Where agh_lay_log
// is an array, a check's, each frame adds [ms of the trace, units, landings in the queue, whether it let a hook fall,
// whether it put a rope up, ms of the frame before, the dearest slice as [ms, stage, phase]].
#include "..\script_component.hpp"

private _left = agh_lay_ms;
private _over = [];
private _traced = 0;
private _dear = [0, "", ""];
private _units = 0;
private _fell = false;
private _placed = false;
private _at0 = count agh_lay_queue;
private _order = [];
{ _order pushBack [_x get "stillAt", _forEachIndex] } forEach agh_lay_queue;
_order sort true;
{
    private _l = _x;
    if ((_l get "stage") isEqualTo "fall") then {
        private _holder = _l get "holder";
        if (isNull _holder) then {
            if (_l getOrDefault ["dropped", false]) exitWith { _over pushBack _l };
            // The hook the server lets fall, made once in a frame.
            if (_left <= 0) exitWith {};
            _holder = [_l get "item", _l get "touched", _l get "normal"] call agh_fnc_missedHook;
            _l set ["holder", _holder];
            _l set ["dropped", true];
            _l set ["seen", getPosASL _holder];
            _l set ["stillAt", time];
            _left = 0;
            _fell = true;
        } else {
            private _p = getPosASL _holder;
            if (_p distance (_l get "seen") > 0.01) then {
                _l set ["seen", _p];
                _l set ["stillAt", time];
            } else {
                if (time - (_l get "stillAt") >= AGH_LAY_SETTLE) then {
                    _l set ["rest", _p];
                    _l set ["stage", "trace"];
                };
            };
        };
    } else {
        private _holder = _l getOrDefault ["holder", objNull];
        if (!isNull _holder && { getPosASL _holder distance (_l get "seen") > 0.01 }) then {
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
        [_l] call agh_fnc_layPlace;
        _over pushBack _l;
        _left = 0;
        _placed = true;
    };
} forEach (_order apply { agh_lay_queue select (_x select 1) });
if (_over isNotEqualTo []) then { agh_lay_queue = agh_lay_queue select { private _l = _x; (_over findIf { _x isEqualRef _l }) < 0 } };
if (!isNil "agh_lay_log") then { agh_lay_log pushBack [_traced, _units, _at0, _fell, _placed, diag_deltaTime * 1000, _dear] };
if (agh_lay_queue isEqualTo [] && { agh_lay_eh >= 0 }) then {
    removeMissionEventHandler ["EachFrame", agh_lay_eh];
    agh_lay_eh = -1;
};
