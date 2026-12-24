// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, itemClass, originASL, touchedASL, normal, arrival, object, source] call agh_fnc_layQueue, on the server, in
// place of the catch or miss of agh_fnc_landingDecide while agh_lay_live is on (SPK-07; off in every build): the
// landing of an accepted report goes into the queue of the laid rope, which gives the trace a fixed share of a frame
// for all hooks together, the longest ready first (agh_fnc_layTick). The queue's EachFrame handler runs only while a
// landing is in it (PERF-01).
#include "..\script_component.hpp"

params ["_unit", "_item", "_origin", "_touched", "_normal", "_arrival", ["_object", objNull], ["_source", "thrown"]];
private _length = [agh_ropeLengthShort, agh_ropeLengthLong] select (getText (configFile >> "CfgMagazines" >> _item >> "agh_version") == "long");
private _l = [_origin, _touched, _normal, _arrival, _object, [agh_lay_spacing, _length] call agh_fnc_layOptions, _unit] call agh_fnc_layLanding;
_l set ["item", _item];
_l set ["source", _source];
_l set ["holder", objNull];
_l set ["landedAt", time];
_l set ["stillAt", time];
_l set ["seen", _touched];
agh_lay_queue pushBack _l;
if (agh_lay_eh < 0) then { agh_lay_eh = addMissionEventHandler ["EachFrame", { call agh_fnc_layTick }] };
_l
