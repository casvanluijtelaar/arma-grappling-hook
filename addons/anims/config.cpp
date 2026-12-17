// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The mod's own animation states (CLB-03, PLAT-04, docs/animations.md). Every state is a new state of the
// mod's own, agh_rope_*, with an actions class of its own: no state or actions class the game or AI use is
// changed, and no vanilla state connects to these, so only the mod's script enters them (switchMove,
// playMoveNow), and the game's own moves cannot walk a climber out of them. Each plays an animation of the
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
// The walk along the face takes the seven in the middle.
#define AGH_ACTIONS_SIDE(walk,base) \
    AGH_ACTIONS(DOUBLES(walk,025),base); \
    AGH_ACTIONS(DOUBLES(walk,035),base); \
    AGH_ACTIONS(DOUBLES(walk,050),base); \
    AGH_ACTIONS(DOUBLES(walk,071),base); \
    AGH_ACTIONS(DOUBLES(walk,100),base); \
    AGH_ACTIONS(DOUBLES(walk,141),base); \
    AGH_ACTIONS(DOUBLES(walk,200),base)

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
        // Over the lip, and riding the grapple gun's line, which takes no weapon (GUN-02).
        AGH_ACTIONS_BARE(agh_rope_over,LadderCivilActions);
        AGH_ACTIONS_BARE(agh_rope_over_rfl,LadderRifleActions);
        AGH_ACTIONS_BARE(agh_rope_line,LadderCivilActions);
    };
};

// The rope states a state blends into (playMoveNow): every state of the climber with the same weapon in hand, and
// holding still with none, which the way to another weapon's states goes through. The rifle's states and the
// sidearm's have no link to each other but the mod's switch states, so a switch always plays (CLB-03), holding still
// and moving; they blend in at once, where ConnectTo would wait for the end of a walk's loop. The game works out the ways
// between its states as it starts, and links from every state to every other made each start take minutes.
#define AGH_LINKS_COMMON \
    "Unconscious", 0.02, \
    "agh_rope_line", 0.1, \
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
    "agh_rope_side_right_025", 0.1, \
    "agh_rope_side_right_035", 0.1, \
    "agh_rope_side_right_050", 0.1, \
    "agh_rope_side_right_071", 0.1, \
    "agh_rope_side_right_100", 0.1, \
    "agh_rope_side_right_141", 0.1, \
    "agh_rope_side_right_200", 0.1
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
    "agh_rope_side_right_rfl_025", 0.1, \
    "agh_rope_side_right_rfl_035", 0.1, \
    "agh_rope_side_right_rfl_050", 0.1, \
    "agh_rope_side_right_rfl_071", 0.1, \
    "agh_rope_side_right_rfl_100", 0.1, \
    "agh_rope_side_right_rfl_141", 0.1, \
    "agh_rope_side_right_rfl_200", 0.1
#define AGH_LINKS_PST \
    AGH_LINKS_COMMON, \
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
    "agh_rope_side_right_pst_025", 0.1, \
    "agh_rope_side_right_pst_035", 0.1, \
    "agh_rope_side_right_pst_050", 0.1, \
    "agh_rope_side_right_pst_071", 0.1, \
    "agh_rope_side_right_pst_100", 0.1, \
    "agh_rope_side_right_pst_141", 0.1, \
    "agh_rope_side_right_pst_200", 0.1

// Stamina on the rope is the game's own, through each state's stamina value, as on the ground and on a ladder
// (CLB-04, research/05-engine-player-on-rope.md, section 6): a negative value drains, a positive one recovers,
// 0 keeps it. Climbing up and down, walking the wall and a push off drain at half the rate of the game's sprint
// (AmovPercMevaSrasWrflDf, -1), the user's decision of 2026-12-16; holding on, still or swinging, with or
// without a weapon up, recovers as standing still does (1); sliding, the climb over and the grapple gun's line
// keep it (GUN-07). The game applies its load to these as it does to every state.
#define AGH_STAMINA_CLIMB -0.5
#define AGH_STAMINA_REST 1
#define AGH_STAMINA_KEEP 0

