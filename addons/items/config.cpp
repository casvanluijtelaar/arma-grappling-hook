// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The items. The thrown hook (THR-01) is a throwable of the game's Throw weapon; the gun hook (ITM-04) a magazine
// of the grapple gun alone; the placed hook (PLC-01) is a CBA miscellaneous item. Both have the mod's own hook model and pictures, which tools/make_models.py makes
// from their Blender source (docs/assets.md).
#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = "Grappling hooks: items";
        units[] = {};
        weapons[] = {"agh_placed_short", "agh_placed_long"};
        magazines[] = {"agh_hook_short", "agh_hook_long", "agh_gunhook_short", "agh_gunhook_long"};
        ammo[] = {"agh_ammo_hook"};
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
};

class CfgMagazines {
    class HandGrenade;
    // The thrown hook, short and long (ITM-02). initSpeed is the speed of a throw up to 45 degrees with the default
    // reach settings; the thrower's machine sets each throw's speed from the settings (agh_fnc_thrown).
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
        initSpeed = 12.13;
        mass = 35;
        // The version of the rope it leaves, "short" or "long" (ITM-02).
        agh_version = "short";
    };
    class agh_hook_long: agh_hook_short {
        displayName = CSTRING(hookLong);
        displayNameShort = CSTRING(hookLongShort);
        picture = QPATHTOF(data\ui\gear_hook_long_ca.paa);
        mass = 66;
        agh_version = "long";
    };
    class 16Rnd_9x21_Mag;
    // The gun hook, short and long (ITM-04): the grapple gun's own ammunition, a magazine of the gun alone and of no
    // throw, so the gun fires it as a pistol fires, in the frame of the trigger and with no throw played (GUN-01,
    // GUN-08). One hook and its rope, the same ammunition as the thrown hook, and the same coiled hook in the world.
    class agh_gunhook_short: 16Rnd_9x21_Mag {
        author = "arma-grappling-hook authors";
        scope = 2;
        scopeArsenal = 2;
        scopeCurator = 2;
        displayName = CSTRING(gunhookShort);
        displayNameShort = CSTRING(gunhookShortShort);
        descriptionShort = CSTRING(gunhookDescription);
        picture = QPATHTOF(data\ui\gear_gunhook_short_ca.paa);
        model = QPATHTOF(data\hook.p3d);
        modelSpecial = "";
        ammo = "agh_ammo_hook";
        count = 1;
        type = 16;
        initSpeed = AGH_GUN_SPEED;
        tracersEvery = 0;
        lastRoundsTracer = 0;
        mass = 35;
        agh_version = "short";
    };
    class agh_gunhook_long: agh_gunhook_short {
        displayName = CSTRING(gunhookLong);
        displayNameShort = CSTRING(gunhookLongShort);
        picture = QPATHTOF(data\ui\gear_gunhook_long_ca.paa);
        mass = 66;
        agh_version = "long";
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
        scope = 2;
        scopeArsenal = 2;
        scopeCurator = 2;
        displayName = CSTRING(placedShort);
        descriptionShort = CSTRING(placedDescription);
        picture = QPATHTOF(data\ui\gear_placed_short_ca.paa);
        model = QPATHTOF(data\hook.p3d);
        // The version of the rope it leaves, "short" or "long" (ITM-02).
        agh_version = "short";
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 35;
        };
    };
    class agh_placed_long: agh_placed_short {
        displayName = CSTRING(placedLong);
        picture = QPATHTOF(data\ui\gear_placed_long_ca.paa);
        agh_version = "long";
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 66;
        };
    };
};
