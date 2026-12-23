// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [corners, options] call agh_fnc_layLip: the lip a hook lying at the end of these corners is dragged back to, as an
// index into them, or -1 (lipBehind of the prototype, SPK-07). Corners are [s, height]: metres along the throw, and
// height. The values are ROPE-03's: the catch depth across a top, twice that behind a railing, the catch height, the
// drop.
#include "..\script_component.hpp"
#include "..\lay_component.hpp"

params ["_pts", "_o"];
private _catchHeight = _o get "catchHeight";
private _catchDepth = _o get "catchDepth";
private _drop = _o get "drop";
(_pts select -1) params ["_es", "_eh"];
private _steep = { (abs (((_pts select _this) select 1) - ((_pts select (_this - 1)) select 1))) > LAY_STEEP * (((_pts select _this) select 0) - ((_pts select (_this - 1)) select 0)) };
private _lip = -1;
for "_i" from (count _pts - 1) to 1 step -1 do {
    (_pts select _i) params ["_s", "_h"];
    private _below = (_pts select (_i - 1)) select 1;
    if (_below > _eh + _catchHeight || { _es - _s > 2 * _catchDepth }) exitWith {};
    if (_i call _steep && { _below <= _h }) then {
        private _foot = _i - 1;
        while { _foot > 0 && { _foot call _steep } && { ((_pts select (_foot - 1)) select 1) < ((_pts select _foot) select 1) } } do { _foot = _foot - 1 };
        if (_h - ((_pts select _foot) select 1) >= _drop) then {
            _lip = [-2, _i] select (_es - _s <= _catchDepth * ([1, 2] select (_h > _eh + 0.3)));
        };
    };
    if (_lip != -1) exitWith {};
};
_lip max -1
