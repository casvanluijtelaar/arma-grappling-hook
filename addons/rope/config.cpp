// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The anchor, the rope's state and the server's rope handlers.
#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = "Grappling hooks: rope";
        units[] = {"agh_anchor", "agh_hook_holder", "agh_hook_falling"};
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
    // that falls under the engine's physics and lies where it comes to rest, flat on what it rests on
    // (agh_fnc_hookRest). It shows the bare hook, its model having no proxy to draw what it holds, and every machine
    // with a player draws its loose rope (ROPE-11). Any player takes the hook with the game's "Take"; an emptied
    // holder goes.
    class agh_hook_holder: WeaponHolderSimulated {
        author = "arma-grappling-hook authors";
        scope = 1;
        scopeCurator = 0;
        displayName = CSTRING(hookHolder);
        model = AGH_BARE_HOOK_MODEL;
    };

    class ThingX;
    // A hook that falls and slides until its rope is laid from where it lies (THR-03): the bare hook under the engine's
    // physics, made by the server and gone as its rope is laid. It has no inventory, so the game offers no Take at it;
    // a ground holder with nothing in it is one the game deletes in the next frame.
    class agh_hook_falling: ThingX {
        author = "arma-grappling-hook authors";
        scope = 1;
        scopeCurator = 0;
        displayName = CSTRING(hookHolder);
        model = AGH_BARE_HOOK_MODEL;
        destrType = "DestructNo";
    };
};

class CfgFunctions {
    class agh {
        class rope {
            AGH_CFGFUNC(placeHook,placehook);
            AGH_CFGFUNC(lipHook,liphook);
            AGH_CFGFUNC(srvPlace,srvplace);
            AGH_CFGFUNC(srvLanding,srvlanding);
            AGH_CFGFUNC(claimShot,claimshot);
            AGH_CFGFUNC(landingDecide,landingdecide);
            AGH_CFGFUNC(missedHook,missedhook);
            AGH_CFGFUNC(hookFall,hookfall);
            AGH_CFGFUNC(hookRest,hookrest);
            AGH_CFGFUNC(getOn,geton);
            AGH_CFGFUNC(srvGetOn,srvgeton);
            AGH_CFGFUNC(retrieve,retrieve);
            AGH_CFGFUNC(srvRetrieve,srvretrieve);
            AGH_CFGFUNC(clRopeAppeared,clropeappeared);
            AGH_CFGFUNC(ropeCreate,ropecreate);
            AGH_CFGFUNC(anchorUp,anchorup);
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
            AGH_CFGFUNC(ropeShow,ropeshow);
            AGH_CFGFUNC(ropeDrawHeld,ropedrawheld);
            AGH_CFGFUNC(ropeReach,ropereach);
            AGH_CFGFUNC(ropeIsFree,ropeisfree);
            AGH_CFGFUNC(setHolder,setholder);
            AGH_CFGFUNC(ropeInReach,ropeinreach);
            AGH_CFGFUNC(addActions,addactions);
            // The laid rope, off (agh_lay_live).
            AGH_CFGFUNC(layDecide,laydecide);
            AGH_CFGFUNC(flightBack,flightback);
            AGH_CFGFUNC(layAside,layaside);
            AGH_CFGFUNC(layOptions,layoptions);
            AGH_CFGFUNC(layArc,layarc);
            AGH_CFGFUNC(layLanding,laylanding);
            AGH_CFGFUNC(layAdvance,layadvance);
            AGH_CFGFUNC(layTouch,laytouch);
            AGH_CFGFUNC(layAbove,layabove);
            AGH_CFGFUNC(layNew,laynew);
            AGH_CFGFUNC(layStep,laystep);
            AGH_CFGFUNC(layPast,laypast);
            AGH_CFGFUNC(laySimplify,laysimplify);
            AGH_CFGFUNC(layLip,laylip);
            AGH_CFGFUNC(layTaut,laytaut);
            AGH_CFGFUNC(layLength,laylength);
            AGH_CFGFUNC(layClimbs,layclimbs);
            AGH_CFGFUNC(layQueue,layqueue);
            AGH_CFGFUNC(layTick,laytick);
            AGH_CFGFUNC(layPlace,layplace);
            AGH_CFGFUNC(layDraw,laydraw);
            AGH_CFGFUNC(layPose,laypose);
            AGH_CFGFUNC(seaTop,seatop);
            AGH_CFGFUNC(layAdd,layadd);
            AGH_CFGFUNC(layFromLip,layfromlip);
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
