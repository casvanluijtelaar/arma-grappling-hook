// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Finding the mod's own thrown hooks (05-integrations.md, section 4): a vanilla throw through CBA's fired
// handler. The thrower's machine follows its hook and reports its first contact to the server (PR-01).
#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = "Grappling hooks: throw";
        units[] = {};
        weapons[] = {};
        requiredAddons[] = {"agh_common", "agh_items", "agh_rope", "cba_xeh"};
        AGH_PATCH_COMMON;
    };
};

class CfgFunctions {
    class agh {
        class throw {
            AGH_CFGFUNC(thrown,thrown);
            AGH_CFGFUNC(throwSpeed,throwspeed);
            AGH_CFGFUNC(hookContact,hookcontact);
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
