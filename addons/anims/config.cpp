// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The mod's own animation states (CLB-03, PLAT-04, docs/animations.md). Every state is a new state of the
// mod's own, agh_rope_*, with an actions class of its own: no state or actions class the game or AI use is
// changed, and no vanilla state connects to these, so only the mod's script enters them (switchMove,
// playMoveNow), and the game's own moves cannot walk a climber out of them. They play the game's own
// animation files, which SPK-05's fallback takes until the mod's own files are made (DEF-09,
// plan/deferred/09-the-mod-s-own-animation-files.md).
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
        // Riding the grapple gun's line, which takes no weapon (GUN-02).
        AGH_ACTIONS(agh_rope_line_actions,LadderCivilActions,"agh_rope_line");
        AGH_ACTIONS(agh_rope_up_actions,LadderCivilActions,"agh_rope_up");
        AGH_ACTIONS(agh_rope_down_actions,LadderCivilActions,"agh_rope_down");
        AGH_ACTIONS(agh_rope_slide_actions,LadderCivilActions,"agh_rope_slide");
        AGH_ACTIONS(agh_rope_side_actions,LadderCivilActions,"agh_rope_side");
        AGH_ACTIONS(agh_rope_push_actions,LadderCivilActions,"agh_rope_push");
        AGH_ACTIONS(agh_rope_swing_actions,LadderCivilActions,"agh_rope_swing");
        AGH_ACTIONS(agh_rope_over_actions,LadderCivilActions,"agh_rope_over");
        // Moving with the rifle in hand: slung while both hands are on the rope.
        AGH_ACTIONS(agh_rope_up_rfl_actions,LadderRifleActions,"agh_rope_up_rfl");
        AGH_ACTIONS(agh_rope_down_rfl_actions,LadderRifleActions,"agh_rope_down_rfl");
        AGH_ACTIONS(agh_rope_slide_rfl_actions,LadderRifleActions,"agh_rope_slide_rfl");
        AGH_ACTIONS(agh_rope_side_rfl_actions,LadderRifleActions,"agh_rope_side_rfl");
        AGH_ACTIONS(agh_rope_push_rfl_actions,LadderRifleActions,"agh_rope_push_rfl");
        AGH_ACTIONS(agh_rope_over_rfl_actions,LadderRifleActions,"agh_rope_over_rfl");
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
    "agh_rope_hold", 0.1, "agh_rope_up", 0.1, "agh_rope_down", 0.1, "agh_rope_slide", 0.1, "agh_rope_side", 0.1, \
    "agh_rope_push", 0.1, "agh_rope_swing", 0.1, "agh_rope_over", 0.1, "agh_rope_line", 0.1, \
    "agh_rope_up_rfl", 0.1, "agh_rope_down_rfl", 0.1, "agh_rope_slide_rfl", 0.1, "agh_rope_side_rfl", 0.1, \
    "agh_rope_push_rfl", 0.1, "agh_rope_over_rfl", 0.1

