// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The grapple gun and its line (GUN-01 to GUN-07, ITM-04, C9): the weapon, its hidden one-hook magazine and its
// hook, the shot's sound, the line's anchor, and the gun's state on the server.
#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = "Grappling hooks: grapple gun";
        units[] = {"agh_line_anchor"};
        weapons[] = {"agh_gun"};
        magazines[] = {"agh_gun_hook"};
        ammo[] = {"agh_ammo_gun"};
        requiredAddons[] = {"agh_common", "agh_items", "agh_rope", "agh_climb", "agh_throw", "cba_xeh", "A3_Weapons_F", "A3_Sounds_F"};
        AGH_PATCH_COMMON;
    };
};

// The gun's shot (SIG-01): a quiet shot players hear to about 50 m and not beyond.
class CfgSoundShaders {
    class agh_snd_gun_shader {
        samples[] = {AGH_GUN_SHOT_SAMPLES};
        volume = 1;
        range = 50;
        rangeCurve[] = {{0, 1}, {25, 0.4}, {50, 0}};
    };
};
class CfgSoundSets {
    class agh_snd_gun {
        soundShaders[] = {"agh_snd_gun_shader"};
        volumeFactor = 1;
        volumeCurve = "InverseSquare2Curve";
        sound3DProcessingType = "WeaponMediumShot3DProcessingType";
        distanceFilter = "weaponShotDistanceFreqAttenuationFilter";
        spatial = 1;
        doppler = 0;
        loop = 0;
    };
};

class CfgAmmo {
    class G_40mm_HE;
    // The gun's hook in flight: an impact projectile, harmless, that raises one HitPart on first contact, as the
    // thrown hook (research/tests/grapple-gun-no-ammo). AI hear the shot by audibleFire, 1: below a suppressed
    // rifle shot, about 1.4 for 5.56 mm and 1.6 for 6.5 mm without ACE (research/08-engine-projectiles-and-sound.md,
    // section 5). Its landing alerts no AI.
    class agh_ammo_gun: G_40mm_HE {
        model = "\z\agh\addons\items\data\hook.p3d";
        hit = 0;
        indirectHit = 0;
        indirectHitRange = 0;
        explosive = 0;
        explosionEffects = "";
        CraterEffects = "";
        airFriction = 0;
        timeToLive = 10;
        fuseDistance = 0;
        dangerRadiusHit = -1;
        suppressionRadiusHit = -1;
        audibleFire = 1;
        visibleFire = 1;
        visibleFireTime = 1;
        soundFly[] = {"", 1, 1};
        whistleDist = 0;
    };
};

class CfgMagazines {
    class CA_Magazine;
    // The gun's one hook (ITM-04, C9): hidden, never an item a player handles; the empty magazine stays in the
    // gun while its hook is out, and the server's word alone puts the hook back (agh_fnc_clGunLoad).
    class agh_gun_hook: CA_Magazine {
        author = "arma-grappling-hook authors";
        scope = 1;
        scopeArsenal = 0;
        scopeCurator = 0;
        displayName = CSTRING(hook);
        displayNameShort = CSTRING(hookShort);
        // The weapon info shows a magazine's picture: the gun's own, as the hook is never an item of its own.
        picture = QPATHTOF(data\ui\gear_gun_x_ca.paa);
        ammo = "agh_ammo_gun";
        count = 1;
        deleteIfEmpty = 0;
        initSpeed = 80;
        mass = 0;
    };
};

