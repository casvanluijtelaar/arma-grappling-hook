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

// One actions class a state: the state stays itself until the mod's script moves the climber on.
#define AGH_ACTIONS(name,base,state) class name: base { AGH_STAY(state); }

class CfgMovesBasic {
    class Actions {
        class LadderCivilActions;
        class LadderRifleActions;
        class RifleStandActions;
        class PistolStandActions;
        // On the rope with no weapon in hand, or the sidearm put away while climbing: the hands are on the rope.
        class agh_rope_hold_actions: LadderCivilActions {
            AGH_STAY("agh_rope_hold");
            PrimaryWeapon = "agh_rope_rfl";
            handGunOn = "agh_rope_pst";
        };
        // Riding the grapple gun's line, which takes no weapon (GUN-02), and the moves with no weapon up.
        AGH_ACTIONS(agh_rope_swing_actions,LadderCivilActions,"agh_rope_swing");
        AGH_ACTIONS(agh_rope_line_actions,LadderCivilActions,"agh_rope_line");
        AGH_ACTIONS(agh_rope_slide_actions,LadderCivilActions,"agh_rope_slide");
        AGH_ACTIONS(agh_rope_side_actions,LadderCivilActions,"agh_rope_side");
        AGH_ACTIONS(agh_rope_push_actions,LadderCivilActions,"agh_rope_push");
        AGH_ACTIONS(agh_rope_over_actions,LadderCivilActions,"agh_rope_over");
        AGH_ACTIONS(agh_rope_up_013_actions,LadderCivilActions,"agh_rope_up_013");
        AGH_ACTIONS(agh_rope_up_018_actions,LadderCivilActions,"agh_rope_up_018");
        AGH_ACTIONS(agh_rope_up_025_actions,LadderCivilActions,"agh_rope_up_025");
        AGH_ACTIONS(agh_rope_up_035_actions,LadderCivilActions,"agh_rope_up_035");
        AGH_ACTIONS(agh_rope_up_050_actions,LadderCivilActions,"agh_rope_up_050");
        AGH_ACTIONS(agh_rope_up_071_actions,LadderCivilActions,"agh_rope_up_071");
        AGH_ACTIONS(agh_rope_up_100_actions,LadderCivilActions,"agh_rope_up_100");
        AGH_ACTIONS(agh_rope_up_141_actions,LadderCivilActions,"agh_rope_up_141");
        AGH_ACTIONS(agh_rope_up_200_actions,LadderCivilActions,"agh_rope_up_200");
        AGH_ACTIONS(agh_rope_up_283_actions,LadderCivilActions,"agh_rope_up_283");
        AGH_ACTIONS(agh_rope_down_013_actions,LadderCivilActions,"agh_rope_down_013");
        AGH_ACTIONS(agh_rope_down_018_actions,LadderCivilActions,"agh_rope_down_018");
        AGH_ACTIONS(agh_rope_down_025_actions,LadderCivilActions,"agh_rope_down_025");
        AGH_ACTIONS(agh_rope_down_035_actions,LadderCivilActions,"agh_rope_down_035");
        AGH_ACTIONS(agh_rope_down_050_actions,LadderCivilActions,"agh_rope_down_050");
        AGH_ACTIONS(agh_rope_down_071_actions,LadderCivilActions,"agh_rope_down_071");
        AGH_ACTIONS(agh_rope_down_100_actions,LadderCivilActions,"agh_rope_down_100");
        AGH_ACTIONS(agh_rope_down_141_actions,LadderCivilActions,"agh_rope_down_141");
        AGH_ACTIONS(agh_rope_down_200_actions,LadderCivilActions,"agh_rope_down_200");
        AGH_ACTIONS(agh_rope_down_283_actions,LadderCivilActions,"agh_rope_down_283");
        // Moving with the rifle in hand: slung while both hands are on the rope.
        AGH_ACTIONS(agh_rope_slide_rfl_actions,LadderRifleActions,"agh_rope_slide_rfl");
        AGH_ACTIONS(agh_rope_side_rfl_actions,LadderRifleActions,"agh_rope_side_rfl");
        AGH_ACTIONS(agh_rope_push_rfl_actions,LadderRifleActions,"agh_rope_push_rfl");
        AGH_ACTIONS(agh_rope_over_rfl_actions,LadderRifleActions,"agh_rope_over_rfl");
        AGH_ACTIONS(agh_rope_up_rfl_013_actions,LadderRifleActions,"agh_rope_up_rfl_013");
        AGH_ACTIONS(agh_rope_up_rfl_018_actions,LadderRifleActions,"agh_rope_up_rfl_018");
        AGH_ACTIONS(agh_rope_up_rfl_025_actions,LadderRifleActions,"agh_rope_up_rfl_025");
        AGH_ACTIONS(agh_rope_up_rfl_035_actions,LadderRifleActions,"agh_rope_up_rfl_035");
        AGH_ACTIONS(agh_rope_up_rfl_050_actions,LadderRifleActions,"agh_rope_up_rfl_050");
        AGH_ACTIONS(agh_rope_up_rfl_071_actions,LadderRifleActions,"agh_rope_up_rfl_071");
        AGH_ACTIONS(agh_rope_up_rfl_100_actions,LadderRifleActions,"agh_rope_up_rfl_100");
        AGH_ACTIONS(agh_rope_up_rfl_141_actions,LadderRifleActions,"agh_rope_up_rfl_141");
        AGH_ACTIONS(agh_rope_up_rfl_200_actions,LadderRifleActions,"agh_rope_up_rfl_200");
        AGH_ACTIONS(agh_rope_up_rfl_283_actions,LadderRifleActions,"agh_rope_up_rfl_283");
        AGH_ACTIONS(agh_rope_down_rfl_013_actions,LadderRifleActions,"agh_rope_down_rfl_013");
        AGH_ACTIONS(agh_rope_down_rfl_018_actions,LadderRifleActions,"agh_rope_down_rfl_018");
        AGH_ACTIONS(agh_rope_down_rfl_025_actions,LadderRifleActions,"agh_rope_down_rfl_025");
        AGH_ACTIONS(agh_rope_down_rfl_035_actions,LadderRifleActions,"agh_rope_down_rfl_035");
        AGH_ACTIONS(agh_rope_down_rfl_050_actions,LadderRifleActions,"agh_rope_down_rfl_050");
        AGH_ACTIONS(agh_rope_down_rfl_071_actions,LadderRifleActions,"agh_rope_down_rfl_071");
        AGH_ACTIONS(agh_rope_down_rfl_100_actions,LadderRifleActions,"agh_rope_down_rfl_100");
        AGH_ACTIONS(agh_rope_down_rfl_141_actions,LadderRifleActions,"agh_rope_down_rfl_141");
        AGH_ACTIONS(agh_rope_down_rfl_200_actions,LadderRifleActions,"agh_rope_down_rfl_200");
        AGH_ACTIONS(agh_rope_down_rfl_283_actions,LadderRifleActions,"agh_rope_down_rfl_283");
        // Holding still with the rifle or the sidearm up: the game's own fire, sights, reload gestures and
        // weapon switch, which goes through the mod's own switch states (CLB-03).
        class agh_rope_rfl_actions: RifleStandActions {
            AGH_STAY("agh_rope_rfl");
            PrimaryWeapon = "agh_rope_rfl";
            handGunOn = "agh_rope_pst";
        };
        class agh_rope_pst_actions: PistolStandActions {
            AGH_STAY("agh_rope_pst");
            PrimaryWeapon = "agh_rope_rfl";
            handGunOn = "agh_rope_pst";
        };
    };
};

