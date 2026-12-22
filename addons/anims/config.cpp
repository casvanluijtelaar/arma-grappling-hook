// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The mod's own animation states (CLB-03, PLAT-04, docs/animations.md). Every state is a new state of the
// mod's own, agh_rope_*, with an actions class of its own: no state or actions class the game or AI use is
// changed, and no vanilla state connects to these, so only the mod's script enters them (switchMove),
// and the game's own moves cannot walk a climber out of them. Each plays an animation of the
// mod's own, data\*.rtm, which tools/make_anims.py makes from the Blender source source\agh_anims.blend.
// A state takes the game's settings of the move it is closest to, weapon and sights among them, and is never a
// ladder state (onLadder = 0), so the scroll menu works on the rope (CTL-02).
#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = "Grappling hooks: animations";
        units[] = {};
        weapons[] = {};
        requiredAddons[] = {"agh_main", "A3_Anims_F_Config_Sdr", "A3_Anims_F_Config_Sdr_WeaponSwitching"};
        AGH_PATCH_COMMON;
    };
};

// Every move a key or the game's AI asks for, sent to one state: in a rope state the player's movement keys,
// stance keys and the game's turns leave the climber where they are; the mod moves them (CLB-01, CLB-14).
#define AGH_STAY(state) \
    stop = state; default = state; stopRelaxed = state; FireNotPossible = state; CanNotMove = state; \
    WalkF = state; WalkLF = state; WalkRF = state; WalkL = state; WalkR = state; WalkLB = state; WalkRB = state; WalkB = state; \
    PlayerWalkF = state; PlayerWalkLF = state; PlayerWalkRF = state; PlayerWalkL = state; PlayerWalkR = state; PlayerWalkLB = state; PlayerWalkRB = state; PlayerWalkB = state; \
    SlowF = state; SlowLF = state; SlowRF = state; SlowL = state; SlowR = state; SlowLB = state; SlowRB = state; SlowB = state; \
    PlayerSlowF = state; PlayerSlowLF = state; PlayerSlowRF = state; PlayerSlowL = state; PlayerSlowR = state; PlayerSlowLB = state; PlayerSlowRB = state; PlayerSlowB = state; \
    FastF = state; FastLF = state; FastRF = state; FastL = state; FastR = state; FastLB = state; FastRB = state; FastB = state; \
    TactF = state; TactLF = state; TactRF = state; TactL = state; TactR = state; TactLB = state; TactRB = state; TactB = state; \
    PlayerTactF = state; PlayerTactLF = state; PlayerTactRF = state; PlayerTactL = state; PlayerTactR = state; PlayerTactLB = state; PlayerTactRB = state; PlayerTactB = state; \
    LimpF = state; LimpLF = state; LimpRF = state; LimpL = state; LimpR = state; LimpB = state; LimpLB = state; LimpRB = state; \
    EvasiveLeft = state; EvasiveRight = state; StartFreefall = state; \
    TurnL = state; TurnR = state; TurnLRelaxed = state; TurnRRelaxed = state; \
    Up = state; Down = state; Stand = state; Crouch = state; Lying = state; PlayerStand = state; PlayerCrouch = state; PlayerProne = state; \
    Combat = state; Civil = state; CivilLying = state; \
    weaponOn = state; weaponOff = state; SecondaryWeapon = state; Binoculars = state; binocOn = state; binocOff = state; \
    AdjustF = ""; AdjustB = ""; AdjustL = ""; AdjustR = ""; AdjustLF = ""; AdjustLB = ""; AdjustRF = ""; AdjustRB = ""; \
    GetOver = ""; Gear = ""; Diary = ""; putDown = ""; throwPrepare = ""; \
    ladderOff = state; ladderOffTop = state; ladderOffBottom = state; ladderOnDown = state; ladderOnUp = state

// One actions class a state: the state stays itself until the mod's script moves the climber on, and the actions
// for the primary weapon and the sidearm take the weapon up, through the mod's own switch states when one is in hand
// (CLB-03). The same for the ten paces of a walk.
#define AGH_ACTIONS(state,base) \
    class DOUBLES(state,actions): base { \
        AGH_STAY(QUOTE(state)); \
        PrimaryWeapon = "agh_rope_rfl"; \
        handGunOn = "agh_rope_pst"; \
    }
