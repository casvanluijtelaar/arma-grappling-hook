// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [topASL, bottomASL, toward, zRef, hit] call agh_fnc_edgeDown: the first surface on a ray straight down for the edge
// finder (agh_fnc_edgeRay), or []; hit, which may be left out, is what that ray met, where the caller cast it
// already. Where the ray meets nothing, or meets a surface more than 0.3 m below zRef,
// it may have gone down a gap narrower than 0.1 m in a surface: a seam between two roof panels, or a slot
// between a roof and an awning. The hook lies across such a gap (ROPE-03), so the rays 0.06 m to either side,
// across the walk and along it (toward, horizontal), are cast too: where both of a pair meet a surface that
// faces up, no more than 0.3 m apart and both above what the ray met, the ray returns the higher of the two.
#include "..\script_component.hpp"

params ["_a", "_b", "_u", ["_zRef", -1e6], ["_h", 0]];
if (_h isEqualType 0) then { _h = [_a, _b] call agh_fnc_edgeRay };
private _z = if (_h isEqualTo []) then { -1e6 } else { (_h select 0) select 2 };
if (_z >= _zRef - 0.3) exitWith { _h };
private _v = [-(_u select 1), _u select 0, 0];
private _res = _h;
{
    private _o = _x;
    private _h1 = [_a vectorAdd _o, _b vectorAdd _o] call agh_fnc_edgeRay;
    if (_h1 isNotEqualTo [] && { ((_h1 select 1) select 2) > 0 } && { ((_h1 select 0) select 2) > _z + 0.05 }) then {
        private _h2 = [_a vectorDiff _o, _b vectorDiff _o] call agh_fnc_edgeRay;
        if (_h2 isNotEqualTo [] && { ((_h2 select 1) select 2) > 0 } && { ((_h2 select 0) select 2) > _z + 0.05 } && { abs (((_h1 select 0) select 2) - ((_h2 select 0) select 2)) <= 0.3 }) then {
            private _hi = [_h2, _h1] select (((_h1 select 0) select 2) > ((_h2 select 0) select 2));
            private _p = +(_hi select 0);
            _p set [0, _a select 0];
            _p set [1, _a select 1];
            _res = [_p, _hi select 1, _hi select 2, _hi select 3];
        };
    };
    if (_res isNotEqualTo _h) exitWith {};
} forEach [_v vectorMultiply 0.06, _u vectorMultiply 0.06];
_res
