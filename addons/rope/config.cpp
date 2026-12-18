// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The anchor, the rope's state and the server's rope handlers.
#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = "Grappling hooks: rope";
        units[] = {"agh_anchor", "agh_hook_holder"};
        weapons[] = {};
        requiredAddons[] = {"agh_common", "agh_items"};
        AGH_PATCH_COMMON;
    };
};

class CfgVehicles {
    class Helper_Base_F;
    // The object a rope hangs from, which carries the rope's state (ROPE-08): invisible, no inventory, not a
    // vehicle, unit or static weapon.
    class agh_anchor: Helper_Base_F {
        author = "arma-grappling-hook authors";
        scope = 1;
        scopeCurator = 0;
        displayName = CSTRING(anchor);
        model = "\A3\Weapons_F\empty.p3d";
    };

    class WeaponHolderSimulated;
    // A missed hook (THR-03, C10): a ground holder the server makes at the touched point, with the hook in it,
    // that falls under the engine's physics and lies where it comes to rest. Any player takes the hook with the
    // game's "Take"; an emptied holder goes.
    class agh_hook_holder: WeaponHolderSimulated {
        author = "arma-grappling-hook authors";
        scope = 1;
        scopeCurator = 0;
        displayName = CSTRING(hookHolder);
    };
};

class CfgFunctions {
    class agh {
        class rope {
            AGH_CFGFUNC(placeHook,placehook);
            AGH_CFGFUNC(srvPlace,srvplace);
            AGH_CFGFUNC(srvLanding,srvlanding);
            AGH_CFGFUNC(claimShot,claimshot);
            AGH_CFGFUNC(landingDecide,landingdecide);
            AGH_CFGFUNC(missedHook,missedhook);
            AGH_CFGFUNC(getOn,geton);
            AGH_CFGFUNC(srvGetOn,srvgeton);
            AGH_CFGFUNC(retrieve,retrieve);
            AGH_CFGFUNC(srvRetrieve,srvretrieve);
            AGH_CFGFUNC(clRopeAppeared,clropeappeared);
            AGH_CFGFUNC(ropeCreate,ropecreate);
            AGH_CFGFUNC(ropeRemove,roperemove);
            AGH_CFGFUNC(ropeBroken,ropebroken);
            AGH_CFGFUNC(onDisconnect,ondisconnect);
            AGH_CFGFUNC(ropeLine,ropeline);
            AGH_CFGFUNC(ropePose,ropepose);
            AGH_CFGFUNC(ropeParts,ropeparts);
            AGH_CFGFUNC(ropeCoil,ropecoil);
            AGH_CFGFUNC(ropeSegment,ropesegment);
            AGH_CFGFUNC(ropeObject,ropeobject);
            AGH_CFGFUNC(ropeHands,ropehands);
            AGH_CFGFUNC(ropeLenRange,ropelenrange);
            AGH_CFGFUNC(ropeSetHeight,ropesetheight);
            AGH_CFGFUNC(ropeDraw,ropedraw);
            AGH_CFGFUNC(ropeUndraw,ropeundraw);
            AGH_CFGFUNC(ropeDrawHeld,ropedrawheld);
            AGH_CFGFUNC(ropeReach,ropereach);
            AGH_CFGFUNC(ropeIsFree,ropeisfree);
            AGH_CFGFUNC(setHolder,setholder);
            AGH_CFGFUNC(ropeInReach,ropeinreach);
            AGH_CFGFUNC(addActions,addactions);
            AGH_CFGFUNC(physStep,physstep);
            AGH_CFGFUNC(physBand,physband);
            AGH_CFGFUNC(physMake,physmake);
            AGH_CFGFUNC(physRest,physrest);
            AGH_CFGFUNC(physBlocks,physblocks);
            AGH_CFGFUNC(physCells,physcells);
            AGH_CFGFUNC(physFeed,physfeed);
            AGH_CFGFUNC(simAnchor,simanchor);
            AGH_CFGFUNC(simLoose,simloose);
            AGH_CFGFUNC(simStep,simstep);
            AGH_CFGFUNC(simDraw,simdraw);
            AGH_CFGFUNC(simTick,simtick);
            AGH_CFGFUNC(simWake,simwake);
            AGH_CFGFUNC(simRemove,simremove);
            AGH_CFGFUNC(simFollow,simfollow);
        };
    };
};

class Extended_PreInit_EventHandlers {
    class ADDON {
        init = "call compileScript ['\z\agh\addons\rope\xeh_preinit.sqf', true]";
    };
};
class Extended_PostInit_EventHandlers {
    class ADDON {
        init = "call compileScript ['\z\agh\addons\rope\xeh_postinit.sqf', true]";
    };
};