#define AGH_ACTIONS_BARE(state,base) class DOUBLES(state,actions): base { AGH_STAY(QUOTE(state)); }
#define AGH_ACTIONS_WALK(walk,base) \
    AGH_ACTIONS(DOUBLES(walk,013),base); \
    AGH_ACTIONS(DOUBLES(walk,018),base); \
    AGH_ACTIONS(DOUBLES(walk,025),base); \
    AGH_ACTIONS(DOUBLES(walk,035),base); \
    AGH_ACTIONS(DOUBLES(walk,050),base); \
    AGH_ACTIONS(DOUBLES(walk,071),base); \
    AGH_ACTIONS(DOUBLES(walk,100),base); \
    AGH_ACTIONS(DOUBLES(walk,141),base); \
    AGH_ACTIONS(DOUBLES(walk,200),base); \
    AGH_ACTIONS(DOUBLES(walk,283),base)
// The walk along the face takes the eight from the third on.
#define AGH_ACTIONS_SIDE(walk,base) \
    AGH_ACTIONS(DOUBLES(walk,025),base); \
    AGH_ACTIONS(DOUBLES(walk,035),base); \
    AGH_ACTIONS(DOUBLES(walk,050),base); \
    AGH_ACTIONS(DOUBLES(walk,071),base); \
    AGH_ACTIONS(DOUBLES(walk,100),base); \
    AGH_ACTIONS(DOUBLES(walk,141),base); \
    AGH_ACTIONS(DOUBLES(walk,200),base); \
    AGH_ACTIONS(DOUBLES(walk,283),base)

class CfgMovesBasic {
    class Actions {
        class LadderCivilActions;
        class LadderRifleActions;
        class RifleStandActions;
        class PistolStandActions;
        // On the rope with no weapon up; with the rifle in hand; with the sidearm in hand: the game's own fire,
        // sights and reload gestures of its standing states, holding still and moving alike (CLB-03).
        AGH_ACTIONS(agh_rope_hold,LadderCivilActions);
        AGH_ACTIONS(agh_rope_swing,LadderCivilActions);
        AGH_ACTIONS(agh_rope_swing_climb,LadderCivilActions);
        AGH_ACTIONS(agh_rope_swing_slide,LadderCivilActions);
        AGH_ACTIONS(agh_rope_slide,LadderCivilActions);
        AGH_ACTIONS(agh_rope_push,LadderCivilActions);
        AGH_ACTIONS(agh_rope_side,LadderCivilActions);
        AGH_ACTIONS_WALK(agh_rope_up,LadderCivilActions);
        AGH_ACTIONS_WALK(agh_rope_down,LadderCivilActions);
        AGH_ACTIONS_SIDE(agh_rope_side_left,LadderCivilActions);
        AGH_ACTIONS_SIDE(agh_rope_side_right,LadderCivilActions);
        AGH_ACTIONS_WALK(agh_rope_up_turned,LadderCivilActions);
        AGH_ACTIONS_WALK(agh_rope_down_turned,LadderCivilActions);
        AGH_ACTIONS_SIDE(agh_rope_side_left_turned,LadderCivilActions);
        AGH_ACTIONS_SIDE(agh_rope_side_right_turned,LadderCivilActions);
        AGH_ACTIONS(agh_rope_rfl,RifleStandActions);
        AGH_ACTIONS(agh_rope_swing_rfl,RifleStandActions);
        AGH_ACTIONS(agh_rope_swing_climb_rfl,RifleStandActions);
        AGH_ACTIONS(agh_rope_swing_slide_rfl,RifleStandActions);
        AGH_ACTIONS(agh_rope_slide_rfl,RifleStandActions);
        AGH_ACTIONS(agh_rope_push_rfl,RifleStandActions);
        AGH_ACTIONS(agh_rope_side_rfl,RifleStandActions);
        AGH_ACTIONS_WALK(agh_rope_up_rfl,RifleStandActions);
        AGH_ACTIONS_WALK(agh_rope_down_rfl,RifleStandActions);
        AGH_ACTIONS_SIDE(agh_rope_side_left_rfl,RifleStandActions);
        AGH_ACTIONS_SIDE(agh_rope_side_right_rfl,RifleStandActions);
        AGH_ACTIONS_WALK(agh_rope_up_rfl_turned,RifleStandActions);
        AGH_ACTIONS_WALK(agh_rope_down_rfl_turned,RifleStandActions);
        AGH_ACTIONS_SIDE(agh_rope_side_left_rfl_turned,RifleStandActions);
        AGH_ACTIONS_SIDE(agh_rope_side_right_rfl_turned,RifleStandActions);
        AGH_ACTIONS(agh_rope_pst,PistolStandActions);
        AGH_ACTIONS(agh_rope_swing_pst,PistolStandActions);
        AGH_ACTIONS(agh_rope_swing_climb_pst,PistolStandActions);
        AGH_ACTIONS(agh_rope_swing_slide_pst,PistolStandActions);
        AGH_ACTIONS(agh_rope_slide_pst,PistolStandActions);
        AGH_ACTIONS(agh_rope_push_pst,PistolStandActions);
        AGH_ACTIONS(agh_rope_side_pst,PistolStandActions);
        AGH_ACTIONS_WALK(agh_rope_up_pst,PistolStandActions);
        AGH_ACTIONS_WALK(agh_rope_down_pst,PistolStandActions);
        AGH_ACTIONS_SIDE(agh_rope_side_left_pst,PistolStandActions);
        AGH_ACTIONS_SIDE(agh_rope_side_right_pst,PistolStandActions);
        AGH_ACTIONS_WALK(agh_rope_up_pst_turned,PistolStandActions);
        AGH_ACTIONS_WALK(agh_rope_down_pst_turned,PistolStandActions);
        AGH_ACTIONS_SIDE(agh_rope_side_left_pst_turned,PistolStandActions);
        AGH_ACTIONS_SIDE(agh_rope_side_right_pst_turned,PistolStandActions);
        // Climbing up and down by the grapple gun's motor, the gun in hand (GUN-07).
        AGH_ACTIONS(agh_rope_swing_climb_gun,PistolStandActions);
        AGH_ACTIONS(agh_rope_motor,PistolStandActions);
        // Over the lip.
        AGH_ACTIONS_BARE(agh_rope_over,LadderCivilActions);
        AGH_ACTIONS_BARE(agh_rope_over_rfl,LadderRifleActions);
    };
};

