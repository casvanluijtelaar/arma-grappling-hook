// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
#define COMPONENT rope
#include "\z\agh\addons\main\script_mod.hpp"
#include "\z\agh\addons\main\script_macros.hpp"
// A hook that fell for the laid rope lies still once it has not moved 1 cm for this long, s (SPK-07, agh_fnc_layTick).
#define AGH_LAY_STILL 0.2
