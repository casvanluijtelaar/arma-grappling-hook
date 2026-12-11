// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] call agh_fnc_weaponKind: the kind of weapon the unit has in hand, "rfl" for its primary weapon,
// "pst" for its sidearm (the grapple gun among them), "lnr" for its launcher, "non" for none or binoculars
// (CLB-03, CLB-09).
#include "..\script_component.hpp"

params ["_unit"];
private _w = currentWeapon _unit;
switch (true) do {
    case (_w isEqualTo ""): { "non" };
    case (_w isEqualTo primaryWeapon _unit): { "rfl" };
    case (_w isEqualTo handgunWeapon _unit): { "pst" };
    case (_w isEqualTo secondaryWeapon _unit): { "lnr" };
    default { "non" };
}
