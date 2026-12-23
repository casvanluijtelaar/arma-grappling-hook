// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// call agh_fnc_layTick, on the server, each frame while a hook's landing is in the queue (SPK-07): agh_lay_budget units
// of work, a unit being a ray with the script around it, go to the landings in the order they came. The count is fixed
// and not a time, as the game's clocks read no better than 1 ms after two hours. A hook with no lip near falls as a
// missed hook does (agh_fnc_missedHook) and is traced once it has not moved 1 cm for AGH_LAY_STILL s. The frame that
// puts a rope up traces no further. Where agh_lay_log is an array, a check's, each frame adds [ms of the trace, ms of
// the whole, units, landings in the queue, whether it let a hook fall, whether it put a rope up].
#include "..\script_component.hpp"

private _t0 = diag_tickTime;
private _left = agh_lay_budget;
private _over = [];
private _traced = 0;
private _units = 0;
private _fell = false;
private _placed = false;
private _at0 = count agh_lay_queue;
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
                if (time - (_l get "stillAt") >= AGH_LAY_STILL) then {
                    _l set ["rest", _p];
                    _l set ["stage", "trace"];
                };
            };
        };
    };
    if (_left > 0 && { (_l get "stage") in ["touch", "try", "trace"] }) then {
        private _t1 = diag_tickTime;
        private _took = [_l, _left] call agh_fnc_layAdvance;
        _traced = _traced + diag_tickTime - _t1;
        _units = _units + _took;
        _left = _left - _took;
        if ((_l get "stage") isEqualTo "done") then {
            [_l] call agh_fnc_layPlace;
            _over pushBack _l;
            _left = 0;
            _placed = true;
        };
    };
} forEach agh_lay_queue;
if (_over isNotEqualTo []) then { agh_lay_queue = agh_lay_queue select { private _l = _x; (_over findIf { _x isEqualRef _l }) < 0 } };
if (!isNil "agh_lay_log") then { agh_lay_log pushBack [_traced * 1000, (diag_tickTime - _t0) * 1000, _units, _at0, _fell, _placed] };
if (agh_lay_queue isEqualTo [] && { agh_lay_eh >= 0 }) then {
    removeMissionEventHandler ["EachFrame", agh_lay_eh];
    agh_lay_eh = -1;
};
