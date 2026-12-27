// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [loose, rope, endASL] call agh_fnc_looseDrawn: where this machine draws the loose rope to start, ASL, or [] while it has
// drawn none (ROPE-11, US-076). The engine draws the rope's first segment from its own place on, some 0.1 s of the
// travel behind the end a script reads (ropeEndPosition), and catches up once the end stops. In the first frames of a
// rope it has no drawn place, which reads as the map's origin or, for a frame, as somewhere on the way from there: a
// first place is one no further behind the end than the end has gone since the hook left. Until then the last one
// stands, on the maker's machine the place the rope was made at, so the hook never goes back.
#include "..\script_component.hpp"

params ["_l", "_rope", "_endAt"];
private _seg = _l get "seg";
if (isNull _seg && { !isNull _rope }) then {
    _seg = (ropeSegments _rope) param [0, objNull];
    _l set ["seg", _seg];
};
if (!isNull _seg) then {
    private _at = getPosASLVisual _seg;
    private _far = [((_l get "origin") distance _endAt) + AGH_LOOSE_FIRST, AGH_LOOSE_DRAWN] select (_l get "drawnSeen");
    if ((_at distance _endAt) < _far) then {
        _l set ["drawn", _at];
        _l set ["drawnSeen", true];
    };
};
_l get "drawn"