// The rope states a state blends into: every state of the climber with the same weapon in hand, and
// holding still with none, which the way to another weapon's states goes through. The rifle's states and the
// sidearm's have no link to each other but the mod's switch states, so a switch always plays (CLB-03), holding still
// and moving; they blend in at once, where ConnectTo would wait for the end of a walk's loop. The game works out the ways
// between its states as it starts, and links from every state to every other made each start take minutes.
#define AGH_LINKS_COMMON \
    "Unconscious", 0.02, \
    "agh_rope_over", 0.1, \
    "agh_rope_over_rfl", 0.1, \
    "agh_rope_hold", 0.1
#define AGH_LINKS_NONE \
    AGH_LINKS_COMMON, \
    "agh_rope_rfl", 0.1, \
    "agh_rope_pst", 0.1, \
    "agh_rope_swing", 0.1, \
    "agh_rope_swing_climb", 0.1, \
    "agh_rope_swing_slide", 0.1, \
    "agh_rope_slide", 0.1, \
    "agh_rope_push", 0.1, \
    "agh_rope_side", 0.1, \
    "agh_rope_up_013", 0.1, \
    "agh_rope_up_018", 0.1, \
    "agh_rope_up_025", 0.1, \
    "agh_rope_up_035", 0.1, \
    "agh_rope_up_050", 0.1, \
    "agh_rope_up_071", 0.1, \
    "agh_rope_up_100", 0.1, \
    "agh_rope_up_141", 0.1, \
    "agh_rope_up_200", 0.1, \
    "agh_rope_up_283", 0.1, \
    "agh_rope_down_013", 0.1, \
    "agh_rope_down_018", 0.1, \
    "agh_rope_down_025", 0.1, \
    "agh_rope_down_035", 0.1, \
    "agh_rope_down_050", 0.1, \
    "agh_rope_down_071", 0.1, \
    "agh_rope_down_100", 0.1, \
    "agh_rope_down_141", 0.1, \
    "agh_rope_down_200", 0.1, \
    "agh_rope_down_283", 0.1, \
    "agh_rope_side_left_025", 0.1, \
    "agh_rope_side_left_035", 0.1, \
    "agh_rope_side_left_050", 0.1, \
    "agh_rope_side_left_071", 0.1, \
    "agh_rope_side_left_100", 0.1, \
    "agh_rope_side_left_141", 0.1, \
    "agh_rope_side_left_200", 0.1, \
    "agh_rope_side_left_283", 0.1, \
    "agh_rope_side_right_025", 0.1, \
    "agh_rope_side_right_035", 0.1, \
    "agh_rope_side_right_050", 0.1, \
    "agh_rope_side_right_071", 0.1, \
    "agh_rope_side_right_100", 0.1, \
    "agh_rope_side_right_141", 0.1, \
    "agh_rope_side_right_200", 0.1, \
    "agh_rope_side_right_283", 0.1
