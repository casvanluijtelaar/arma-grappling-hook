// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [landing, budget] call agh_fnc_layAdvance: goes on with a landing (agh_fnc_layLanding) for about that many units of
// work and returns the units it took (SPK-07). It stops at the stages fall and done. The rules of the catch are
// SPK-11's: on a face, a lip up to the catch height above; on a top, a lip behind it within the catch depth, or twice
// that behind a railing; where the hook touched first, then once more where it lies still.
#include "..\script_component.hpp"
#include "..\lay_component.hpp"

params ["_l", "_budget"];
private _used = 0;
private _o = _l get "opts";
private _going = true;
while { _going && { _used < _budget } } do {
    switch (_l get "stage") do {
        case "touch": {
            private _object = _l get "object";
            _l set ["stage", "fall"];
            // What moves holds no hook, and one that hits it falls on to the ground.
            if (!isNull _object && { !([_object] call agh_fnc_isEdgeHost) }) exitWith { _used = _used + 1 };
            private _solid = _l get "solid";
            private _past = _l get "past";
            private _ign = _l get "ign";
            private _origin = _l get "origin";
            ([_l get "touched", _l get "toward", _solid, _past, _ign] call agh_fnc_layTouch) params ["_at", "_n", "_rays"];
            _used = _used + _rays;
            _l set ["rays", (_l get "rays") + _rays];
            if (_at isEqualTo []) exitWith {};
            private _nz = _n select 2;
            if (_nz >= (_o get "level")) exitWith {
                _l set ["trace", [_origin, _at vectorAdd [0, 0, 0.05], _l get "arc", _o, [], true, _solid, _past, _ign] call agh_fnc_layNew];
                _l set ["stage", "try"];
            };
            // A ceiling the hook hit from below is looked down on from just under it, and not from in it.
            if (_nz <= -0.5) then { private _arc = _l get "arc"; _arc set [1, (_arc select 1) - 0.05] };
            private _along = _at vectorDiff _origin;
            _along set [2, 0];
            if (vectorMagnitude _along < 0.01) exitWith {};
            _l set ["face", [_at, _n, vectorNormalized _along]];
            _l set ["stage", "above"];
        };
        case "above": {
            if (_used > 0 && { _used + LAY_UNITS_ABOVE > _budget }) exitWith { _going = false };
            private _solid = _l get "solid";
            private _past = _l get "past";
            private _ign = _l get "ign";
            private _origin = _l get "origin";
            (_l get "face") params ["_at", "_n", "_along"];
            _l set ["stage", "fall"];
            ([_at, _n, _origin, _along, _o, _solid, _past, _ign] call agh_fnc_layAbove) params ["_s", "_h", "_open", "_rays"];
            _used = _used + _rays;
            _l set ["rays", (_l get "rays") + _rays];
            if (_s < 0) exitWith {};
            _l set ["trace", [_origin, [(_origin select 0) + _open * (_along select 0), (_origin select 1) + _open * (_along select 1), _at select 2], _l get "arc", _o, [_s, _h], false, _solid, _past, _ign] call agh_fnc_layNew];
            _l set ["stage", "trace"];
        };
        case "try";
        case "trace": {
            private _trace = _l get "trace";
            if (count _trace == 0) then {
                _trace = [_l get "origin", (_l get "rest") vectorAdd [0, 0, 0.1], _l get "arc", _o, [], false, _l get "solid", _l get "past", _l get "ign"] call agh_fnc_layNew;
                _l set ["trace", _trace];
            };
            private _took = [_trace, _budget - _used] call agh_fnc_layStep;
            _used = _used + _took;
            if ((_trace get "phase") isNotEqualTo "done") exitWith { _going = false };
            _l set ["rays", (_l get "rays") + (_trace get "rays")];
            private _result = _trace get "result";
            if (_result isEqualTo []) exitWith {
                _l set ["trace", createHashMap];
                _l set ["stage", "fall"];
            };
            _l set ["result", _result];
            _l set ["caught", _trace get "caught"];
            _l set ["stage", "done"];
        };
        default { _going = false };
    };
};
_l set ["units", (_l get "units") + _used];
_used
