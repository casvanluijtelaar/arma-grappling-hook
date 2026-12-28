// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [itemClass, touchedASL, surfaceNormal] call agh_fnc_missedHook, on the server: a missed hook (PR-04 step 6,
// THR-03, C10), or the hook of a broken rope (ROPE-07): it falls from the touched surface (agh_fnc_hookFall) and lies
// where it comes to rest, flat on what it rests on (agh_fnc_hookRest). Raises agh_rope_missed on every machine,
// which hides it while the hook that touched is still drawn flying in (ROPE-11). Returns the holder.
#include "..\script_component.hpp"

params ["_item", "_pos", "_normal"];
private _holder = [_item, _pos, _normal] call agh_fnc_hookFall;
[_holder] call agh_fnc_hookRest;
["agh_rope_missed", [_holder]] call CBA_fnc_globalEvent;
_holder
