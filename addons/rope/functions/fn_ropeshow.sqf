// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor, show] call agh_fnc_ropeShow, on a machine with a player: hides the rope this machine drew, with the bare hook on
// its lip, or shows it again as it is drawn now. A rope that goes up where a hook caught waits hidden for the hook in
// flight to come in, so a player sees one hook and one rope in every frame (ROPE-11, agh_fnc_looseShow). While it is
// hidden the anchor's agh_ropeDrawn, the points the machine draws the rope through, is nil.
#include "..\script_component.hpp"

params ["_anchor", "_show"];
if (!hasInterface || { isNull _anchor }) exitWith {};
private _entry = agh_rope_drawn getOrDefault [netId _anchor, []];
if (_entry isEqualTo []) exitWith {};
_entry params ["", "_hangObjs", "_coilObjs", "", "_coil", "", "_hook"];
// What shows the hanging part now: the objects at rest, or those that stand in for them while the rope is held.
{ _x hideObject !_show } forEach (_hangObjs + [_hook]);
{ _x hideObject (!_show || { _forEachIndex >= _coil }) } forEach _coilObjs;
if (_show) then {
    if (isNil { _anchor getVariable "agh_ropeDrawn" }) then { _anchor setVariable ["agh_ropeDrawn", _anchor getVariable ["agh_rope_waiting", []]] };
    _anchor setVariable ["agh_rope_waiting", nil];
} else {
    _anchor setVariable ["agh_rope_waiting", _anchor getVariable ["agh_ropeDrawn", []]];
    _anchor setVariable ["agh_ropeDrawn", nil];
};
