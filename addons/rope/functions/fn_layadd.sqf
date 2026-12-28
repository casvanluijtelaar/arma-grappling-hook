// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [landing, unit, itemClass, source] call agh_fnc_layAdd, on the server: counts the rope the landing will leave (CFG-03)
// and puts it in the queue of the laid rope, which gives the trace a fixed share of a frame for all hooks together, the
// longest ready first (agh_fnc_layTick). The queue's EachFrame handler runs only while a landing is in it (PERF-01).
// Returns the landing.
#include "..\script_component.hpp"

params ["_l", "_unit", "_item", "_source"];
_l set ["unit", _unit];
_l set ["item", _item];
_l set ["source", _source];
_l set ["holder", objNull];
_l set ["landedAt", time];
_l set ["stillAt", time];
_l set ["seen", _l get "touched"];
agh_ropeCount = agh_ropeCount + 1;
publicVariable "agh_ropeCount";
agh_lay_queue pushBack _l;
if (agh_lay_eh < 0) then { agh_lay_eh = addMissionEventHandler ["EachFrame", { call agh_fnc_layTick }] };
_l