#define AGH_LINKS_RFL \
    AGH_LINKS_COMMON, \
    "agh_rope_rfl", 0.1, \
    "agh_rope_swing_rfl", 0.1, \
    "agh_rope_swing_climb_rfl", 0.1, \
    "agh_rope_swing_slide_rfl", 0.1, \
    "agh_rope_slide_rfl", 0.1, \
    "agh_rope_push_rfl", 0.1, \
    "agh_rope_side_rfl", 0.1, \
    "agh_rope_up_rfl_013", 0.1, \
    "agh_rope_up_rfl_018", 0.1, \
    "agh_rope_up_rfl_025", 0.1, \
    "agh_rope_up_rfl_035", 0.1, \
    "agh_rope_up_rfl_050", 0.1, \
    "agh_rope_up_rfl_071", 0.1, \
    "agh_rope_up_rfl_100", 0.1, \
    "agh_rope_up_rfl_141", 0.1, \
    "agh_rope_up_rfl_200", 0.1, \
    "agh_rope_up_rfl_283", 0.1, \
    "agh_rope_down_rfl_013", 0.1, \
    "agh_rope_down_rfl_018", 0.1, \
    "agh_rope_down_rfl_025", 0.1, \
    "agh_rope_down_rfl_035", 0.1, \
    "agh_rope_down_rfl_050", 0.1, \
    "agh_rope_down_rfl_071", 0.1, \
    "agh_rope_down_rfl_100", 0.1, \
    "agh_rope_down_rfl_141", 0.1, \
    "agh_rope_down_rfl_200", 0.1, \
    "agh_rope_down_rfl_283", 0.1, \
    "agh_rope_side_left_rfl_025", 0.1, \
    "agh_rope_side_left_rfl_035", 0.1, \
    "agh_rope_side_left_rfl_050", 0.1, \
    "agh_rope_side_left_rfl_071", 0.1, \
    "agh_rope_side_left_rfl_100", 0.1, \
    "agh_rope_side_left_rfl_141", 0.1, \
    "agh_rope_side_left_rfl_200", 0.1, \
    "agh_rope_side_left_rfl_283", 0.1, \
    "agh_rope_side_right_rfl_025", 0.1, \
    "agh_rope_side_right_rfl_035", 0.1, \
    "agh_rope_side_right_rfl_050", 0.1, \
    "agh_rope_side_right_rfl_071", 0.1, \
    "agh_rope_side_right_rfl_100", 0.1, \
    "agh_rope_side_right_rfl_141", 0.1, \
    "agh_rope_side_right_rfl_200", 0.1, \
    "agh_rope_side_right_rfl_283", 0.1
#define AGH_LINKS_PST \
    AGH_LINKS_COMMON, \
    "agh_rope_swing_climb_gun", 0.1, \
    "agh_rope_motor", 0.1, \
    "agh_rope_pst", 0.1, \
    "agh_rope_swing_pst", 0.1, \
    "agh_rope_swing_climb_pst", 0.1, \
    "agh_rope_swing_slide_pst", 0.1, \
    "agh_rope_slide_pst", 0.1, \
    "agh_rope_push_pst", 0.1, \
    "agh_rope_side_pst", 0.1, \
    "agh_rope_up_pst_013", 0.1, \
    "agh_rope_up_pst_018", 0.1, \
    "agh_rope_up_pst_025", 0.1, \
    "agh_rope_up_pst_035", 0.1, \
    "agh_rope_up_pst_050", 0.1, \
    "agh_rope_up_pst_071", 0.1, \
    "agh_rope_up_pst_100", 0.1, \
    "agh_rope_up_pst_141", 0.1, \
    "agh_rope_up_pst_200", 0.1, \
    "agh_rope_up_pst_283", 0.1, \
    "agh_rope_down_pst_013", 0.1, \
    "agh_rope_down_pst_018", 0.1, \
    "agh_rope_down_pst_025", 0.1, \
    "agh_rope_down_pst_035", 0.1, \
    "agh_rope_down_pst_050", 0.1, \
    "agh_rope_down_pst_071", 0.1, \
    "agh_rope_down_pst_100", 0.1, \
    "agh_rope_down_pst_141", 0.1, \
    "agh_rope_down_pst_200", 0.1, \
    "agh_rope_down_pst_283", 0.1, \
    "agh_rope_side_left_pst_025", 0.1, \
    "agh_rope_side_left_pst_035", 0.1, \
    "agh_rope_side_left_pst_050", 0.1, \
    "agh_rope_side_left_pst_071", 0.1, \
    "agh_rope_side_left_pst_100", 0.1, \
    "agh_rope_side_left_pst_141", 0.1, \
    "agh_rope_side_left_pst_200", 0.1, \
    "agh_rope_side_left_pst_283", 0.1, \
    "agh_rope_side_right_pst_025", 0.1, \
    "agh_rope_side_right_pst_035", 0.1, \
    "agh_rope_side_right_pst_050", 0.1, \
    "agh_rope_side_right_pst_071", 0.1, \
    "agh_rope_side_right_pst_100", 0.1, \
    "agh_rope_side_right_pst_141", 0.1, \
    "agh_rope_side_right_pst_200", 0.1, \
    "agh_rope_side_right_pst_283", 0.1

