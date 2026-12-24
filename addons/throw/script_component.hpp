// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
#define COMPONENT throw
#include "\z\agh\addons\main\script_mod.hpp"
#include "\z\agh\addons\main\script_macros.hpp"

// The loose rope (ROPE-11, C18). One whose hook has touched and that neither a rope nor a missed hook takes over
// within this, s, goes.
#define AGH_LOOSE_WAIT 5
// The rope's end is held this far, m, behind the hook in flight, along its travel: a shell the game ends on the first thing
// it touches, and the game's rope is a thing it touches, so the hook never meets its own rope.
#define AGH_LOOSE_BACK 0.3
// How far from its copy of a hook in flight, m, a machine that did not make the hook's rope looks for the rope's end:
// the maker's end reaches it metres behind, and a hook the maker steered may fly elsewhere on it.
#define AGH_LOOSE_FIND 50
// A missed hook is at rest once slower than this, m/s, for AGH_HOOK_REST_TIME s.
#define AGH_HOOK_REST 0.05
#define AGH_HOOK_REST_TIME 0.5
