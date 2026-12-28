// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Finding the mod's own thrown hooks (05-integrations.md, section 4): a vanilla throw through CBA's fired
// handler. The thrower's machine follows its hook and reports its first contact to the server (PR-01), and every
// machine with a player draws the bare hook and its loose rope (ROPE-11, C18).
#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = "Grappling hooks: throw";
        units[] = {"agh_hook_flying"};
        weapons[] = {};
        requiredAddons[] = {"agh_common", "agh_items", "agh_rope", "cba_xeh"};
        AGH_PATCH_COMMON;
    };
};

// The end a loose rope hangs from (ROPE-11, C18): a rope of the engine starts on a transport (research/04-engine-ropes.md,
// section 2), so a small one of the mod's own with an empty model, made by the machine where the thrower is local at the
// hook's eye, with no damage, crew, inventory or class other mods act on. A transport has room for weapons, magazines and
// a backpack and opens as an inventory unless its class says it has none (ROPE-08).
class CfgVehicles {
    class Helicopter_Base_F;
    class agh_loose_end: Helicopter_Base_F {
        author = "arma-grappling-hook";
        scope = 1;
        scopeCurator = 0;
        displayName = "";
        model = "\A3\Weapons_F\empty.p3d";
        destrType = "DestructNo";
        hasDriver = 0;
        maximumLoad = 0;
        transportMaxWeapons = 0;
        transportMaxMagazines = 0;
        transportMaxBackpacks = 0;
        class Turrets {};
        class TransportItems {};
        class TransportMagazines {};
        class TransportWeapons {};
        class TransportBackpacks {};
    };

    // The bare hook a machine draws in flight (C18, PERF-02), made on that machine alone with its simulation off. The
    // engine looks through every simple object in a square of the map each time one there is moved, and moves an object
    // of this kind at no such cost.
    class ThingX;
    class agh_hook_flying: ThingX {
        author = "arma-grappling-hook";
        scope = 1;
        scopeCurator = 0;
        displayName = "";
        model = AGH_BARE_HOOK_DRAWN;
        destrType = "DestructNo";
    };
};

class CfgFunctions {
    class agh {
        class throw {
            AGH_CFGFUNC(thrown,thrown);
            AGH_CFGFUNC(hookContact,hookcontact);
            AGH_CFGFUNC(looseStart,loosestart);
            AGH_CFGFUNC(looseFrame,looseframe);
            AGH_CFGFUNC(looseRope,looserope);
            AGH_CFGFUNC(looseDrawn,loosedrawn);
            AGH_CFGFUNC(looseShow,looseshow);
            AGH_CFGFUNC(looseShown,looseshown);
            AGH_CFGFUNC(looseLaid,looselaid);
            AGH_CFGFUNC(looseRemove,looseremove);
            AGH_CFGFUNC(looseTie,loosetie);
            AGH_CFGFUNC(srvTaken,srvtaken);
        };
    };
};

class Extended_FiredBIS_EventHandlers {
    class CAManBase {
        class ADDON {
            firedBIS = "_this call agh_fnc_thrown";
        };
    };
};
class Extended_PreInit_EventHandlers {
    class ADDON {
        init = "call compileScript ['\z\agh\addons\throw\xeh_preinit.sqf', true]";
    };
};
class Extended_PostInit_EventHandlers {
    class ADDON {
        init = "call compileScript ['\z\agh\addons\throw\xeh_postinit.sqf', true]";
    };
};


