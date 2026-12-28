// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_layDraw, on a machine with a player: draws a laid rope once, as agh_fnc_layPose has it, with
// local simple objects of the game's rope segment model, one from each point to the next (agh_fnc_ropeObject, ROPE-05),
// and the bare hook. It keeps them in agh_rope_drawn and the points in the anchor's agh_ropeDrawn as agh_fnc_ropeDraw
// does, so agh_fnc_ropeShow and agh_fnc_ropeUndraw serve both. Nothing runs for it after that (PERF-01).
#include "..\script_component.hpp"

params ["_anchor"];
private _key = netId _anchor;
if (_key in agh_rope_drawn) exitWith {};
([_anchor] call agh_fnc_layPose) params ["_pts", "_coil", "_hookAt"];
private _all = _pts + _coil;
private _objs = [];
for "_i" from 1 to (count _all - 1) do {
    private _o = [_all select (_i - 1)] call agh_fnc_ropeObject;
    [_o, _all select (_i - 1), _all select _i] call agh_fnc_ropeSegment;
    _objs pushBack _o;
};
_hookAt params ["_pos", "_dir", "_up"];
private _hook = createSimpleObject [AGH_BARE_HOOK_DRAWN, _pos, true];
_hook setVectorDirAndUp [_dir, _up];
_hook setPosASL _pos;
private _hang = _objs select [0, count _pts - 1];
agh_rope_drawn set [_key, [_anchor, _hang, _objs select [count _pts - 1], [], count _coil, diag_tickTime, _hook, _hang]];
_anchor setVariable ["agh_ropeDrawn", _all];
