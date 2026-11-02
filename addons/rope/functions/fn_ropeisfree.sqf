// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_ropeIsFree: whether nobody holds the rope. A null or dead holder counts as free, so a
// missed event never blocks a rope (C7).
#include "..\script_component.hpp"

params ["_anchor"];

private _holder = _anchor getVariable ["agh_holder", objNull];
isNull _holder || {!alive _holder}
