// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The items (ITM-01). The grappling hook, of 15 m and of 30 m, is a throwable of the game's Throw weapon (THR-01), and
// "Place hook" places the same item (PLC-01); the grapple gun's round (ITM-04) is a magazine of the gun alone; and the
// 40mm grapple round (GL-01) is a magazine of every single-shot 40mm launcher, by its magazine wells. Their models and pictures are the mod's own, which tools/make_models.py makes from their Blender source (docs/assets.md).
// Each names the setting that holds its rope's length, agh_length, and the item its rope or its missed hook gives
// back, agh_gives (RET-01). agh_placed_short, agh_placed_long and agh_gunhook_short are the classes of release 0.1.0
// that are none of the items: hidden, and working as the item they became (07-tech-stack.md, section 6.1).
#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = "Grappling hooks: items";
        units[] = {};
        weapons[] = {"agh_placed_short", "agh_placed_long"};
        magazines[] = {"agh_hook_short", "agh_hook_long", "agh_gunhook_short", "agh_gunhook_long", "agh_40mm"};
        ammo[] = {"agh_ammo_hook", "agh_ammo_40mm"};
        requiredAddons[] = {"agh_common", "cba_common", "A3_Weapons_F"};
        AGH_PATCH_COMMON;
    };
};

class CfgAmmo {
    class G_40mm_HE;
    // The thrown hook in flight: an impact projectile of the grenade family, harmless, that raises one HitPart
    // on first contact (research/tests/hook-projectile); the thrower's machine deletes it there and reports
    // the contact (PR-01 step 4). No air friction, so its reach follows from its speed alone (THR-01).
    class agh_ammo_hook: G_40mm_HE {
        model = QPATHTOF(data\hook.p3d);
        hit = 0;
        indirectHit = 0;
        indirectHitRange = 0;
        explosive = 0;
        explosionEffects = "";
        CraterEffects = "";
        airFriction = 0;
        timeToLive = 60;
        // Armed from the hand, so a short throw onto the ground raises its HitPart too.
        fuseDistance = 0;
        dangerRadiusHit = -1;
        suppressionRadiusHit = -1;
        audibleFire = 0.5;
        visibleFire = 0.5;
        visibleFireTime = 1;
        soundFly[] = {"", 1, 1};
        whistleDist = 0;
        // No explosion to hear or feel where it lands: the 40mm grenade's explosion sounds and camera shakes are its
        // parent's, and a hook that hits plays only the game's drop sounds and the mod's catch or miss (SIG-01).
        SoundSetExplosion[] = {};
        explosionSoundEffect = "";
        soundHit[] = {"", 1, 1};
        multiSoundHit[] = {};
        class CamShakeExplode { power = 0; duration = 0; frequency = 20; distance = 0; };
        class CamShakeHit { power = 0; duration = 0; frequency = 20; distance = 0; };
        class CamShakeFire { power = 0; duration = 0; frequency = 20; distance = 0; };
        class CamShakePlayerFire { power = 0; duration = 0; frequency = 20; distance = 0; };
    };
    // The 40mm round's hook in flight (GL-01): the thrown hook's, which AI hear and see leave as the grenade it is fired
    // like, since the launcher's shot is the launcher's own.
    class agh_ammo_40mm: agh_ammo_hook {
        audibleFire = 30;
        visibleFire = 1;
        visibleFireTime = 3;
    };
};

