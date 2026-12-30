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
// The length, m, of a segment of the loose rope. The engine's own is 0.5 m: a flight with a 30 m rope beside 20 ropes that
// are up then takes 2.2 to 2.7 ms a frame, over PERF-02's 2.0 ms, and 1.3 to 1.9 ms at this length.
#define AGH_LOOSE_SEGMENT 1
// How far from its copy of a hook in flight, m, a machine that did not make the hook's rope looks for the rope's end:
// the maker's end reaches it metres behind, and a hook the maker steered may fly elsewhere on it.
#define AGH_LOOSE_FIND 50
// The engine draws a loose rope to start behind its end, some 0.1 s of the travel. A place further off than this, m, is none:
// a rope not yet drawn reads at the map's origin.
#define AGH_LOOSE_DRAWN 25
// The first place it is drawn to start at is no further behind its end than the end has gone since the hook left, and this, m.
#define AGH_LOOSE_FIRST 1
// The rope that went up is that of a hook drawn within this, m, of where the server says its hook touched
// (agh_fnc_looseLaid).
#define AGH_LOOSE_MINE 4
// Once the hook has touched, the drawn hook is at the rope's end within this, m, and is waited for at most this, s, by the
// missed hook or the rope that takes its place (ROPE-11).
#define AGH_LOOSE_JOINED 0.1
#define AGH_LOOSE_JOIN_WAIT 0.5
// How long, s, a missed hook the server just made is hidden for the hook in flight near it to take it as its own.
#define AGH_LOOSE_CLAIM 0.2
// A missed hook is at rest once slower than this, m/s, for AGH_HOOK_REST_TIME s.
#define AGH_HOOK_REST 0.05
#define AGH_HOOK_REST_TIME 0.5
// Whether a holder has nothing at all in it.
#define AGH_HOLDER_EMPTY(var1) (magazineCargo var1 isEqualTo [] && {itemCargo var1 isEqualTo []} && {weaponCargo var1 isEqualTo []} && {backpackCargo var1 isEqualTo []})
// The server hides a missed hook's holder its taker reports emptied (agh_fnc_srvTaken) only within this of the taker, m,
// as the game's Take reaches a few metres, and waits at most this, s, for its own copy of the holder to be empty.
#define AGH_TAKEN_REACH 6
#define AGH_TAKEN_WAIT 2
