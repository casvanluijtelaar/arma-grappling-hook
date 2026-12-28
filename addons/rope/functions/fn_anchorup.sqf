// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_anchorUp, on the server, once the anchor carries its rope's state: from here on the rope comes
// down as broken when its anchor goes, and every machine lists and draws it, by the one join-in-progress entry tied to
// the anchor (C5, PR-12).
#include "..\script_component.hpp"

params ["_anchor"];
// An anchor the engine, a mission script or another mod deletes or destroys takes its rope down as broken
// (ROPE-07). The mod's own removal marks the anchor first, so these handlers leave it alone.
_anchor addEventHandler ["Deleted", { [_this select 0] call agh_fnc_ropeBroken }];
_anchor addEventHandler ["Killed", {
    params ["_anchor"];
    [_anchor] call agh_fnc_ropeBroken;
    deleteVehicle _anchor;
}];
[_anchor] remoteExecCall ["agh_fnc_clRopeAppeared", 0, _anchor];
