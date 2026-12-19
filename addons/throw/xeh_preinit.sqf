// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Pre-init on every machine: the loose ropes a machine with a player draws, by key, the next key, and the
// EachFrame handler that draws those that move, or -1 (ROPE-11, agh_fnc_looseStart).
#include "script_component.hpp"

agh_loose = createHashMap;
agh_loose_next = 0;
agh_loose_eh = -1;