class Mode_SemiAuto;
class CfgWeapons {
    class Pistol_Base_F;
    class hgun_P07_F: Pistol_Base_F {
        class WeaponSlotsInfo;
    };
    // The grapple gun (GUN-01): one weapon in the handgun slot, with the mod's own model and picture, which
    // tools/make_models.py makes from its Blender source (docs/assets.md), held in the P07's grip. It takes its own hook alone, never
    // reloads by itself, and clicks dry while its hook is out (ITM-04).
    class agh_gun: hgun_P07_F {
        author = "arma-grappling-hook authors";
        scope = 2;
        scopeArsenal = 2;
        baseWeapon = "agh_gun";
        displayName = CSTRING(gun);
        descriptionShort = CSTRING(gunDescription);
        model = QPATHTOF(data\gun.p3d);
        // Named as the game names a weapon's picture, ending in _x_ca, which the game's weapon info looks for.
        picture = QPATHTOF(data\ui\gear_gun_x_ca.paa);
        // The thrown hooks load into it too (ITM-04, C9); agh_fnc_thrown fires them at its own hook's speed.
        magazines[] = {"agh_gun_hook", "agh_hook_short", "agh_hook_long"};
        magazineWell[] = {};
        autoReload = 0;
        modes[] = {"agh_single"};
        class agh_single: Mode_SemiAuto {
            sounds[] = {"StandardSound"};
            class StandardSound {
                soundSetShot[] = {"agh_snd_gun"};
            };
            reloadTime = 0.5;
            dispersion = 0.003;
            minRange = 2;
            minRangeProbab = 0.1;
            midRange = 20;
            midRangeProbab = 0.1;
            maxRange = 40;
            maxRangeProbab = 0.01;
        };
        // No muzzle device: a suppressor would change how loud the shot is to AI (SIG-01).
        class WeaponSlotsInfo: WeaponSlotsInfo {
            mass = 110;
            class MuzzleSlot {
                compatibleItems[] = {};
            };
        };
    };
};

class CfgVehicles {
    class Helper_Base_F;
    // The grapple gun's line (GUN-02, C1): the object on the lip the line runs from, made by the server, that
    // carries the line's state. Not a rope: never offered for get on or retrieve, never counted (GUN-05).
    class agh_line_anchor: Helper_Base_F {
        author = "arma-grappling-hook authors";
        scope = 1;
        scopeCurator = 0;
        displayName = CSTRING(lineAnchor);
        model = "\A3\Weapons_F\empty.p3d";
    };
};

class CfgFunctions {
    class agh {
        class gun {
            AGH_CFGFUNC(gunFired,gunfired);
            AGH_CFGFUNC(srvGunMiss,srvgunmiss);
            AGH_CFGFUNC(clGunLoad,clgunload);
            AGH_CFGFUNC(gunSetState,gunsetstate);
            AGH_CFGFUNC(gunReel,gunreel);
            AGH_CFGFUNC(gunReelEnd,gunreelend);
            AGH_CFGFUNC(gunWatch,gunwatch);
            AGH_CFGFUNC(gunClient,gunclient);
            AGH_CFGFUNC(gunDecide,gundecide);
            AGH_CFGFUNC(lineCreate,linecreate);
            AGH_CFGFUNC(lineRemove,lineremove);
            AGH_CFGFUNC(lineFreed,linefreed);
            AGH_CFGFUNC(lineGeom,linegeom);
            AGH_CFGFUNC(lineHands,linehands);
            AGH_CFGFUNC(linePose,linepose);
            AGH_CFGFUNC(lineAppeared,lineappeared);
            AGH_CFGFUNC(lineDraw,linedraw);
            AGH_CFGFUNC(lineDrawAll,linedrawall);
            AGH_CFGFUNC(lineHold,linehold);
            AGH_CFGFUNC(lineFrame,lineframe);
        };
    };
};

class Extended_PreInit_EventHandlers {
    class ADDON {
        init = "call compileScript ['\z\agh\addons\gun\xeh_preinit.sqf', true]";
    };
};
class Extended_PostInit_EventHandlers {
    class ADDON {
        init = "call compileScript ['\z\agh\addons\gun\xeh_postinit.sqf', true]";
    };
};
class Extended_FiredBIS_EventHandlers {
    class CAManBase {
        class ADDON {
            firedBIS = "_this call agh_fnc_gunFired";
        };
    };
};
