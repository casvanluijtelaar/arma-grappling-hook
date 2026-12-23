// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [fromASL, toASL, ignore, solid, past] call agh_fnc_layPast: the first surface on the line that can hold a rope, or
// [], for a ray of the laid rope's trace (SPK-07, LAY_RAY) whose first surface is of an object the trace has not met
// or looks past. A rope lies on terrain and on what cannot move, as a hook holds on it (agh_fnc_isEdgeHost, ROPE-03
// part 3): not on a vehicle, a person, a missed hook, a tree, a bush or a fence, nor on the rope and bare hooks a
// machine draws or the game's own rope. Judges each object once a trace, into solid or past.
#include "..\script_component.hpp"

params ["_from", "_to", "_ign", "_solid", "_past"];
private _found = [];
{
    private _obj = _x select 2;
    if (!isNull _obj && { !(_obj in _solid) } && { !(_obj in _past) }) then {
        private _host = [_x select 3, _obj] select (isNull (_x select 3));
        private _holds = !(((getModelInfo _obj) select 0) in ["rope.p3d", "hook_bare.p3d", "hook_bare_fly.p3d"]) && { [_host] call agh_fnc_isEdgeHost };
        if (_holds) then { _solid pushBack _obj } else { _past pushBack _obj };
    };
    if (isNull _obj || { _obj in _solid }) exitWith { _found = _x };
} forEach (lineIntersectsSurfaces [_from, _to, _ign, objNull, true, 16, "GEOM", "VIEW"]);
_found
