// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_simWake: sets the rope this machine steps for the anchor moving again, when its holder
// changes or it is drawn by a hold, and starts agh_fnc_simTick's handler if it is not running. [objNull] only
// starts the handler.
#include "..\script_component.hpp"

params ["_anchor"];
if (!isNull _anchor) then {
    private _e = agh_sim get (netId _anchor);
    if (!isNil "_e" && { !(_e get "awake") }) then {
        _e set ["awake", true];
        [_e get "rope"] call agh_fnc_physRest;
    };
};
if (agh_sim_eh < 0) then {
    agh_sim_eh = addMissionEventHandler ["EachFrame", { call agh_fnc_simTick }];
};
