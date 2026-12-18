// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The one EachFrame handler that steps every rope and loose rope this machine steps (C4, C18), while any of
// them is awake: each is stepped AGH_PHYS_RATE times a second, the time left over carried to the next frame, and
// on a machine with a player drawn after a frame that stepped it (agh_fnc_simDraw). A rope at rest is stepped no
// more, and with none awake the handler goes, so a rope at rest and nobody on it costs no per-frame script
// (PERF-01). Each entry keeps the ms it took, in all and in its dearest frame, and its frames and steps.
#include "..\script_component.hpp"

private _dt = diag_deltaTime min 0.25;
private _step = 1 / AGH_PHYS_RATE;
private _any = false;
private _gone = [];
{
    private _e = _y;
    if (_e get "awake") then {
        private _t0 = diag_tickTime;
        private _acc = ((_e get "acc") + _dt) min (4 * _step);
        private _state = "awake";
        private _stepped = false;
        while { _acc >= _step && { _state isEqualTo "awake" } } do {
            _acc = _acc - _step;
            _state = [_e] call agh_fnc_simStep;
            _stepped = true;
            _e set ["steps", (_e get "steps") + 1];
        };
        _e set ["acc", _acc];
        if (_state isEqualTo "gone") then { _gone pushBack _x } else {
            if (_stepped) then { [_e] call agh_fnc_simDraw } else {
                // Between two steps the rope still meets the hook this frame draws in flight, and the hip of the
                // holder, straight from the top (ROPE-11, ROPE-01).
                if (hasInterface) then { [_e] call agh_fnc_simFollow };
            };
            _e set ["awake", _state isEqualTo "awake"];
            _any = _any || { _state isEqualTo "awake" };
        };
        private _ms = 1000 * (diag_tickTime - _t0);
        _e set ["ms", (_e get "ms") + _ms];
        _e set ["msMost", (_e get "msMost") max _ms];
        _e set ["frames", (_e get "frames") + 1];
    };
} forEach agh_sim;
{ [_x] call agh_fnc_simRemove } forEach _gone;
if (!_any && { agh_sim_eh >= 0 }) then {
    removeMissionEventHandler ["EachFrame", agh_sim_eh];
    agh_sim_eh = -1;
};