// A rope state: no idle variants, which are vanilla states, and links only to the mod's own states.
#define AGH_ROPE_STATE(acts) \
    actions = acts; \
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

        // HOLDING, AT_TOP and AT_END with no weapon up: hanging on with both hands.
        class agh_rope_hold: LadderCivilStatic {
            AGH_ROPE_STATE("agh_rope_hold_actions");
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        // HOLDING and AT_TOP on the grapple gun's line, which takes no weapon (GUN-02).
        class agh_rope_line: LadderCivilStatic {
            AGH_ROPE_STATE("agh_rope_line_actions");
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS};
        };
        // CLIMBING_UP and CLIMBING_DOWN, and MOTOR_UP and MOTOR_DOWN on the line.
        class agh_rope_up: LadderCivilUpLoop {
            AGH_ROPE_STATE("agh_rope_up_actions");
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        class agh_rope_down: LadderCivilDownLoop {
            AGH_ROPE_STATE("agh_rope_down_actions");
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        // SLIDING: the grip held still while the rope runs through it.
        class agh_rope_slide: LadderCivilStatic {
            AGH_ROPE_STATE("agh_rope_slide_actions");
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        // MOVING_SIDEWAYS: walking the wall, hand over hand at a slower step.
        class agh_rope_side: LadderCivilUpLoop {
            AGH_ROPE_STATE("agh_rope_side_actions");
            speed = 0.7;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        // PUSHING_OFF.
        class agh_rope_push: LadderCivilStatic {
            AGH_ROPE_STATE("agh_rope_push_actions");
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        // HOLDING while swinging free of the face, with no weapon up.
        class agh_rope_swing: LadderCivilStatic {
            AGH_ROPE_STATE("agh_rope_swing_actions");
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1, "agh_rope_pst", 0.1};
        };
        // CLIMBING_OVER: up over the lip into a crouch, as long as the mod's move over the lip, 1.2 s; it holds
        // its last frame until the move puts the climber in the crouch (agh_fnc_climbOverMove).
        class agh_rope_over: LadderCivilTopOff {
            AGH_ROPE_STATE("agh_rope_over_actions");
            speed = 0.833;
            onLadder = 0;
            ConnectTo[] = {};
            InterpolateTo[] = {"Unconscious", 0.02};
        };

        class agh_rope_up_rfl: LadderRifleUpLoop {
            AGH_ROPE_STATE("agh_rope_up_rfl_actions");
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_down_rfl: LadderRifleDownLoop {
            AGH_ROPE_STATE("agh_rope_down_rfl_actions");
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_slide_rfl: LadderRifleStatic {
            AGH_ROPE_STATE("agh_rope_slide_rfl_actions");
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_side_rfl: LadderRifleUpLoop {
            AGH_ROPE_STATE("agh_rope_side_rfl_actions");
            speed = 0.7;
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_push_rfl: LadderRifleStatic {
            AGH_ROPE_STATE("agh_rope_push_rfl_actions");
            ConnectTo[] = {};
            InterpolateTo[] = {AGH_ROPE_LINKS, "agh_rope_rfl", 0.1};
        };
        class agh_rope_over_rfl: LadderRifleTopOff {
            AGH_ROPE_STATE("agh_rope_over_rfl_actions");
            speed = 0.833;
            onLadder = 0;
            ConnectTo[] = {};
            InterpolateTo[] = {"Unconscious", 0.02};
        };

        // Holding still, swinging included, with the rifle up: aim, sights, fire and reload as standing
        // still allows (CLB-03). The climber's machine turns the climber on the rope (agh_fnc_ropeTurn).
        class agh_rope_rfl: AmovPercMstpSrasWrflDnon {
            AGH_ROPE_STATE("agh_rope_rfl_actions");
            ConnectTo[] = {"agh_rope_rfl_pst", 0.02};
            InterpolateTo[] = {AGH_ROPE_LINKS};
        };
        // The same with the sidearm.
        class agh_rope_pst: AmovPercMstpSrasWpstDnon {
            AGH_ROPE_STATE("agh_rope_pst_actions");
            ConnectTo[] = {"agh_rope_pst_rfl", 0.02};
            InterpolateTo[] = {AGH_ROPE_LINKS};
        };
        // The switches between them, the game's own switch moves (CLB-03).
        class agh_rope_rfl_pst: AmovPercMstpSrasWrflDnon_AmovPercMstpSrasWpstDnon {
            AGH_ROPE_STATE("agh_rope_pst_actions");
            ConnectTo[] = {"agh_rope_rfl_pst_end", 0.005};
            InterpolateTo[] = {"Unconscious", 0.02};
        };
        class agh_rope_rfl_pst_end: AmovPercMstpSrasWrflDnon_AmovPercMstpSrasWpstDnon_end {
            AGH_ROPE_STATE("agh_rope_pst_actions");
            ConnectTo[] = {"agh_rope_pst", 0.02};
            InterpolateTo[] = {"Unconscious", 0.02};
        };
        class agh_rope_pst_rfl: AmovPercMstpSrasWpstDnon_AmovPercMstpSrasWrflDnon {
            AGH_ROPE_STATE("agh_rope_rfl_actions");
            ConnectTo[] = {"agh_rope_pst_rfl_end", 0.02};
            InterpolateTo[] = {"Unconscious", 0.02};
        };
        class agh_rope_pst_rfl_end: AmovPercMstpSrasWpstDnon_AmovPercMstpSrasWrflDnon_end {
            AGH_ROPE_STATE("agh_rope_rfl_actions");
            ConnectTo[] = {"agh_rope_rfl", 0.02};
            InterpolateTo[] = {"Unconscious", 0.02};
        };
    };
};