// A rope state: no idle variants, which are vanilla states, links only to the mod's own states, an animation of
// the mod's own, and not a ladder state. In every one the head follows the player's look, up and down and to the
// sides, climbing and sliding included, as Advanced Urban Rappelling's rappelling player looks round in states of
// the game's standing ones (CLB-03, research/01-advanced-grappling.md, section 8.10). Each has the game's collision
// shape of a man with no weapon: the shape of a man with the rifle up reaches past the muzzle, and the game would
// push a climber with their feet on the wall 9 cm off it in every frame. The mod's keep-out holds the climber off
// what is round them (CLB-14).
#define AGH_ROPE_STATE(state,anim) \
    actions = QUOTE(DOUBLES(state,actions)); \
    file = QPATHTOF(data\anim.rtm); \
    onLadder = 0; \
    head = "headDefault"; \
    collisionShape = "A3\anims_f\Data\Geom\Sdr\Perc_Wnon.p3d"; \
    variantsPlayer[] = {}; \
    variantsAI[] = {""}; \
    equivalentTo = ""; \
    connectFrom[] = {}; \
    interpolateFrom[] = {}; \
    interpolateWith[] = {}

// A state of the same weapon in hand as hold, which it takes its links and its weapon's settings from.
#define AGH_MOVE(state,hold,anim,tempo,drain) \
    class state: hold { \
        actions = QUOTE(DOUBLES(state,actions)); \
        file = QPATHTOF(data\anim.rtm); \
        speed = tempo; \
        stamina = drain; \
    }
// The ten paces of a walk: the name gives the loops a second, in hundredths, each the last times the square root
// of two, and the state of the pace nearest the climber's speed plays (agh_fnc_holdAnim), so the feet keep their
// place on the wall (CLB-01).
#define AGH_WALK(walk,hold) \
    AGH_MOVE(DOUBLES(walk,013),hold,walk,0.125,AGH_STAMINA_CLIMB); \
    AGH_MOVE(DOUBLES(walk,018),hold,walk,0.1768,AGH_STAMINA_CLIMB); \
    AGH_MOVE(DOUBLES(walk,025),hold,walk,0.25,AGH_STAMINA_CLIMB); \
    AGH_MOVE(DOUBLES(walk,035),hold,walk,0.3536,AGH_STAMINA_CLIMB); \
    AGH_MOVE(DOUBLES(walk,050),hold,walk,0.5,AGH_STAMINA_CLIMB); \
    AGH_MOVE(DOUBLES(walk,071),hold,walk,0.7071,AGH_STAMINA_CLIMB); \
    AGH_MOVE(DOUBLES(walk,100),hold,walk,1.0,AGH_STAMINA_CLIMB); \
    AGH_MOVE(DOUBLES(walk,141),hold,walk,1.4142,AGH_STAMINA_CLIMB); \
    AGH_MOVE(DOUBLES(walk,200),hold,walk,2.0,AGH_STAMINA_CLIMB); \
    AGH_MOVE(DOUBLES(walk,283),hold,walk,2.8284,AGH_STAMINA_CLIMB)
#define AGH_WALK_SIDE(walk,hold) \
    AGH_MOVE(DOUBLES(walk,025),hold,walk,0.25,AGH_STAMINA_CLIMB); \
    AGH_MOVE(DOUBLES(walk,035),hold,walk,0.3536,AGH_STAMINA_CLIMB); \
    AGH_MOVE(DOUBLES(walk,050),hold,walk,0.5,AGH_STAMINA_CLIMB); \
    AGH_MOVE(DOUBLES(walk,071),hold,walk,0.7071,AGH_STAMINA_CLIMB); \
    AGH_MOVE(DOUBLES(walk,100),hold,walk,1.0,AGH_STAMINA_CLIMB); \
    AGH_MOVE(DOUBLES(walk,141),hold,walk,1.4142,AGH_STAMINA_CLIMB); \
    AGH_MOVE(DOUBLES(walk,200),hold,walk,2.0,AGH_STAMINA_CLIMB)