// Every rope state but the weapon switches, which the climber's script may blend between (playMoveNow).
#define AGH_ROPE_LINKS \
    "Unconscious", 0.02, \
    "agh_rope_hold", 0.1, \
    "agh_rope_swing", 0.1, \
    "agh_rope_line", 0.1, \
    "agh_rope_slide", 0.1, \
    "agh_rope_side", 0.1, \
    "agh_rope_push", 0.1, \
    "agh_rope_over", 0.1, \
    "agh_rope_slide_rfl", 0.1, \
    "agh_rope_side_rfl", 0.1, \
    "agh_rope_push_rfl", 0.1, \
    "agh_rope_over_rfl", 0.1, \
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
    "agh_rope_down_rfl_013", 0.1, \
    "agh_rope_down_rfl_018", 0.1, \
    "agh_rope_down_rfl_025", 0.1, \
    "agh_rope_down_rfl_035", 0.1, \
    "agh_rope_down_rfl_050", 0.1, \
    "agh_rope_down_rfl_071", 0.1, \
    "agh_rope_down_rfl_100", 0.1, \
    "agh_rope_down_rfl_141", 0.1, \
    "agh_rope_down_rfl_200", 0.1, \
    "agh_rope_down_rfl_283", 0.1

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
// the game's standing ones (CLB-03, research/01-advanced-grappling.md, section 8.10).
#define AGH_ROPE_STATE(acts,anim) \
    actions = acts; \
    file = QPATHTOF(data\anim.rtm); \
    onLadder = 0; \
    head = "headDefault"; \
    variantsPlayer[] = {}; \
    variantsAI[] = {""}; \
    equivalentTo = ""; \
    connectFrom[] = {}; \
    interpolateFrom[] = {}; \
    interpolateWith[] = {}

