// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = "Grappling hooks: common";
        units[] = {};
        weapons[] = {};
        requiredAddons[] = {"agh_main"};
        AGH_PATCH_COMMON;
    };
};

class CfgFunctions {
    class agh {
        class common {
            AGH_CFGFUNC(requestOk,requestok);
            AGH_CFGFUNC(fromServer,fromserver);
            AGH_CFGFUNC(answer,answer);
            AGH_CFGFUNC(clAnswer,clanswer);
            AGH_CFGFUNC(hint,hint);
            AGH_CFGFUNC(edgeRay,edgeray);
            AGH_CFGFUNC(edgeDown,edgedown);
            AGH_CFGFUNC(isEdgeHost,isedgehost);
            AGH_CFGFUNC(edgeJudge,edgejudge);
            AGH_CFGFUNC(edgeWalk,edgewalk);
            AGH_CFGFUNC(findEdge,findedge);
            AGH_CFGFUNC(findEdgeTop,findedgetop);
            AGH_CFGFUNC(findStepTop,findsteptop);
            AGH_CFGFUNC(roomCheck,roomcheck);
            AGH_CFGFUNC(playSound,playsound);
        };
    };
};

// The catch and miss sounds, and the one cling of every hook that lands with agh_lay_live on (FB-02, SIG-01): vanilla files until the mod has its own, each heard to about 50 m.
// The server plays them once at a point with agh_fnc_playSound.
class CfgSounds {
    class agh_snd_catch {
        name = "Grappling hooks: catch";
        sound[] = {"A3\Sounds_F\weapons\Grenades\handgrenade_drops\handg_drop_Metal_1.wss", 3, 1, 50};
        titles[] = {};
    };
    class agh_snd_cling: agh_snd_catch {
        name = "Grappling hooks: cling";
    };
    class agh_snd_miss {
        name = "Grappling hooks: miss";
        sound[] = {"A3\Sounds_F\arsenal\sfx\bullet_hits\soft_ground_01.wss", 3, 0.8, 50};
        titles[] = {};
    };
};
