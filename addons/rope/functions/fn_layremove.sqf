// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// call agh_fnc_layRemove, on the server: takes every laid rope of the spike down (SPK-07): the queue is emptied, the
// hooks still falling for it and the anchors go, and every machine deletes what it drew.
#include "..\script_component.hpp"

{ private _h = _x getOrDefault ["holder", objNull]; if (!isNull _h) then { deleteVehicle _h } } forEach agh_lay_queue;
agh_lay_queue = [];
{ deleteVehicle _x } forEach agh_lay_anchors;
agh_lay_anchors = [];
["agh_lay_clear", []] call CBA_fnc_globalEvent;
