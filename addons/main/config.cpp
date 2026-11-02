// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = "Grappling hooks";
        units[] = {};
        weapons[] = {};
        requiredAddons[] = {"cba_main", "cba_settings", "cba_keybinding", "cba_xeh"};
        AGH_PATCH_COMMON;
    };
};

class Extended_PreInit_EventHandlers {
    class ADDON {
        init = "call compileScript ['\z\agh\addons\main\xeh_preinit.sqf', true]";
    };
};

#include "cfgremoteexec.hpp"