class CfgMagazines {
    class HandGrenade;
    // initSpeed is the default of the launch speed setting agh_throwSpeed; the thrower's machine sets each throw out
    // at the setting (THR-01, agh_fnc_thrown).
    class agh_hook_short: HandGrenade {
        author = "arma-grappling-hook authors";
        scope = 2;
        scopeArsenal = 2;
        scopeCurator = 2;
        displayName = CSTRING(hookShort);
        displayNameShort = CSTRING(hookShortShort);
        descriptionShort = CSTRING(hookDescription);
        picture = QPATHTOF(data\ui\gear_hook_short_ca.paa);
        // The hook with its rope coiled round it, which a missed hook shows on the ground (THR-03).
        model = QPATHTOF(data\hook.p3d);
        ammo = "agh_ammo_hook";
        initSpeed = 14;
        mass = 22;
        agh_length = "agh_ropeLengthShort";
        agh_gives = "agh_hook_short";
    };
    class agh_hook_long: agh_hook_short {
        displayName = CSTRING(hookLong);
        displayNameShort = CSTRING(hookLongShort);
        picture = QPATHTOF(data\ui\gear_hook_long_ca.paa);
        mass = 44;
        agh_length = "agh_ropeLengthLong";
        agh_gives = "agh_hook_long";
    };
    class 16Rnd_9x21_Mag;
    // The grapple gun's round (ITM-04): a magazine of the gun alone and of no throw, so the gun fires it as a pistol
    // fires, in the frame of the trigger and with no throw played (GUN-01, GUN-08). One hook and its rope, the same
    // ammunition as the thrown hook, and the same coiled hook in the world.
    class agh_gunhook_long: 16Rnd_9x21_Mag {
        author = "arma-grappling-hook authors";
        scope = 2;
        scopeArsenal = 2;
        scopeCurator = 2;
        displayName = CSTRING(gunRound);
        displayNameShort = CSTRING(gunRoundShort);
        descriptionShort = CSTRING(gunRoundDescription);
        picture = QPATHTOF(data\ui\gear_gunhook_long_ca.paa);
        model = QPATHTOF(data\hook.p3d);
        modelSpecial = "";
        ammo = "agh_ammo_hook";
        count = 1;
        type = 16;
        initSpeed = AGH_GUN_SPEED;
        tracersEvery = 0;
        lastRoundsTracer = 0;
        mass = 66;
        agh_length = "agh_ropeLengthRound";
        agh_gives = "agh_gunhook_long";
    };
    class agh_gunhook_short: agh_gunhook_long {
        scope = 1;
        scopeArsenal = 0;
        scopeCurator = 0;
    };
    class 1Rnd_HE_Grenade_shell;
    // The 40mm grapple round (GL-01): one round, which every launcher of its wells loads and fires with its own sound.
    // Its initSpeed is its parent's, 80 m/s, and never the launch speed: a round of less than 30 m/s the game throws by hand
    // and does not fire (docs/grapple-round.md, "Fired and not thrown"). Every machine sets the round out at the setting
    // agh_40mmSpeed as it leaves (agh_fnc_thrown).
    class agh_40mm: 1Rnd_HE_Grenade_shell {
        author = "arma-grappling-hook authors";
        scope = 2;
        scopeArsenal = 2;
        scopeCurator = 2;
        displayName = CSTRING(round40mm);
        displayNameShort = CSTRING(round40mmShort);
        descriptionShort = CSTRING(round40mmDescription);
        picture = QPATHTOF(data\ui\gear_40mm_ca.paa);
        model = QPATHTOF(data\round.p3d);
        ammo = "agh_ammo_40mm";
        count = 1;
        mass = 66;
        agh_length = "agh_ropeLengthRound";
        agh_gives = "agh_40mm";
    };
};

// The wells of the single-shot 40x46mm launchers, CBA's and the game's (GL-01). No launcher is changed.
class CfgMagazineWells {
    class CBA_40mm_M203 {
        agh_rounds[] = {"agh_40mm"};
    };
    class UGL_40x36 {
        agh_rounds[] = {"agh_40mm"};
    };
};

class CfgWeapons {
    class GrenadeLauncher;
    class Throw: GrenadeLauncher {
        muzzles[] += {"agh_muzzle_hook_short", "agh_muzzle_hook_long"};
        class ThrowMuzzle;
        class agh_muzzle_hook_short: ThrowMuzzle {
            magazines[] = {"agh_hook_short"};
        };
        class agh_muzzle_hook_long: ThrowMuzzle {
            magazines[] = {"agh_hook_long"};
        };
    };

    class CBA_MiscItem;
    class CBA_MiscItem_ItemInfo;

    class agh_placed_short: CBA_MiscItem {
        author = "arma-grappling-hook authors";
        scope = 1;
        scopeArsenal = 0;
        scopeCurator = 0;
        displayName = CSTRING(hookShort);
        descriptionShort = CSTRING(placedDescription);
        picture = QPATHTOF(data\ui\gear_hook_short_ca.paa);
        model = QPATHTOF(data\hook.p3d);
        agh_length = "agh_ropeLengthShort";
        agh_gives = "agh_hook_short";
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 22;
        };
    };
    class agh_placed_long: agh_placed_short {
        displayName = CSTRING(hookLong);
        picture = QPATHTOF(data\ui\gear_hook_long_ca.paa);
        agh_length = "agh_ropeLengthLong";
        agh_gives = "agh_hook_long";
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 44;
        };
    };
};
