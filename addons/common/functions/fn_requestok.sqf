// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [functionName, arguments, template] call agh_fnc_requestOk: the request checks of AUTH-02 and AUTH-03 that
// every server function runs first. True when the arguments have the template's count and types, the first
// is a unit, and in multiplayer that unit is local to the machine that sent the request. A request that
// fails is logged once, AGH|refused|<function>|<sender>, and gets no answer.
#include "..\script_component.hpp"

params ["_fn", "_args", "_template"];

private _ok = _args isEqualType [] && {_args isEqualTypeArray _template} && {
    private _unit = _args select 0;
    !isNull _unit && {_unit isKindOf "CAManBase"}
};

if (_ok && {isMultiplayer}) then {
    private _unit = _args select 0;
    _ok = if (isRemoteExecuted) then {
        // A headless client's request arrives with sender 0 (test mp-remote-owner).
        remoteExecutedOwner != 0 && {remoteExecutedOwner == owner _unit}
    } else {
        // Called on the server itself: only the player of a player-hosted server, for their own unit.
        hasInterface && {_unit isEqualTo player}
    };
};

if (!_ok) then {
    diag_log text format ["AGH|refused|%1|%2", _fn, [remoteExecutedOwner, "local"] select !isRemoteExecuted];
};
_ok