// What a climber does on the rope with one kind of weapon in hand, from how they hold still with it:
//   swing: hanging with no wall at the feet, the legs loose, a 2 s sway; _climb and _slide: the same while the
//   climber moves up or down, or slides, which takes the stamina of those moves (CLB-04);
//   slide: sat back with the feet brushing down the wall; push: the legs straight out at the wall;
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
            AGH_ROPE_STATE(agh_rope_hold,agh_rope_hold);
            stamina = AGH_STAMINA_REST;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_LINKS_NONE};
        };
        class agh_rope_rfl: AmovPercMstpSrasWrflDnon {
            AGH_ROPE_STATE(agh_rope_rfl,agh_rope_rfl);
            stamina = AGH_STAMINA_REST;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_LINKS_RFL, "agh_rope_rfl_pst", 0.02};
        };
        class agh_rope_pst: AmovPercMstpSrasWpstDnon {
            AGH_ROPE_STATE(agh_rope_pst,agh_rope_pst);
            stamina = AGH_STAMINA_REST;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_LINKS_PST, "agh_rope_pst_rfl", 0.02};
        };
        AGH_MOVE(agh_rope_swing,agh_rope_hold,agh_rope_swing,0.5,AGH_STAMINA_REST);
        AGH_MOVE(agh_rope_swing_climb,agh_rope_hold,agh_rope_swing,0.5,AGH_STAMINA_CLIMB);
        AGH_MOVE(agh_rope_swing_slide,agh_rope_hold,agh_rope_swing,0.5,AGH_STAMINA_KEEP);
        AGH_MOVE(agh_rope_slide,agh_rope_hold,agh_rope_slide,0.5,AGH_STAMINA_KEEP);
        AGH_MOVE(agh_rope_push,agh_rope_hold,agh_rope_push,0.5,AGH_STAMINA_CLIMB);
        AGH_MOVE(agh_rope_side,agh_rope_hold,agh_rope_hold,0.5,AGH_STAMINA_CLIMB);
        AGH_WALK(agh_rope_up,agh_rope_hold);
        AGH_WALK(agh_rope_down,agh_rope_hold);
        AGH_WALK_SIDE(agh_rope_side_left,agh_rope_hold);
        AGH_WALK_SIDE(agh_rope_side_right,agh_rope_hold);
        AGH_MOVE(agh_rope_swing_rfl,agh_rope_rfl,agh_rope_swing_rfl,0.5,AGH_STAMINA_REST);
        AGH_MOVE(agh_rope_swing_climb_rfl,agh_rope_rfl,agh_rope_swing_rfl,0.5,AGH_STAMINA_CLIMB);
        AGH_MOVE(agh_rope_swing_slide_rfl,agh_rope_rfl,agh_rope_swing_rfl,0.5,AGH_STAMINA_KEEP);
        AGH_MOVE(agh_rope_slide_rfl,agh_rope_rfl,agh_rope_slide_rfl,0.5,AGH_STAMINA_KEEP);
        AGH_MOVE(agh_rope_push_rfl,agh_rope_rfl,agh_rope_push_rfl,0.5,AGH_STAMINA_CLIMB);
        AGH_MOVE(agh_rope_side_rfl,agh_rope_rfl,agh_rope_rfl,0.5,AGH_STAMINA_CLIMB);
        AGH_WALK(agh_rope_up_rfl,agh_rope_rfl);
        AGH_WALK(agh_rope_down_rfl,agh_rope_rfl);
        AGH_WALK_SIDE(agh_rope_side_left_rfl,agh_rope_rfl);
        AGH_WALK_SIDE(agh_rope_side_right_rfl,agh_rope_rfl);
        AGH_MOVE(agh_rope_swing_pst,agh_rope_pst,agh_rope_swing_pst,0.5,AGH_STAMINA_REST);
        AGH_MOVE(agh_rope_swing_climb_pst,agh_rope_pst,agh_rope_swing_pst,0.5,AGH_STAMINA_CLIMB);
        AGH_MOVE(agh_rope_swing_slide_pst,agh_rope_pst,agh_rope_swing_pst,0.5,AGH_STAMINA_KEEP);
        AGH_MOVE(agh_rope_slide_pst,agh_rope_pst,agh_rope_slide_pst,0.5,AGH_STAMINA_KEEP);
        AGH_MOVE(agh_rope_push_pst,agh_rope_pst,agh_rope_push_pst,0.5,AGH_STAMINA_CLIMB);
        AGH_MOVE(agh_rope_side_pst,agh_rope_pst,agh_rope_pst,0.5,AGH_STAMINA_CLIMB);
        AGH_WALK(agh_rope_up_pst,agh_rope_pst);
        AGH_WALK(agh_rope_down_pst,agh_rope_pst);
        AGH_WALK_SIDE(agh_rope_side_left_pst,agh_rope_pst);
        AGH_WALK_SIDE(agh_rope_side_right_pst,agh_rope_pst);

        // On the grapple gun's line, still or carried by its motor, which takes no weapon (GUN-02).
        class agh_rope_line: LadderCivilStatic {
            AGH_ROPE_STATE(agh_rope_line,agh_rope_line);
            stamina = AGH_STAMINA_KEEP;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_LINKS_COMMON};
        };
        // CLIMBING_OVER: up over the lip into a crouch, as long as the mod's move over the lip, 1.2 s; it holds
        // its last frame until the move puts the climber in the game's crouch (agh_fnc_climbOverMove). Both hands
        // are on the lip, the rifle slung across the back.
        class agh_rope_over: LadderCivilTopOff {
            AGH_ROPE_STATE(agh_rope_over,agh_rope_over);
            stamina = AGH_STAMINA_KEEP;
            speed = 0.833;
            looped = 0;
            ConnectTo[] = {};
            InterpolateTo[] = {"Unconscious", 0.02};
        };
        class agh_rope_over_rfl: LadderRifleTopOff {
            AGH_ROPE_STATE(agh_rope_over_rfl,agh_rope_over);
            stamina = AGH_STAMINA_KEEP;
            speed = 0.833;
            looped = 0;
            ConnectTo[] = {};
            InterpolateTo[] = {"Unconscious", 0.02};
        };

        // The switches between the rifle and the sidearm, in the game's two parts of each (CLB-03).
        class agh_rope_rfl_pst: AmovPercMstpSrasWrflDnon_AmovPercMstpSrasWpstDnon {
            AGH_ROPE_STATE(agh_rope_pst,agh_rope_rfl_pst);
            stamina = AGH_STAMINA_REST;
            ConnectTo[] = {"agh_rope_rfl_pst_end", 0.005};
            InterpolateTo[] = {"Unconscious", 0.02};
        };
        class agh_rope_rfl_pst_end: AmovPercMstpSrasWrflDnon_AmovPercMstpSrasWpstDnon_end {
            AGH_ROPE_STATE(agh_rope_pst,agh_rope_rfl_pst_end);
            stamina = AGH_STAMINA_REST;
            ConnectTo[] = {"agh_rope_pst", 0.02};
            InterpolateTo[] = {"Unconscious", 0.02};
        };
        class agh_rope_pst_rfl: AmovPercMstpSrasWpstDnon_AmovPercMstpSrasWrflDnon {
            AGH_ROPE_STATE(agh_rope_rfl,agh_rope_pst_rfl);
            stamina = AGH_STAMINA_REST;
            ConnectTo[] = {"agh_rope_pst_rfl_end", 0.02};
            InterpolateTo[] = {"Unconscious", 0.02};
        };
        class agh_rope_pst_rfl_end: AmovPercMstpSrasWpstDnon_AmovPercMstpSrasWrflDnon_end {
            AGH_ROPE_STATE(agh_rope_rfl,agh_rope_pst_rfl_end);
            stamina = AGH_STAMINA_REST;
            ConnectTo[] = {"agh_rope_rfl", 0.02};
            InterpolateTo[] = {"Unconscious", 0.02};
        };
    };
};
