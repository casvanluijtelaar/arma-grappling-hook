// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, itemClass, lipASL, facing, length, source] call agh_fnc_layFromLip, on the server: queues the rope of a hook put
// on a lip the edge check found, which has no arc (PLC-02, PR-05 step 4). It goes straight down the drop from
// the lip: what lies out over the drop is traced, as far as the rope is long or to just short of what stands higher than
// the lip, and agh_fnc_layStep ends it at the first thing there that can be stood on. Returns the landing.
#include "..\script_component.hpp"

params ["_unit", "_item", "_lip", "_facing", "_length", "_source"];
private _out = [sin _facing, cos _facing, 0];
private _o = [agh_lay_spacing, _length] call agh_fnc_layOptions;
private _from = _lip vectorAdd (_out vectorMultiply 0.02) vectorAdd [0, 0, 0.05];
private _l = [_lip vectorAdd (_out vectorMultiply _length), _lip, [0, 0, 1], [], objNull, _o, _unit] call agh_fnc_layLanding;
private _hit = [_from, _lip vectorAdd (_out vectorMultiply _length) vectorAdd [0, 0, 0.05], _unit, _l get "solid", _l get "past"] call agh_fnc_layPast;
private _far = if (_hit isEqualTo []) then { _length } else { ((_hit select 0) distance2D _lip) - 0.05 max 0.1 };
private _origin = _lip vectorAdd (_out vectorMultiply _far);
_origin set [2, _from select 2];
private _trace = [_origin, _from, [_far, _from select 2, 0, 0], _o, [_far, _lip select 2], false, _l get "solid", _l get "past", _unit] call agh_fnc_layNew;
_trace set ["foot", true];
_l set ["origin", _origin];
_l set ["trace", _trace];
_l set ["stage", "trace"];
[_l, _unit, _item, _source] call agh_fnc_layAdd
