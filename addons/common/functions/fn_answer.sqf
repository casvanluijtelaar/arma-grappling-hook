// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, kind, data] call agh_fnc_answer, on the server: sends the answer to a request to the machine where
// the unit is local, which runs agh_fnc_clAnswer. Kinds: "refused" (data: the reason), "granted" (data:
// [anchor, fromTop]), "onFoot" (data: [anchor, length], GUN-02), "climbOver" (data: [lipASL, endASL, inward]), "placed"
// and "retrieved" (data: the item class).
#include "..\script_component.hpp"

params ["_unit", "_kind", "_data"];

[_unit, _kind, _data] remoteExecCall ["agh_fnc_clAnswer", _unit];
