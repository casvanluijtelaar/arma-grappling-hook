// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
#define COMPONENT climb
#include "\z\agh\addons\main\script_mod.hpp"
#include "\z\agh\addons\main\script_macros.hpp"

// The climber's swing (CLB-14) and the values of spec/04-functional-requirements.md, section 1.
#define AGH_GRAVITY 9.81
#define AGH_DAMPING 0.6
// A ray from the line the climber hangs on starts this far along itself, clear of the held rope that hangs
// there (agh_fnc_keepOut, agh_fnc_wallDist).
#define AGH_ROPE_CLEAR 0.05
// A frame longer than this counts as this long (US-074).
#define AGH_MAX_STEP 0.05
#define AGH_KEEP_OUT 0.3
// How fast, m/s, the rope above a climber takes up what it is too long by as what they swing about changes (agh_fnc_swingStep).
#define AGH_TAKE_UP 2
// How far the climber's body reaches from the hip it hangs by, to every side: the keep-out is measured from here, so
// a climber at rest against a face has room for every turn (CLB-03, CLB-14). With the feet on the wall the legs
// span the keep-out as well.
#define AGH_BODY_REACH 0.4
// Half the width of a soldier's body, for the objects its body is in (agh_fnc_bodyPass).
#define AGH_BODY_HALF 0.25
// How far above and below the body its lines are cast for them, in metres, and how far across, in metres, or how long,
// in seconds, the surfaces they met are kept (agh_fnc_bodyPass).
#define AGH_PASS_AHEAD 3
#define AGH_PASS_ACROSS 0.05
#define AGH_PASS_EVERY 1
#define AGH_WALL_REACH 1.0
#define AGH_WALL_PUSH 4.9
#define AGH_PUSH_OFF 3.0
// The feet's brake on the face, per second, on the speed along it while neither walking the wall nor pushing off (CLB-11).
#define AGH_WALL_BRAKE 1.5
// A climber is at rest once their speed has stayed under AGH_REST_SPEED for AGH_REST_TIME.
#define AGH_REST_SPEED 0.05
#define AGH_REST_TIME 1
// A climber further than this, m, and their travel in the frame from where the last frame put them was moved by a mission,
// an admin or another mod, and is off the rope (agh_fnc_holdFrame, CLB-10).
#define AGH_MOVED_FAR 5
// The climber's machine looks for a top to step off onto at most this often (CLB-15), in seconds.
#define AGH_LOOK_EVERY 0.5
// The heights above the unit's origin, AGH_HIP_UP below the hip, at which the keep-out looks for surfaces: where
// the legs hang free, the seat and the head.
#define AGH_BODY_HEIGHTS [0.15, 0.9, 1.6]
// The one body height whose keep-out also casts the rays beside the step (agh_fnc_keepOut).
#define AGH_SIDE_RAYS_AT 0.9
// How far out from the face a climber with their feet on the wall is put as they go down, unconscious or dead, so the
// body the engine takes starts with its soles off the face (agh_fnc_holdEnd, CLB-05). Against a VR block, 0.1 m still
// threw the body off at 3.5 m/s and 0.15 m at 1 m/s; from 0.2 m it dropped straight down (M02-013).
#define AGH_DOWN_CLEAR 0.25
// A rope animation state the game has not reached this many seconds after the hold asked for it is put at once
// (agh_fnc_holdAnim).
#define AGH_ANIM_SETTLE 0.6
// One loop of the walk up or down the wall, two steps, takes AGH_ANIM_LOOP of rope, and one loop of the walk along it
// AGH_ANIM_SIDE_LOOP of wall; the walking states play at these paces, in hundredths of a loop a second, each the
// last times the square root of two, the walk along the wall at the third to the tenth (addons/anims,
// agh_fnc_holdAnim).
#define AGH_ANIM_LOOP 0.6
#define AGH_ANIM_SIDE_LOOP 0.4
#define AGH_ANIM_PACES ["013", "018", "025", "035", "050", "071", "100", "141", "200", "283"]
// The climber walks the wall, their feet on it, while the face is this near the hip and, holding on, they swing along
// it no faster than this, each [to start, to stop], and otherwise hangs with their legs free (agh_fnc_wallPose).
#define AGH_FEET_NEAR [0.9, 1.05]
#define AGH_FEET_SLIP [0.2, 0.4]
// With their feet on the wall the climber turns this many degrees to each side from facing it, as far as the hips
// and the spine turn a body over feet that stay where they are (CLB-03; TURN_MAX, tools/anim_poses.py), and the turn
// gives less and less over the last AGH_TURN_SOFT of them (agh_fnc_ropeTurn).
#define AGH_TURN_MAX 120
#define AGH_TURN_SOFT 15
// A climber turned further than that as their feet come to the wall is turned back to it: this share of what is over
// a second, no slower and no faster than these degrees a second (agh_fnc_wallPose).
#define AGH_TURN_BACK 8
#define AGH_TURN_BACK_MIN 30
#define AGH_TURN_BACK_MAX 240
// How the animations with the feet on the wall are laid out (tools/anim_poses.py, agh_fnc_turnPlace): the degrees
// between two frames of a still pose and between two rows of a walk or a weapon switch, the frames of a row of
// each, and the frames of a walk's loop.
#define AGH_TURN_FINE 5
#define AGH_TURN_ROW 10
#define AGH_WALK_ROW 16
#define AGH_WALK_LOOP 12
#define AGH_SWITCH_ROW 13
// A walk facing the wall plays its loop over and over, 33.25 loops in all, and is put back after this many
// (tools/anim_ahead.py, agh_fnc_turnPose).
#define AGH_AHEAD_LOOPS 33
// The soles of the poses on the wall are this far in front of the hip, and those of the push off's this far; the
// outer edge of the left boot is this far to the left of the hip and of the right one this far to the right
// (tools/anim_poses.py, agh_fnc_wallPose).
#define AGH_SOLES_OUT 0.71
// As the feet come to the wall, from hanging or from a push off, or leave it, the legs pass further out than where they
// stand: for this long, in seconds, the climber is drawn this much further out, in metres (US-072).
#define AGH_LAND_TIME 0.4
#define AGH_LAND_OUT 0.06
// And this much as a climber on the wall goes from one move to another, for a foot in the middle of its step.
#define AGH_LAND_STEP 0.02
#define AGH_SOLES_OUT_PUSH 0.87
// A face nearer the hip than the keep-out holds it, AGH_BODY_REACH + AGH_KEEP_OUT, by more than this, in metres, is one
// the body is already in, such as a ledge the posed rope runs through, and the climber is not drawn out of it
// (agh_fnc_wallPose, CLB-14). The margin takes up what the wall's two rays read nearer than the keep-out's on a face
// that is not upright.
#define AGH_IN_FACE 0.1
#define AGH_SOLES_LEFT 0.12
#define AGH_SOLES_RIGHT 0.38
// Degrees the climber turns on the rope for one unit of the game's mouse aim input, as a standing player turns
// (agh_fnc_ropeTurn, CLB-03).
#define AGH_TURN_GAIN 1.0
// How long after a shot the game's turn of the unit is taken as the shot's kick, not the player's turn, in seconds (CLB-03).
#define AGH_KICK_TIME 0.5
// The share of the swing's velocity the unit carries for other machines to draw it on by (agh_fnc_holdMove, MP-06).
#define AGH_DRAW_VEL 0.5
// A switch of state on the climber's own machine (switchMove) leaves every other machine drawing the climber falling
// from the first update of them it gets until the next, which the game sends only once the climber's move strays from
// what it sent: up to a second on the rope, and the whole drop to the ground at rest (docs/milestones/m06.md). In the
// frame of each such switch the unit carries this much more velocity upward, in metres a second, so the next update
// follows within a few frames and the fall stays at about 3 cm; 1 m/s left it at up to 0.1 m and 0.2 m/s near a
// second (agh_fnc_holdMove, agh_fnc_holdSwitch, MP-06).
#define AGH_NET_KICK 1.5
// The kick lasts this many frames after the frame of the switch. Given in that frame alone, the update it brings can
// leave once the kick is over, carrying the switch and no velocity to set right, and then no update follows it: at
// rest the other machines draw the climber falling to the ground from half a second after it and keep them there
// (backend/climb/US-057-watchers-see-a-climber-turn-on-the-wall, 3.0 m, now and then). Held this long, the update it
// brings carries the kick, and the one that sets the kick right follows within a few frames.
#define AGH_NET_KICK_FRAMES 3
// In a multiplayer game the climber's own machine switches the pose of a turn on the wall no more often than once in
// this many seconds, so each switch's kick has brought the next update before the next switch (agh_fnc_turnPose,
// MP-06). A walk's loop goes back at its end whatever the time.
#define AGH_SWITCH_GAP 0.15
// A still pose drawn for a turn within this many degrees of the climber's is kept, and a state facing the wall within
// it starts as the game plays it, with no switch (agh_fnc_turnPose, agh_fnc_holdAnim, MP-06): the feet then stand
// within 1.2 cm of where the pose for the very turn has them, at the 0.7 m the hip is off the wall.
#define AGH_TURN_NEAR 1
// The game's own states a climber leaves the rope in (agh_fnc_weaponMove), which the mod shows on other
// machines with its rope states (agh_fnc_animOk).
#define AGH_LEAVE_MOVES ["amovpercmstpsraswrfldnon", "amovpercmstpsraswpstdnon", "amovpercmstpsraswlnrdnon", "amovpercmstpsnonwnondnon", "amovpknlmstpsraswrfldnon", "amovpknlmstpsraswpstdnon", "amovpknlmstpsraswlnrdnon", "amovpknlmstpsnonwnondnon"]
// The top of a climber's head is this far above the hip they hang by, and a climb up stops with it this far below a
// surface over them, in metres (CLB-14, agh_fnc_swingStep).
#define AGH_HEAD_UP 0.8
#define AGH_HEAD_CLEAR 0.1
// Ground under a climber's feet is a surface within this of them, below (CLB-16).
#define AGH_FEET_GROUND 0.1
// The height of the game's standing soldier, for the room to stand up in (CLB-16), measured in M17
// (tests/backend/climb/CLB-08-the-room-fits-the-crouch).
#define AGH_STAND_HEIGHT 1.9
// How far out from the face the ground under a climber's feet goes on for them to stand on it (CLB-16).
#define AGH_FOOT_EDGE 0.15
// How far along the face either way the ground under a climber's feet goes on for them to stand on it (CLB-16): a
// soldier stood at the side edge of a floor, as a walk along the wall reaches it, falls past the edge into it.
#define AGH_FOOT_SIDE 0.25
