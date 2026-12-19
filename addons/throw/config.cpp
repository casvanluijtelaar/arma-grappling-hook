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
            AGH_CFGFUNC(looseStart,loosestart);
            AGH_CFGFUNC(looseFrame,looseframe);
            AGH_CFGFUNC(loosePose,loosepose);
            AGH_CFGFUNC(looseLay,looselay);
            AGH_CFGFUNC(looseRemove,looseremove);
            AGH_CFGFUNC(looseFloor,loosefloor);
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
// A missed hook a machine with a player did not see fly, a joining player's among them, has its loose rope laid
// once it lies at rest where the server laid it (agh_fnc_looseLay, ROPE-11).
class Extended_InitPost_EventHandlers {
    class agh_hook_holder {
        class ADDON {
            init = "if (hasInterface) then { [{ isNull (_this select 0) || { !isNil { (_this select 0) getVariable 'agh_hook_laid' } } }, { [_this select 0] call agh_fnc_looseLay }, [_this select 0], 60] call CBA_fnc_waitUntilAndExecute }";
        };
    };
};

