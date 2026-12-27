// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [loose, holder, anchor] call agh_fnc_looseShow: what takes the place of a hook that touched, the missed hook's holder or
// the rope that went up with the bare hook on its lip, is there: it is hidden on this machine until the drawn hook, which is
// some 0.1 s of its travel behind, has come to its rope's end (agh_fnc_looseFrame), so a player sees one hook fly in and
// stay and none jump ahead (ROPE-11, US-076). agh_fnc_looseShown shows it. Where this machine draws no hook, or has not
// yet drawn its rope, there is none to wait for, and nothing changes.
#include "..\script_component.hpp"

params ["_l", "_object", ["_anchor", objNull]];
if (isNull (_l get "hook") || { (_l get "drawn") isEqualTo [] } || { (_l get "showAt") >= 0 }) exitWith {};
if (!isNull _object) then { _object hideObject true };
[_anchor, false] call agh_fnc_ropeShow;
_l set ["shows", _object];
_l set ["anchor", _anchor];
_l set ["showAt", time];
_l set ["state", "joining"];
