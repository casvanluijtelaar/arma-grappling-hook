// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [positionASL] call agh_fnc_seaTop: where the flight of a hook that touched there ended: straight above it on the
// surface of the sea for a position under it, else the position itself. A hook sinks through water, slowed and nearly
// straight down, so only its way to the surface is a flight (THR-03).
#include "..\script_component.hpp"

params ["_pos"];
if ((_pos select 2) < 0 && { getTerrainHeightASL _pos < 0 }) then { [_pos select 0, _pos select 1, 0] } else { _pos }
