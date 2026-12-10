// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_ropeLenRange: the range of the length of rope above a holder's hands, [atTop,
// atBottom], measured from the top of the rope's line (agh_fnc_ropeLine). At the top the feet hang
// AGH_TOP_DROP below it; at the bottom they reach the rope's bottom, or its end above the ground. The hands
// are AGH_ROPE_HANDS_UP above the feet. Works on every machine that has the anchor's state, the server's
// range check of AUTH-06 included.
#include "..\script_component.hpp"

params ["_anchor"];
([_anchor] call agh_fnc_ropeLine) params ["_top", "_bottom"];
private _lenTop = AGH_TOP_DROP - AGH_ROPE_HANDS_UP;
private _feetZ = (_bottom select 2) min ((_top select 2) - AGH_TOP_DROP);
[_lenTop, (((_top select 2) - _feetZ) - AGH_ROPE_HANDS_UP) max _lenTop]
