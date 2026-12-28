// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [originASL, touchedASL, arrival, most] call agh_fnc_flightBack, on the server: the flight a landing report claims, run
// back from the touched point at the velocity it gives there, with no air friction (AUTH-03): [how near it passes the
// origin, m, the hook's speed there, m/s]. Only as far back as a hook that left at no more than most m/s can have flown.
// Its distance to the origin is least where the way to it stands square on the flight: found between two of 32 looks
// along the flight, and halved down to a hair, so a flight that passes the origin both on its way up and down is read at
// the nearer pass.
#include "..\script_component.hpp"

params ["_origin", "_touched", "_v", "_most"];
private _g = 9.8066;
private _e = _touched vectorDiff _origin;
private _at = { (_e vectorDiff (_v vectorMultiply _this)) vectorAdd [0, 0, -_g / 2 * _this * _this] };
// Below 0 while the flight, run back, still comes nearer to the origin.
private _away = { -((_this call _at) vectorDotProduct (_v vectorAdd [0, 0, _g * _this])) };
private _best = [vectorMagnitude _e, vectorMagnitude _v];
private _step = ((_most + abs (_v select 2)) / _g) / 32;
private _was = 0 call _away;
for "_i" from 1 to 32 do {
    private _t = _i * _step;
    private _is = _t call _away;
    if (_was < 0 && { _is >= 0 }) then {
        private _a = _t - _step;
        private _b = _t;
        for "_k" from 1 to 12 do {
            private _mid = (_a + _b) / 2;
            if ((_mid call _away) < 0) then { _a = _mid } else { _b = _mid };
        };
        private _gap = vectorMagnitude (_b call _at);
        if (_gap < (_best select 0)) then { _best = [_gap, vectorMagnitude (_v vectorAdd [0, 0, _g * _b])] };
    };
    _was = _is;
};
_best
