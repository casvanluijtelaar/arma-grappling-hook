// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The items. The placed hook (PLC-01) is a CBA miscellaneous item, and carries vanilla stand-in models and
// pictures until M05.
#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = "Grappling hooks: items";
        units[] = {};
        weapons[] = {"agh_placed_short", "agh_placed_long"};
        requiredAddons[] = {"agh_common", "cba_common", "A3_Weapons_F"};
        AGH_PATCH_COMMON;
    };
};

class CfgWeapons {
    class CBA_MiscItem;
    class CBA_MiscItem_ItemInfo;

    class agh_placed_short: CBA_MiscItem {
        author = "arma-grappling-hook authors";
        scope = 2;
        scopeArsenal = 2;
        scopeCurator = 2;
        displayName = CSTRING(placedShort);
        descriptionShort = CSTRING(placedDescription);
        picture = "\A3\Weapons_F\Items\data\UI\gear_Toolkit_CA.paa";
        model = "\A3\Weapons_F\Items\Toolkit";
        // The version of the rope it leaves, "short" or "long" (ITM-02).
        agh_version = "short";
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 35;
        };
    };
    class agh_placed_long: agh_placed_short {
        displayName = CSTRING(placedLong);
        agh_version = "long";
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 66;
        };
    };
};
