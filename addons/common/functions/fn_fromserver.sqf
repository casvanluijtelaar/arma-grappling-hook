// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// call agh_fnc_fromServer: true when the running client function was sent by the server or called on this
// machine, so no client can call the mod's functions on another client (AUTH-07).
#include "..\script_component.hpp"

!isRemoteExecuted || {remoteExecutedOwner == 2}
