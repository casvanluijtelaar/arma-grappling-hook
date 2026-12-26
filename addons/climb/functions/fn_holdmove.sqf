// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, feetASL, dir, velocity] call agh_fnc_holdMove, on the climber's machine, each frame of a hold on a rope
// or a line (C3): puts the unit itself with its feet at feetASL, facing dir across the ground, upright, moving
// with velocity, with setVelocityTransformation. The unit hangs from nothing: a player attached to an object
// does not turn, aim the weapon, use the sights or reload by their own mouse and keys, and their scroll menu does
// not open (research/05-engine-player-on-rope.md, research/tests/weapons-on-rope), and Advanced Urban
// Rappelling, the way the user names for a player's weapons on a rope, moves its rappelling player itself each
// frame and attaches them to nothing (research/01-advanced-grappling.md, section 8.10; CLB-03, CTL-02).
// Returns the direction set, in degrees.
#include "..\script_component.hpp"

params ["_unit", "_feet", "_dir", "_vel"];
// Other machines draw the unit on by the velocity it carries until the next update; a share of the swing's
// velocity, AGH_DRAW_VEL, keeps them smooth along the swing and keeps them from drawing it far on ahead through
// a frame the climber's game holds (MP-06, US-074, SPK-08).
private _v = _vel vectorMultiply AGH_DRAW_VEL;
// From the frame of a switch of the unit's state for AGH_NET_KICK_FRAMES more, the kick that brings other machines
// an update carrying it and then the update after it at once, so they draw the unit falling for a few frames and not
// until an update that may never come at rest (agh_fnc_holdSwitch, AGH_NET_KICK, MP-06). The unit is put where it
// hangs all the same, and each frame puts it there again. The kick is the game's setVelocity: the velocity
// setVelocityTransformation gives brought no update at rest.
_unit setVelocityTransformation [_feet, _feet, _v, _v, _dir, _dir, [0, 0, 1], [0, 0, 1], 1];
if (diag_frameNo <= ((missionNamespace getVariable ["agh_climb_hold", createHashMap]) getOrDefault ["kickUntil", -1])) then {
    _unit setVelocity (_v vectorAdd [0, 0, AGH_NET_KICK]);
};
((_dir select 0) atan2 (_dir select 1) + 360) mod 360
