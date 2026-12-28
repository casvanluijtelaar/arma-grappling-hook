// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor, show] call agh_fnc_ropeShow, on a machine with a player: hides the rope this machine drew, with its bare hook,
// or shows it again. A rope that goes up where a hook came to rest waits hidden for the hook in flight to come in, so a
// player sees one hook and one rope in every frame (ROPE-11, agh_fnc_looseShow). While it is hidden the anchor's
// agh_ropeDrawn, the points the machine draws the rope through, is nil.
#include "..\script_component.hpp"

params ["_anchor", "_show"];
if (!hasInterface || { isNull _anchor }) exitWith {};
private _entry = agh_rope_drawn getOrDefault [netId _anchor, createHashMap];
if (count _entry == 0) exitWith {};
{ _x hideObject !_show } forEach ((_entry get "laid") + (_entry get "moving") + [_entry get "hook"]);
if (_show) then {
    // Drawn again where somebody is on it.
    _entry set ["part", -1];
    _anchor setVariable ["agh_ropeDrawn", [_anchor, []] call agh_fnc_ropePose];
} else {
    _anchor setVariable ["agh_ropeDrawn", nil];
};
