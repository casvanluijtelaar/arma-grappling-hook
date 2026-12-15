// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Holding the player on a rope and swinging them on it, climbing over, stamina, and the keys.
#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = "Grappling hooks: climb";
        units[] = {"agh_climbHelper"};
        weapons[] = {};
        requiredAddons[] = {"agh_common", "agh_rope", "agh_anims"};
        AGH_PATCH_COMMON;
    };
};

class CfgVehicles {
    class ThingX;
    // What a climber hangs from (C3's hold, SPK-08): the climber's machine makes it, attaches the climber to it
    // and moves it with the swing; every other machine draws it, and the climber with it, smoothly, as it
    // does a physics object. Hidden by the server, no inventory, not a vehicle, unit or static weapon, and
    // nothing ACE carries, drags or loads.
    class agh_climbHelper: ThingX {
        author = "arma-grappling-hook authors";
        scope = 1;
        scopeCurator = 0;
        displayName = CSTRING(climbHelper);
        model = "\A3\Structures_F\Items\Vessels\CanisterFuel_F.p3d";
        ace_dragging_canDrag = 0;
        ace_dragging_canCarry = 0;
        ace_cargo_canLoad = 0;
        ace_cargo_noRename = 1;
    };
};

class CfgFunctions {
    class agh {
        class climb {
            AGH_CFGFUNC(setClimbInput,setclimbinput);
            AGH_CFGFUNC(letGo,letgo);
            AGH_CFGFUNC(srvHeight,srvheight);
            AGH_CFGFUNC(srvLeave,srvleave);
            AGH_CFGFUNC(srvHideHelper,srvhidehelper);
            AGH_CFGFUNC(clRelease,clrelease);
            AGH_CFGFUNC(holdStart,holdstart);
            AGH_CFGFUNC(holdFrame,holdframe);
            AGH_CFGFUNC(holdEnd,holdend);
            AGH_CFGFUNC(holdAnim,holdanim);
            AGH_CFGFUNC(addClimbActions,addclimbactions);
            AGH_CFGFUNC(setSideInput,setsideinput);
            AGH_CFGFUNC(pushOff,pushoff);
            AGH_CFGFUNC(climbOver,climbover);
            AGH_CFGFUNC(srvClimbOver,srvclimbover);
            AGH_CFGFUNC(climbOverMove,climbovermove);
            AGH_CFGFUNC(swingStep,swingstep);
            AGH_CFGFUNC(keepOut,keepout);
            AGH_CFGFUNC(wallDist,walldist);
            AGH_CFGFUNC(keyHint,keyhint);
            AGH_CFGFUNC(weaponKind,weaponkind);
            AGH_CFGFUNC(weaponMove,weaponmove);
            AGH_CFGFUNC(animOk,animok);
            AGH_CFGFUNC(animSend,animsend);
            AGH_CFGFUNC(srvAnim,srvanim);
            AGH_CFGFUNC(clAnim,clanim);
            AGH_CFGFUNC(ropeTurn,ropeturn);
            AGH_CFGFUNC(ropeFace,ropeface);
        };
    };
};

class Extended_PostInit_EventHandlers {
    class ADDON {
        init = "call compileScript ['\z\agh\addons\climb\xeh_postinit.sqf', true]";
    };
};
