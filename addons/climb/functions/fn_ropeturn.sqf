// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, degrees] call agh_fnc_ropeTurn, on the climber's machine: turns the climber on the rope by degrees,
// clockwise seen from above (CLB-03). The climber hangs from the rope by the hip and turns round it there, where
// they hang. With their feet on the wall they turn as far to each side as a body does over feet that stay where they
// are, the hold's "turnMax" (agh_fnc_wallPose): over the last AGH_TURN_SOFT degrees before it a turn gives less the
// nearer it is, so it comes to rest there and stops at nothing hard, and a turn back is taken whole. Off the wall the
// climber turns all the way round; the keep-out leaves the body the room (agh_fnc_keepOut, CLB-14). Not on the
// grapple gun's line. Returns the turn now, in degrees from facing the face.
#include "..\script_component.hpp"

params ["_unit", "_deg"];
if (isNil "agh_climb_hold" || { (agh_climb_hold get "unit") isNotEqualTo _unit } || { agh_climb_hold getOrDefault ["line", false] }) exitWith { 0 };
private _turn = agh_climb_hold getOrDefault ["turn", 0];
private _max = agh_climb_hold getOrDefault ["turnMax", 180];
if (_max >= 180) then {
    // Kept between -180 and 180 degrees from facing the face.
    _turn = ((_turn + _deg + 540) mod 360) - 180;
} else {
    // The way the turn goes is positive below; what brings the climber nearer to facing the wall is taken whole.
    private _way = [1, -1] select (_deg < 0);
    private _at = _turn * _way;
    _deg = abs _deg;
    private _free = ((_max - AGH_TURN_SOFT) - _at) max 0 min _deg;
    _at = _at + _free;
    _deg = _deg - _free;
    if (_deg > 0 && { _at < _max }) then { _at = _max - (_max - _at) * exp (-_deg / AGH_TURN_SOFT) };
    _turn = _at * _way;
};
agh_climb_hold set ["turn", _turn];
_turn
