// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, itemClass, originASL, touchedASL, normal, arrival, object, source] call agh_fnc_layQueue, on the server,
// for a hook that may leave a rope (agh_fnc_layDecide): its landing goes into the queue of the laid rope
// (agh_fnc_layAdd). Returns the landing.
#include "..\script_component.hpp"

params ["_unit", "_item", "_origin", "_touched", "_normal", "_arrival", ["_object", objNull], ["_source", "thrown"]];
private _length = [agh_ropeLengthShort, agh_ropeLengthLong] select (getText (configFile >> "CfgMagazines" >> _item >> "agh_version") == "long");
private _l = [_origin, _touched, _normal, _arrival, _object, [agh_lay_spacing, _length] call agh_fnc_layOptions, _unit] call agh_fnc_layLanding;
[_l, _unit, _item, _source] call agh_fnc_layAdd