// Stamina on the rope is the game's own, through each state's stamina value, as on the ground and on a ladder
// (CLB-04, research/05-engine-player-on-rope.md, section 6): a negative value drains, a positive one recovers,
// 0 keeps it. Climbing up and down, walking the wall and a push off drain at half the rate of the game's sprint
// (AmovPercMevaSrasWrflDf, -1), the user's decision of 2026-12-16; holding on, still or swinging, with or
// without a weapon up, recovers as standing still does (1); sliding, the climb over and climbing up and down by
// the grapple gun's motor keep it (GUN-07). The game applies its load to these as it does to every state.
#define AGH_STAMINA_CLIMB -0.5
#define AGH_STAMINA_REST 1
#define AGH_STAMINA_KEEP 0

// How an animation is laid out, for the script that picks the place in it by the climber's turn from the wall
// (agh_fnc_turnPlace; tools/anim_poses.py, "turned", "rows" and "mixed"): the pose plays the same at every turn; a
// still pose at every turn; a walk, or half a weapon switch, with a row for every turn; a walk facing the wall, its
// loop over and over (tools/anim_ahead.py).
#define AGH_TURNS_NONE 0
#define AGH_TURNS_STILL 1
#define AGH_TURNS_WALK 2
#define AGH_TURNS_SWITCH 3
#define AGH_TURNS_AHEAD 4
// A still pose stays at the place the script picks: so slow that it does not move on by itself.
#define AGH_STILL 0.00001
// Each half of a weapon switch takes half a second: its animation is 324 frames long, and a row of it 11.
#define AGH_SWITCH_SPEED 0.0679

// A rope state: no idle variants, which are vanilla states, links only to the mod's own states, an animation of
// the mod's own, and not a ladder state. In every one the head follows the player's look, up and down and to the
// sides, climbing and sliding included, as Advanced Urban Rappelling's rappelling player looks round in states of
// the game's standing ones (CLB-03, research/01-advanced-grappling.md, section 8.10). Each has the game's collision
// shape of a man with no weapon: the shape of a man with the rifle up reaches past the muzzle, and the game would
// push a climber with their feet on the wall 9 cm off it in every frame. The mod's keep-out holds the climber off
// what is round them (CLB-14).
#define AGH_ROPE_STATE(state,anim,turns) \
    actions = QUOTE(DOUBLES(state,actions)); \
    file = QPATHTOF(data\anim.rtm); \
    onLadder = 0; \
    agh_turns = turns; \
    head = "headDefault"; \
    collisionShape = "A3\anims_f\Data\Geom\Sdr\Perc_Wnon.p3d"; \
    variantsPlayer[] = {}; \
    variantsAI[] = {""}; \
    equivalentTo = ""; \
    connectFrom[] = {}; \
    interpolateFrom[] = {}; \
    interpolateWith[] = {}

// A state of the same weapon in hand as hold, which it takes its links and its weapon's settings from. A state the
// game blends into goes on at the place in its animation of the state it blends from (interpolationRestart 0), so
// a walk goes on at the same step from one pace to another; a still pose starts at its first frame, facing the wall
// (interpolationRestart 1), where it stays as the climber faces the wall, so the climber's machine need not put it
// there, which every other machine would see as a fall (MP-06, docs/animations.md, "What other machines see of a
// put").
#define AGH_MOVE_FROM(state,hold,anim,tempo,drain,turns,restart) \
    class state: hold { \
        actions = QUOTE(DOUBLES(state,actions)); \
        file = QPATHTOF(data\anim.rtm); \
        speed = tempo; \
        stamina = drain; \
        agh_turns = turns; \
        interpolationRestart = restart; \
    }
