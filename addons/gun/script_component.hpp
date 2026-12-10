// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
#define COMPONENT gun
#include "\z\agh\addons\main\script_mod.hpp"
#include "\z\agh\addons\main\script_macros.hpp"

// A hook the server has seen fired and no report has answered within this many seconds is a miss beyond the
// maximum range: a lost report never leaves the gun out (GUN-06).
#define AGH_GUN_LOST 10
// The shot's sample: a vanilla file.
#define AGH_GUN_SHOT_SAMPLES {"A3\Sounds_F\weapons\Grenades\handgrenade_drops\handg_drop_Metal_1.wss", 1}
