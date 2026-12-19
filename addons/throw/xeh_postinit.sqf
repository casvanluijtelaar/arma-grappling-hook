// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Post-init on a machine with a player (ROPE-11, C18): a rope that goes up where a hook this machine draws touched
// takes its loose rope's place in the frame it is listed (FB-01); and once a second, a loose rope laid at rest whose
// missed hook has gone goes too.
#include "script_component.hpp"

if (!hasInterface) exitWith {};

["agh_ropeUp", {
    params ["_anchor"];
    private _lip = getPosASL _anchor;
    {
        if ((_y get "state") in ["flying", "landed"] && { ((_y get "eye") distance _lip) < 4 }) then { [_x] call agh_fnc_looseRemove };
    } forEach +agh_loose;
}] call CBA_fnc_addEventHandler;

[{
    { if ((_y get "state") isEqualTo "lying" && { isNull (_y get "holder") }) then { [_x] call agh_fnc_looseRemove } } forEach +agh_loose;
}, 1] call CBA_fnc_addPerFrameHandler;
