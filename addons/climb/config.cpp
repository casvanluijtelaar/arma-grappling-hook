// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Holding the player on a rope and swinging them on it, climbing over, stamina, and the keys.
#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = "Grappling hooks: climb";
        units[] = {};
        weapons[] = {};
        requiredAddons[] = {"agh_common", "agh_rope", "agh_anims"};
        AGH_PATCH_COMMON;
    };
};

class CfgFunctions {
    class agh {
        class climb {
            AGH_CFGFUNC(setClimbInput,setclimbinput);
            AGH_CFGFUNC(letGo,letgo);
            AGH_CFGFUNC(srvHeight,srvheight);
            AGH_CFGFUNC(srvLeave,srvleave);
            AGH_CFGFUNC(clRelease,clrelease);
            AGH_CFGFUNC(holdStart,holdstart);
            AGH_CFGFUNC(holdFrame,holdframe);
            AGH_CFGFUNC(holdEnd,holdend);
            AGH_CFGFUNC(holdMove,holdmove);
            AGH_CFGFUNC(holdAnim,holdanim);
            AGH_CFGFUNC(wallPose,wallpose);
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
            AGH_CFGFUNC(turnPlace,turnplace);
            AGH_CFGFUNC(turnPose,turnpose);
            AGH_CFGFUNC(footStart,footstart);
            AGH_CFGFUNC(footFrame,footframe);
            AGH_CFGFUNC(footEnd,footend);
            AGH_CFGFUNC(footAtWall,footatwall);
            AGH_CFGFUNC(feetGround,feetground);
            AGH_CFGFUNC(bodyPass,bodypass);
            AGH_CFGFUNC(srvOnFoot,srvonfoot);
            AGH_CFGFUNC(srvCaught,srvcaught);
        };
    };
};

class Extended_PostInit_EventHandlers {
    class ADDON {
        init = "call compileScript ['\z\agh\addons\climb\xeh_postinit.sqf', true]";
    };
};
