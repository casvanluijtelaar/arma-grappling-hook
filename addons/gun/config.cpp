// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The grapple gun (GUN-01, ITM-04, C9): an ordinary weapon whose magazines are the thrown hooks, and its shot's
// sound. A hook it fires is the thrown hook's projectile, found, followed and decided by the code of the thrown
// hook (agh_fnc_thrown), and its rope is a rope. Its motor is the climb's (GUN-07, agh_fnc_holdFrame).
#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = "Grappling hooks: grapple gun";
        units[] = {};
        weapons[] = {"agh_gun"};
        requiredAddons[] = {"agh_common", "agh_items", "agh_rope", "agh_climb", "agh_throw", "A3_Weapons_F", "A3_Sounds_F"};
        AGH_PATCH_COMMON;
    };
};

class CfgFunctions {
    class agh {
        class gun {
            AGH_CFGFUNC(gunReload,gunreload);
        };
    };
};

class Extended_PostInit_EventHandlers {
    class ADDON {
        init = "call compileScript ['\z\agh\addons\gun\xeh_postinit.sqf', true]";
    };
};

// The gun's shot (SIG-01): a quiet shot players hear to about 50 m and not beyond. AI hear it by the hook's
// audibleFire, below a suppressed rifle shot (agh_ammo_hook).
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

class Mode_SemiAuto;
class CfgWeapons {
    class Pistol_Base_F;
    class hgun_P07_F: Pistol_Base_F {
        class WeaponSlotsInfo;
    };
    // The grapple gun (GUN-01): one weapon in the handgun slot, with the mod's own model and picture, which
    // tools/make_models.py makes from its Blender source (docs/assets.md), held in the P07's grip. Its magazines
    // are the thrown hooks (ITM-04, C9): the player loads one as any magazine, by the game's reload key or by
    // dragging it onto the gun in the inventory, and the mod never loads it by itself. A hook is a magazine of the
    // throw, which the game's reload leaves alone, so the reload key runs agh_fnc_gunReload. An empty gun clicks dry.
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
        magazines[] = {"agh_hook_short", "agh_hook_long"};
        magazineWell[] = {};
        // The speed the gun fires a hook at, whichever hook (C9); agh_fnc_thrown sets it on the hook too.
        initSpeed = AGH_GUN_SPEED;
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
            maxRange = 30;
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
