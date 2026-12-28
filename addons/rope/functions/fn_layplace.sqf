// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [landing] call agh_fnc_layPlace, on the server: puts the rope of a landing that is done up (SPK-07): an agh_anchor at
// the hook that carries its corners, what is left over and its upright parts as one public variable, agh_lay_rope, and
// tells every machine to draw it from those (agh_fnc_layDraw). It has none of a rope's state of its own, is in no
// list of ropes and is not counted, so nobody is offered to get on it. The hook that fell goes. Raises on
// the server agh_decided, [unit, itemClass, "catch" | "rest", ""], a catch where it holds on an edge and a rest where it
// lies with none (THR-03), and agh_ropeLaid, [anchor, seconds since the hook caught or lay still]. Returns the anchor.
#include "..\script_component.hpp"

params ["_l"];
(_l get "result") params ["_corners", "_spare", "_parts"];
private _anchor = createVehicle ["agh_anchor", [0, 0, 0], [], 0, "CAN_COLLIDE"];
_anchor setPosASL (_corners select 0);
private _state = [_corners, _spare, _parts, _l get "caught"];
_anchor setVariable ["agh_lay_rope", _state, true];
_l set ["anchor", _anchor];
_l set ["laidAt", time];
private _holder = _l getOrDefault ["holder", objNull];
if (!isNull _holder) then { deleteVehicle _holder };
agh_lay_anchors pushBack _anchor;
["agh_lay_up", [_anchor, _state]] call CBA_fnc_globalEvent;
["agh_decided", [_l get "unit", _l get "item", ["rest", "catch"] select (_l get "caught"), ""]] call CBA_fnc_localEvent;
["agh_ropeLaid", [_anchor, time - (_l get (["landedAt", "stillAt"] select (_l getOrDefault ["dropped", false])))]] call CBA_fnc_localEvent;
_anchor
