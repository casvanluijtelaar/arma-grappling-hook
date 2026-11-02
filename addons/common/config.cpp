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
            AGH_CFGFUNC(findEdgeTop,findedgetop);
            AGH_CFGFUNC(isEdgeHost,isedgehost);
        };
    };
};
