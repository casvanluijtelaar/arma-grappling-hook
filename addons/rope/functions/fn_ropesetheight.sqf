// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor, heightOnRope] call agh_fnc_ropeSetHeight, on the server: keeps the holder's height on the rope, the
// height of their hands above the lowest point the hands reach, and so the length of rope above the hands
// (agh_fnc_ropeLenRange). Every machine draws the rope through the holder's hands only within that length
// plus the range tolerance (AUTH-06), so the server shares the length, agh_rope_above on the anchor, each
// time it has moved 0.25 m from the length it last shared.
#include "..\script_component.hpp"

params ["_anchor", "_height"];
([_anchor] call agh_fnc_ropeLenRange) params ["_lenTop", "_lenMax"];
_height = (_height max 0) min (_lenMax - _lenTop);
_anchor setVariable ["agh_rope_height", _height];
private _len = _lenMax - _height;
if (abs (_len - (_anchor getVariable ["agh_rope_above", -1e9])) >= 0.25) then {
    _anchor setVariable ["agh_rope_above", _len, true];
};