#define AGH_MOVE(state,hold,anim,tempo,drain,turns) AGH_MOVE_FROM(state,hold,anim,tempo,drain,turns,0)
// The ten paces of a walk: the name gives the loops a second, in hundredths, each the last times the square root
// of two, and the state of the pace nearest the climber's speed plays (agh_fnc_holdAnim), so the feet keep their
// place on the wall (CLB-01). An animation is 33.25 loops long, so a state's speed is its pace over that. Each pace
// comes twice: facing the wall, agh_rope_<walk>_<pace>, which plays the loop facing the wall over and over
// (tools/anim_ahead.py) and goes on by itself, so the climber's machine puts it back only once in 33 loops; and
// turned from the wall, agh_rope_<walk>_turned_<pace>, whose animation has 25 rows of a loop and what follows on, one
// for each turn, and which the climber's machine puts back each loop (agh_fnc_turnPose). Every other machine draws a
// climber put back in their animation falling until its next update of them, so a walk facing the wall, the walk a
// climb or a walk along the wall mostly is, is put back so seldom (MP-06).
#define AGH_PACES(walk,hold,anim,turns)     AGH_MOVE(DOUBLES(walk,013),hold,anim,0.003759,AGH_STAMINA_CLIMB,turns);     AGH_MOVE(DOUBLES(walk,018),hold,anim,0.005317,AGH_STAMINA_CLIMB,turns);     AGH_MOVE(DOUBLES(walk,025),hold,anim,0.007519,AGH_STAMINA_CLIMB,turns);     AGH_MOVE(DOUBLES(walk,035),hold,anim,0.010635,AGH_STAMINA_CLIMB,turns);     AGH_MOVE(DOUBLES(walk,050),hold,anim,0.015038,AGH_STAMINA_CLIMB,turns);     AGH_MOVE(DOUBLES(walk,071),hold,anim,0.021266,AGH_STAMINA_CLIMB,turns);     AGH_MOVE(DOUBLES(walk,100),hold,anim,0.030075,AGH_STAMINA_CLIMB,turns);     AGH_MOVE(DOUBLES(walk,141),hold,anim,0.042532,AGH_STAMINA_CLIMB,turns);     AGH_MOVE(DOUBLES(walk,200),hold,anim,0.060150,AGH_STAMINA_CLIMB,turns);     AGH_MOVE(DOUBLES(walk,283),hold,anim,0.085064,AGH_STAMINA_CLIMB,turns)
#define AGH_PACES_SIDE(walk,hold,anim,turns)     AGH_MOVE(DOUBLES(walk,025),hold,anim,0.007519,AGH_STAMINA_CLIMB,turns);     AGH_MOVE(DOUBLES(walk,035),hold,anim,0.010635,AGH_STAMINA_CLIMB,turns);     AGH_MOVE(DOUBLES(walk,050),hold,anim,0.015038,AGH_STAMINA_CLIMB,turns);     AGH_MOVE(DOUBLES(walk,071),hold,anim,0.021266,AGH_STAMINA_CLIMB,turns);     AGH_MOVE(DOUBLES(walk,100),hold,anim,0.030075,AGH_STAMINA_CLIMB,turns);     AGH_MOVE(DOUBLES(walk,141),hold,anim,0.042532,AGH_STAMINA_CLIMB,turns);     AGH_MOVE(DOUBLES(walk,200),hold,anim,0.060150,AGH_STAMINA_CLIMB,turns);     AGH_MOVE(DOUBLES(walk,283),hold,anim,0.085064,AGH_STAMINA_CLIMB,turns)
#define AGH_WALK(walk,hold)     AGH_PACES(walk,hold,DOUBLES(walk,ahead),AGH_TURNS_AHEAD);     AGH_PACES(DOUBLES(walk,turned),hold,walk,AGH_TURNS_WALK)
#define AGH_WALK_SIDE(walk,hold)     AGH_PACES_SIDE(walk,hold,DOUBLES(walk,ahead),AGH_TURNS_AHEAD);     AGH_PACES_SIDE(DOUBLES(walk,turned),hold,walk,AGH_TURNS_WALK)
// What a climber does on the rope with one kind of weapon in hand, from how they hold still with it:
//   swing: hanging with no wall at the feet, the legs loose, a 2 s sway; _climb: the same while the climber moves
//   up or down, which takes the stamina of those moves (CLB-04);
//   slide and swing_slide: as a fast-roper slides, upright, the legs together round the rope below the hip and the
//   boots pressed in on it, off the wall, so one pose at every turn; push: the legs straight out at the wall;
//   side: holding still to the side against gravity, which drains as walking the wall does (CLB-11);
//   up, down, side_left, side_right: walking the wall, at its pace.

class CfgMovesMaleSdr: CfgMovesBasic {
    class States {
        class LadderCivilStatic;
        class LadderCivilTopOff;
        class LadderRifleTopOff;
        class AmovPercMstpSrasWrflDnon;
        class AmovPercMstpSrasWpstDnon;
        class AmovPercMstpSrasWrflDnon_AmovPercMstpSrasWpstDnon;
        class AmovPercMstpSrasWrflDnon_AmovPercMstpSrasWpstDnon_end;
        class AmovPercMstpSrasWpstDnon_AmovPercMstpSrasWrflDnon;
        class AmovPercMstpSrasWpstDnon_AmovPercMstpSrasWrflDnon_end;