class CfgMovesMaleSdr: CfgMovesBasic {
    class States {
        class LadderCivilStatic;
        class LadderCivilUpLoop;
        class LadderCivilDownLoop;
        class LadderCivilTopOff;
        class LadderRifleStatic;
        class LadderRifleUpLoop;
        class LadderRifleDownLoop;
        class LadderRifleTopOff;
        class AmovPercMstpSrasWrflDnon;
        class AmovPercMstpSrasWpstDnon;
        class AmovPercMstpSrasWrflDnon_AmovPercMstpSrasWpstDnon;
        class AmovPercMstpSrasWrflDnon_AmovPercMstpSrasWpstDnon_end;
        class AmovPercMstpSrasWpstDnon_AmovPercMstpSrasWrflDnon;
        class AmovPercMstpSrasWpstDnon_AmovPercMstpSrasWrflDnon_end;

        // HOLDING, AT_TOP and AT_END with no weapon up: hanging on with both hands, the feet locked on the rope.
        class agh_rope_hold: LadderCivilStatic {
            AGH_ROPE_STATE("agh_rope_hold_actions",agh_rope_hold);
            stamina = AGH_STAMINA_REST;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        // HOLDING while swinging free of the face, the legs loose.
        class agh_rope_swing: LadderCivilStatic {
            AGH_ROPE_STATE("agh_rope_swing_actions",agh_rope_swing);
            stamina = AGH_STAMINA_REST;
            speed = 0.5;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        // On the grapple gun's line, still or carried by its motor, which takes no weapon (GUN-02).
        class agh_rope_line: LadderCivilStatic {
            AGH_ROPE_STATE("agh_rope_line_actions",agh_rope_line);
            stamina = AGH_STAMINA_KEEP;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS};
        };
        // SLIDING: the grip loose while the rope runs through it.
        class agh_rope_slide: LadderCivilStatic {
            AGH_ROPE_STATE("agh_rope_slide_actions",agh_rope_slide);
            stamina = AGH_STAMINA_KEEP;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        // MOVING_SIDEWAYS: walking the wall, a step a foot each 0.6 s.
        class agh_rope_side: LadderCivilUpLoop {
            AGH_ROPE_STATE("agh_rope_side_actions",agh_rope_side);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.833;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        // PUSHING_OFF: the legs straight out at the face.
        class agh_rope_push: LadderCivilStatic {
            AGH_ROPE_STATE("agh_rope_push_actions",agh_rope_push);
            stamina = AGH_STAMINA_CLIMB;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        // CLIMBING_OVER: up over the lip into a crouch, as long as the mod's move over the lip, 1.2 s; it holds
        // its last frame until the move puts the climber in the game's crouch (agh_fnc_climbOverMove).
        class agh_rope_over: LadderCivilTopOff {
            AGH_ROPE_STATE("agh_rope_over_actions",agh_rope_over);
            stamina = AGH_STAMINA_KEEP;
            speed = 0.833;
            looped = 0;
            ConnectTo[] = {};
            InterpolateTo[] = {"Unconscious", 0.02};
        };
        // CLIMBING_UP and CLIMBING_DOWN, hand over hand, at the pace of the climb: one loop is two pulls of
        // 0.3 m, and the state of the pace nearest the climb's speed plays (agh_fnc_holdAnim), so the hands and
        // feet keep up with the rope. The name gives the loops a second, in hundredths.
        class agh_rope_up_013: LadderCivilUpLoop {
            AGH_ROPE_STATE("agh_rope_up_013_actions",agh_rope_up);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.125;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        class agh_rope_up_018: LadderCivilUpLoop {
            AGH_ROPE_STATE("agh_rope_up_018_actions",agh_rope_up);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.1768;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        class agh_rope_up_025: LadderCivilUpLoop {
            AGH_ROPE_STATE("agh_rope_up_025_actions",agh_rope_up);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.25;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        class agh_rope_up_035: LadderCivilUpLoop {
            AGH_ROPE_STATE("agh_rope_up_035_actions",agh_rope_up);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.3536;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        class agh_rope_up_050: LadderCivilUpLoop {
            AGH_ROPE_STATE("agh_rope_up_050_actions",agh_rope_up);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.5;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        class agh_rope_up_071: LadderCivilUpLoop {
            AGH_ROPE_STATE("agh_rope_up_071_actions",agh_rope_up);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.7071;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        class agh_rope_up_100: LadderCivilUpLoop {
            AGH_ROPE_STATE("agh_rope_up_100_actions",agh_rope_up);
            stamina = AGH_STAMINA_CLIMB;
            speed = 1.0;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        class agh_rope_up_141: LadderCivilUpLoop {
            AGH_ROPE_STATE("agh_rope_up_141_actions",agh_rope_up);
            stamina = AGH_STAMINA_CLIMB;
            speed = 1.4142;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        class agh_rope_up_200: LadderCivilUpLoop {
            AGH_ROPE_STATE("agh_rope_up_200_actions",agh_rope_up);
            stamina = AGH_STAMINA_CLIMB;
            speed = 2.0;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        class agh_rope_up_283: LadderCivilUpLoop {
            AGH_ROPE_STATE("agh_rope_up_283_actions",agh_rope_up);
            stamina = AGH_STAMINA_CLIMB;
            speed = 2.8284;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        class agh_rope_down_013: LadderCivilDownLoop {
            AGH_ROPE_STATE("agh_rope_down_013_actions",agh_rope_down);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.125;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        class agh_rope_down_018: LadderCivilDownLoop {
            AGH_ROPE_STATE("agh_rope_down_018_actions",agh_rope_down);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.1768;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        class agh_rope_down_025: LadderCivilDownLoop {
            AGH_ROPE_STATE("agh_rope_down_025_actions",agh_rope_down);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.25;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        class agh_rope_down_035: LadderCivilDownLoop {
            AGH_ROPE_STATE("agh_rope_down_035_actions",agh_rope_down);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.3536;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        class agh_rope_down_050: LadderCivilDownLoop {
            AGH_ROPE_STATE("agh_rope_down_050_actions",agh_rope_down);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.5;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        class agh_rope_down_071: LadderCivilDownLoop {
            AGH_ROPE_STATE("agh_rope_down_071_actions",agh_rope_down);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.7071;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        class agh_rope_down_100: LadderCivilDownLoop {
            AGH_ROPE_STATE("agh_rope_down_100_actions",agh_rope_down);
            stamina = AGH_STAMINA_CLIMB;
            speed = 1.0;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        class agh_rope_down_141: LadderCivilDownLoop {
            AGH_ROPE_STATE("agh_rope_down_141_actions",agh_rope_down);
            stamina = AGH_STAMINA_CLIMB;
            speed = 1.4142;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        class agh_rope_down_200: LadderCivilDownLoop {
            AGH_ROPE_STATE("agh_rope_down_200_actions",agh_rope_down);
            stamina = AGH_STAMINA_CLIMB;
            speed = 2.0;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        class agh_rope_down_283: LadderCivilDownLoop {
            AGH_ROPE_STATE("agh_rope_down_283_actions",agh_rope_down);
            stamina = AGH_STAMINA_CLIMB;
            speed = 2.8284;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };

        // The same moves with the rifle in hand, slung across the back.
        class agh_rope_slide_rfl: LadderRifleStatic {
            AGH_ROPE_STATE("agh_rope_slide_rfl_actions",agh_rope_slide_rfl);
            stamina = AGH_STAMINA_KEEP;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_side_rfl: LadderRifleUpLoop {
            AGH_ROPE_STATE("agh_rope_side_rfl_actions",agh_rope_side_rfl);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.833;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_push_rfl: LadderRifleStatic {
            AGH_ROPE_STATE("agh_rope_push_rfl_actions",agh_rope_push_rfl);
            stamina = AGH_STAMINA_CLIMB;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_over_rfl: LadderRifleTopOff {
            AGH_ROPE_STATE("agh_rope_over_rfl_actions",agh_rope_over_rfl);
            stamina = AGH_STAMINA_KEEP;
            speed = 0.833;
            looped = 0;
            ConnectTo[] = {};
            InterpolateTo[] = {"Unconscious", 0.02};
        };
        class agh_rope_up_rfl_013: LadderRifleUpLoop {
            AGH_ROPE_STATE("agh_rope_up_rfl_013_actions",agh_rope_up_rfl);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.125;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_up_rfl_018: LadderRifleUpLoop {
            AGH_ROPE_STATE("agh_rope_up_rfl_018_actions",agh_rope_up_rfl);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.1768;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_up_rfl_025: LadderRifleUpLoop {
            AGH_ROPE_STATE("agh_rope_up_rfl_025_actions",agh_rope_up_rfl);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.25;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_up_rfl_035: LadderRifleUpLoop {
            AGH_ROPE_STATE("agh_rope_up_rfl_035_actions",agh_rope_up_rfl);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.3536;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_up_rfl_050: LadderRifleUpLoop {
            AGH_ROPE_STATE("agh_rope_up_rfl_050_actions",agh_rope_up_rfl);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.5;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_up_rfl_071: LadderRifleUpLoop {
            AGH_ROPE_STATE("agh_rope_up_rfl_071_actions",agh_rope_up_rfl);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.7071;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_up_rfl_100: LadderRifleUpLoop {
            AGH_ROPE_STATE("agh_rope_up_rfl_100_actions",agh_rope_up_rfl);
            stamina = AGH_STAMINA_CLIMB;
            speed = 1.0;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_up_rfl_141: LadderRifleUpLoop {
            AGH_ROPE_STATE("agh_rope_up_rfl_141_actions",agh_rope_up_rfl);
            stamina = AGH_STAMINA_CLIMB;
            speed = 1.4142;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_up_rfl_200: LadderRifleUpLoop {
            AGH_ROPE_STATE("agh_rope_up_rfl_200_actions",agh_rope_up_rfl);
            stamina = AGH_STAMINA_CLIMB;
            speed = 2.0;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_up_rfl_283: LadderRifleUpLoop {
            AGH_ROPE_STATE("agh_rope_up_rfl_283_actions",agh_rope_up_rfl);
            stamina = AGH_STAMINA_CLIMB;
            speed = 2.8284;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_down_rfl_013: LadderRifleDownLoop {
            AGH_ROPE_STATE("agh_rope_down_rfl_013_actions",agh_rope_down_rfl);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.125;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_down_rfl_018: LadderRifleDownLoop {
            AGH_ROPE_STATE("agh_rope_down_rfl_018_actions",agh_rope_down_rfl);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.1768;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_down_rfl_025: LadderRifleDownLoop {
            AGH_ROPE_STATE("agh_rope_down_rfl_025_actions",agh_rope_down_rfl);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.25;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_down_rfl_035: LadderRifleDownLoop {
            AGH_ROPE_STATE("agh_rope_down_rfl_035_actions",agh_rope_down_rfl);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.3536;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_down_rfl_050: LadderRifleDownLoop {
            AGH_ROPE_STATE("agh_rope_down_rfl_050_actions",agh_rope_down_rfl);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.5;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_down_rfl_071: LadderRifleDownLoop {
            AGH_ROPE_STATE("agh_rope_down_rfl_071_actions",agh_rope_down_rfl);
            stamina = AGH_STAMINA_CLIMB;
            speed = 0.7071;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_down_rfl_100: LadderRifleDownLoop {
            AGH_ROPE_STATE("agh_rope_down_rfl_100_actions",agh_rope_down_rfl);
            stamina = AGH_STAMINA_CLIMB;
            speed = 1.0;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_down_rfl_141: LadderRifleDownLoop {
            AGH_ROPE_STATE("agh_rope_down_rfl_141_actions",agh_rope_down_rfl);
            stamina = AGH_STAMINA_CLIMB;
            speed = 1.4142;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_down_rfl_200: LadderRifleDownLoop {
            AGH_ROPE_STATE("agh_rope_down_rfl_200_actions",agh_rope_down_rfl);
            stamina = AGH_STAMINA_CLIMB;
            speed = 2.0;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_down_rfl_283: LadderRifleDownLoop {
            AGH_ROPE_STATE("agh_rope_down_rfl_283_actions",agh_rope_down_rfl);
            stamina = AGH_STAMINA_CLIMB;
            speed = 2.8284;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };

        // Holding still, swinging included, with the rifle up: the feet locked on the rope, the rifle at the
        // shoulder; aim, sights, fire and reload as standing still allows (CLB-03). The climber's machine turns
        // the climber on the rope (agh_fnc_ropeTurn).
        class agh_rope_rfl: AmovPercMstpSrasWrflDnon {
            AGH_ROPE_STATE("agh_rope_rfl_actions",agh_rope_rfl);
            stamina = AGH_STAMINA_REST;
            ConnectTo[] = {"agh_rope_rfl_pst", 0.02};
            InterpolateTo[] = {AGH_ROPE_LINKS};
        };
        // The same with the sidearm in the right hand, the left hand on the rope.
        class agh_rope_pst: AmovPercMstpSrasWpstDnon {
            AGH_ROPE_STATE("agh_rope_pst_actions",agh_rope_pst);
            stamina = AGH_STAMINA_REST;
            leftHandIKBeg = 0;
            leftHandIKEnd = 0;
            leftHandIKCurve[] = {0};
            ConnectTo[] = {"agh_rope_pst_rfl", 0.02};
            InterpolateTo[] = {AGH_ROPE_LINKS};
        };
        // The switches between them, in the game's two parts of each (CLB-03).
        class agh_rope_rfl_pst: AmovPercMstpSrasWrflDnon_AmovPercMstpSrasWpstDnon {
            AGH_ROPE_STATE("agh_rope_pst_actions",agh_rope_rfl_pst);
            stamina = AGH_STAMINA_REST;
            ConnectTo[] = {"agh_rope_rfl_pst_end", 0.005};
            InterpolateTo[] = {"Unconscious", 0.02};
        };
        class agh_rope_rfl_pst_end: AmovPercMstpSrasWrflDnon_AmovPercMstpSrasWpstDnon_end {
            AGH_ROPE_STATE("agh_rope_pst_actions",agh_rope_rfl_pst_end);
            stamina = AGH_STAMINA_REST;
            ConnectTo[] = {"agh_rope_pst", 0.02};
            InterpolateTo[] = {"Unconscious", 0.02};
        };
        class agh_rope_pst_rfl: AmovPercMstpSrasWpstDnon_AmovPercMstpSrasWrflDnon {
            AGH_ROPE_STATE("agh_rope_rfl_actions",agh_rope_pst_rfl);
            stamina = AGH_STAMINA_REST;
            ConnectTo[] = {"agh_rope_pst_rfl_end", 0.02};
            InterpolateTo[] = {"Unconscious", 0.02};
        };
        class agh_rope_pst_rfl_end: AmovPercMstpSrasWpstDnon_AmovPercMstpSrasWrflDnon_end {
            AGH_ROPE_STATE("agh_rope_rfl_actions",agh_rope_pst_rfl_end);
            stamina = AGH_STAMINA_REST;
            ConnectTo[] = {"agh_rope_rfl", 0.02};
            InterpolateTo[] = {"Unconscious", 0.02};
        };
    };
};
