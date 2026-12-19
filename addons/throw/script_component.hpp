// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
#define COMPONENT throw
#include "\z\agh\addons\main\script_mod.hpp"
#include "\z\agh\addons\main\script_macros.hpp"

// The loose rope (ROPE-11, C18). Each part falls from where its hook passed it under this gravity, m/s².
#define AGH_GRAVITY 9.81
// A missed hook at rest lies this far above the surface below it, m, its prongs on it (THR-03).
#define AGH_HOOK_LIE 0.06
// A loose rope whose hook has touched and that neither a rope nor a missed hook takes over within this, s, goes.
#define AGH_LOOSE_WAIT 5
// A missed hook is at rest once slower than this, m/s, for AGH_HOOK_REST_TIME s.
#define AGH_HOOK_REST 0.05
#define AGH_HOOK_REST_TIME 0.5
// A loose rope's stations lie this far apart along its hook's path, m, each piece between two drawn with two of the
// game's rope segments: half the stations of one a segment apart, which halves what a frame works out for a rope in
// flight (PERF-02, agh_fnc_loosePose).
#define AGH_LOOSE_STEP 0.6
// The most of the game's rope segments a loose rope draws again in one frame (PERF-02, agh_fnc_loosePose).
#define AGH_LOOSE_DRAW_MAX 12
// The most of a loose rope's coil objects moved down in one frame as the coil falls (PERF-02, agh_fnc_loosePose).
#define AGH_LOOSE_COIL_MAX 8