        // HOLDING, AT_TOP and AT_END: hung by the hip, leant back from the rope, the feet on the wall. With no
        // weapon up, with the rifle up and with the sidearm up in both hands.
        class agh_rope_hold: LadderCivilStatic {
            AGH_ROPE_STATE(agh_rope_hold,agh_rope_hold,AGH_TURNS_STILL);
            speed = AGH_STILL;
            interpolationRestart = 1;
            stamina = AGH_STAMINA_REST;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_LINKS_NONE};
        };
        class agh_rope_rfl: AmovPercMstpSrasWrflDnon {
            AGH_ROPE_STATE(agh_rope_rfl,agh_rope_rfl,AGH_TURNS_STILL);
            speed = AGH_STILL;
            interpolationRestart = 1;
            stamina = AGH_STAMINA_REST;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_LINKS_RFL, "agh_rope_rfl_pst", 0.02};
        };
        class agh_rope_pst: AmovPercMstpSrasWpstDnon {
            AGH_ROPE_STATE(agh_rope_pst,agh_rope_pst,AGH_TURNS_STILL);
            speed = AGH_STILL;
            interpolationRestart = 1;
            stamina = AGH_STAMINA_REST;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_LINKS_PST, "agh_rope_pst_rfl", 0.02};
        };
        AGH_MOVE(agh_rope_swing,agh_rope_hold,agh_rope_swing,0.5,AGH_STAMINA_REST,AGH_TURNS_NONE);
        AGH_MOVE(agh_rope_swing_climb,agh_rope_hold,agh_rope_swing,0.5,AGH_STAMINA_CLIMB,AGH_TURNS_NONE);
        AGH_MOVE(agh_rope_swing_slide,agh_rope_hold,agh_rope_slide,AGH_STILL,AGH_STAMINA_KEEP,AGH_TURNS_NONE);
        AGH_MOVE(agh_rope_slide,agh_rope_hold,agh_rope_slide,AGH_STILL,AGH_STAMINA_KEEP,AGH_TURNS_NONE);
        AGH_MOVE_FROM(agh_rope_push,agh_rope_hold,agh_rope_push,AGH_STILL,AGH_STAMINA_CLIMB,AGH_TURNS_STILL,1);
        AGH_MOVE_FROM(agh_rope_side,agh_rope_hold,agh_rope_hold,AGH_STILL,AGH_STAMINA_CLIMB,AGH_TURNS_STILL,1);
        AGH_WALK(agh_rope_up,agh_rope_hold);
        AGH_WALK(agh_rope_down,agh_rope_hold);
        AGH_WALK_SIDE(agh_rope_side_left,agh_rope_hold);
        AGH_WALK_SIDE(agh_rope_side_right,agh_rope_hold);
        AGH_MOVE(agh_rope_swing_rfl,agh_rope_rfl,agh_rope_swing_rfl,0.5,AGH_STAMINA_REST,AGH_TURNS_NONE);
        AGH_MOVE(agh_rope_swing_climb_rfl,agh_rope_rfl,agh_rope_swing_rfl,0.5,AGH_STAMINA_CLIMB,AGH_TURNS_NONE);
        AGH_MOVE(agh_rope_swing_slide_rfl,agh_rope_rfl,agh_rope_slide_rfl,AGH_STILL,AGH_STAMINA_KEEP,AGH_TURNS_NONE);
        AGH_MOVE(agh_rope_slide_rfl,agh_rope_rfl,agh_rope_slide_rfl,AGH_STILL,AGH_STAMINA_KEEP,AGH_TURNS_NONE);
        AGH_MOVE_FROM(agh_rope_push_rfl,agh_rope_rfl,agh_rope_push_rfl,AGH_STILL,AGH_STAMINA_CLIMB,AGH_TURNS_STILL,1);
        AGH_MOVE_FROM(agh_rope_side_rfl,agh_rope_rfl,agh_rope_rfl,AGH_STILL,AGH_STAMINA_CLIMB,AGH_TURNS_STILL,1);
        AGH_WALK(agh_rope_up_rfl,agh_rope_rfl);
        AGH_WALK(agh_rope_down_rfl,agh_rope_rfl);
        AGH_WALK_SIDE(agh_rope_side_left_rfl,agh_rope_rfl);
        AGH_WALK_SIDE(agh_rope_side_right_rfl,agh_rope_rfl);
        AGH_MOVE(agh_rope_swing_pst,agh_rope_pst,agh_rope_swing_pst,0.5,AGH_STAMINA_REST,AGH_TURNS_NONE);
        AGH_MOVE(agh_rope_swing_climb_pst,agh_rope_pst,agh_rope_swing_pst,0.5,AGH_STAMINA_CLIMB,AGH_TURNS_NONE);
        AGH_MOVE(agh_rope_swing_slide_pst,agh_rope_pst,agh_rope_slide_pst,AGH_STILL,AGH_STAMINA_KEEP,AGH_TURNS_NONE);
        AGH_MOVE(agh_rope_slide_pst,agh_rope_pst,agh_rope_slide_pst,AGH_STILL,AGH_STAMINA_KEEP,AGH_TURNS_NONE);
        AGH_MOVE_FROM(agh_rope_push_pst,agh_rope_pst,agh_rope_push_pst,AGH_STILL,AGH_STAMINA_CLIMB,AGH_TURNS_STILL,1);
        AGH_MOVE_FROM(agh_rope_side_pst,agh_rope_pst,agh_rope_pst,AGH_STILL,AGH_STAMINA_CLIMB,AGH_TURNS_STILL,1);
        AGH_WALK(agh_rope_up_pst,agh_rope_pst);
        AGH_WALK(agh_rope_down_pst,agh_rope_pst);
        AGH_WALK_SIDE(agh_rope_side_left_pst,agh_rope_pst);
        AGH_WALK_SIDE(agh_rope_side_right_pst,agh_rope_pst);

        // Climbing up and down by the grapple gun's motor, the gun in hand, with no stamina (GUN-07): a pose of its own,
        // on the wall and off it alike, sat in the harness as a powered ascender's rider sits, the knees bent and the
        // feet hanging together either side of the rope, off the wall, so one pose at every turn.
        AGH_MOVE(agh_rope_swing_climb_gun,agh_rope_pst,agh_rope_motor,AGH_STILL,AGH_STAMINA_KEEP,AGH_TURNS_NONE);
        AGH_MOVE(agh_rope_motor,agh_rope_pst,agh_rope_motor,AGH_STILL,AGH_STAMINA_KEEP,AGH_TURNS_NONE);
        // CLIMBING_OVER: up over the lip into a crouch, as long as the mod's move over the lip, 1.2 s; it holds
        // its last frame until the move puts the climber in the game's crouch (agh_fnc_climbOverMove). Both hands
        // are on the lip, the rifle slung across the back.
        class agh_rope_over: LadderCivilTopOff {
            AGH_ROPE_STATE(agh_rope_over,agh_rope_over,AGH_TURNS_NONE);
            stamina = AGH_STAMINA_KEEP;
            speed = 0.833;
            looped = 0;
            ConnectTo[] = {};
            InterpolateTo[] = {"Unconscious", 0.02};
        };
        class agh_rope_over_rfl: LadderRifleTopOff {
            AGH_ROPE_STATE(agh_rope_over_rfl,agh_rope_over,AGH_TURNS_NONE);
            stamina = AGH_STAMINA_KEEP;
            speed = 0.833;
            looped = 0;
            ConnectTo[] = {};
            InterpolateTo[] = {"Unconscious", 0.02};
        };

        // The switches between the rifle and the sidearm, in the game's two parts of each (CLB-03).
        class agh_rope_rfl_pst: AmovPercMstpSrasWrflDnon_AmovPercMstpSrasWpstDnon {
            AGH_ROPE_STATE(agh_rope_pst,agh_rope_rfl_pst,AGH_TURNS_SWITCH);
            speed = AGH_SWITCH_SPEED;
            stamina = AGH_STAMINA_REST;
            ConnectTo[] = {"agh_rope_rfl_pst_end", 0.005};
            InterpolateTo[] = {"Unconscious", 0.02};
        };
        class agh_rope_rfl_pst_end: AmovPercMstpSrasWrflDnon_AmovPercMstpSrasWpstDnon_end {
            AGH_ROPE_STATE(agh_rope_pst,agh_rope_rfl_pst_end,AGH_TURNS_SWITCH);
            speed = AGH_SWITCH_SPEED;
            stamina = AGH_STAMINA_REST;
            ConnectTo[] = {"agh_rope_pst", 0.02};
            InterpolateTo[] = {"Unconscious", 0.02};
        };
        class agh_rope_pst_rfl: AmovPercMstpSrasWpstDnon_AmovPercMstpSrasWrflDnon {
            AGH_ROPE_STATE(agh_rope_rfl,agh_rope_pst_rfl,AGH_TURNS_SWITCH);
            speed = AGH_SWITCH_SPEED;
            stamina = AGH_STAMINA_REST;
            ConnectTo[] = {"agh_rope_pst_rfl_end", 0.02};
            InterpolateTo[] = {"Unconscious", 0.02};
        };
        class agh_rope_pst_rfl_end: AmovPercMstpSrasWpstDnon_AmovPercMstpSrasWrflDnon_end {
            AGH_ROPE_STATE(agh_rope_rfl,agh_rope_pst_rfl_end,AGH_TURNS_SWITCH);
            speed = AGH_SWITCH_SPEED;
            stamina = AGH_STAMINA_REST;
            ConnectTo[] = {"agh_rope_rfl", 0.02};
            InterpolateTo[] = {"Unconscious", 0.02};
        };
    };
};
