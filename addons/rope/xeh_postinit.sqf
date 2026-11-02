// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Post-init: the server starts the rope count; a machine with a player adds the player's actions to each
// unit it controls (C6).
#include "script_component.hpp"

if (isServer) then {
    agh_ropeCount = 0;
    publicVariable "agh_ropeCount";
};

if (hasInterface) then {
    ["unit", {
        params ["_unit"];
        [_unit] call agh_fnc_addActions;
    }, true] call CBA_fnc_addPlayerEventHandler;
};
