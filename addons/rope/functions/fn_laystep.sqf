// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [trace, budget] call agh_fnc_layStep: goes on with a trace (agh_fnc_layNew) for about that many units of work, a
// unit being a ray with the script around it, and returns the units it took (SPK-07; the prototype's layAlong with
// its recursion written out as a stack, so that a frame can stop anywhere). Its phases:
//   begin     the surface under the flight's end
//   stretch   rays down from the arc every spacing, and between each two neighbours: the gap halved where the height
//             jumps, else a ray from hit to hit, and where it is blocked rays down at both sides of what stands there
//   catch     the profile simplified and the lip a hook at its end is dragged back to, which then ends it
//   before    where a catch was looked for, the stretch from the thrower up to what was looked at for it
//   corners   simplified
//   taut      pulled taut
//   lay       laid to its length from the hook, and its upright parts found
//   faces     the face each upright part hangs on, for the way a climber faces: a level ray along the throw, and where
//             that meets none within 0.01 m of the rope, rays from all round, of which the surface nearest it counts
//   done      result is [] with no rope, else [corners ASL from the hook on, length left over, parts], a part being
//             [first, last, facing, found]: indexes into the corners, the direction out over the drop in degrees and
//             whether a ray met the face; without one it is the way of the throw
#include "..\script_component.hpp"
#include "..\lay_component.hpp"

params ["_t", "_budget"];
private _o = _t get "opts";
(_t get "plane") params ["_ox", "_oy", "_ux", "_uy"];
(_t get "arc") params ["_touch", "_height", "_m", "_k"];
private _ign = _t get "ign";
private _solid = _t get "solid";
private _past = _t get "past";
private _used = 0;
private _rays = 0;
private _hit = [];
private _from = [];
private _to = [];

// s call _down: the first surface under the arc there, [s, height]. One ray.
private _down = {
    private _x0 = _ox + _ux * _this;
    private _y0 = _oy + _uy * _this;
    private _d = _touch - _this;
    private _z = if (_d < 0) then { _height max (_t get "endZ") } else { _height - _d * (_m + _k * _d) };
    _from = [_x0, _y0, _z];
    _to = [_x0, _y0, (_z min (getTerrainHeightASL [_x0, _y0])) - 1];
    LAY_RAY(_hit,_from,_to);
    _rays = _rays + 1;
    [_this, if (_hit isEqualTo []) then { getTerrainHeightASL [_x0, _y0] } else { (_hit select 0) select 2 }]
};

// [s, height] call _add: the next point of the profile. On level ground only the two ends of a run are kept, so that
// what comes after has fewer to look at.
private _add = {
    private _c = count _profile;
    if (_c > 1 && { abs ((_this select 1) - ((_profile select (_c - 1)) select 1)) < 0.001 } && { abs ((_this select 1) - ((_profile select (_c - 2)) select 1)) < 0.001 }) then {
        _profile set [_c - 1, _this];
    } else { _profile pushBack _this };
};

private _going = true;
while { _going && { _used < _budget } } do {
    switch (_t get "phase") do {
        case "begin": {
            private _span = _t get "span";
            private _x0 = _ox + _ux * _span;
            private _y0 = _oy + _uy * _span;
            private _z = _t get "endZ";
            _from = [_x0, _y0, _z];
            _to = [_x0, _y0, (_z min (getTerrainHeightASL [_x0, _y0])) - 1];
            LAY_RAY(_hit,_from,_to);
            _rays = _rays + 1;
            _used = _used + 1;
            private _end = [_span, if (_hit isEqualTo []) then { _z } else { (_hit select 0) select 2 }];
            private _near = _t get "near";
            // start, end, how many spacings, how many are done
            // The few metres that decide a catch are looked at no coarser than LAY_CATCH_SPACING, so that no lip is missed.
            private _spacing = (_o get "spacing") min ([1e3, LAY_CATCH_SPACING] select ((_t get "lip") isEqualTo []));
            _t set ["part", [_near, _end, (ceil ((_span - _near) / _spacing)) max 1, -1]];
            _t set ["phase", "stretch"];
        };
        case "stretch": {
            private _profile = _t get "profile";
            private _stack = _t get "stack";
            private _part = _t get "part";
            _part params ["_start", "_end", "_n", "_i"];
            private _whole = (_end select 0) - _start;
            private _edge = _o get "edge";
            private _jump = _o get "jump";
            private _nudge = _o get "nudge";
            private _link = _o get "link";
            private _refine = _o get "refine";
            private _more = true;
            while { _more && { _used < _budget } } do {
                private _r0 = _rays;
                private _fast = 0;
                if (_stack isNotEqualTo []) then {
                    private _e = _stack deleteAt (count _stack - 1);
                    // A point goes into the profile; a gap, [point, point, depth], is looked into. What belongs in it is
                    // put on the stack last point first, so it comes off in order.
                    if (count _e == 2) exitWith { _e call _add; _fast = 0.1 };
                    _e params ["_a", "_b", "_depth"];
                    _a params ["_as", "_ah"];
                    _b params ["_bs", "_bh"];
                    private _ds = _bs - _as;
                    private _dh = abs (_bh - _ah);
                    if (_ds <= _edge || { _depth > LAY_DEPTH }) exitWith {};
                    if (_dh > _jump && { _dh > LAY_STEEP * _ds }) exitWith {
                        if (!_refine) exitWith {};
                        private _mid = ((_as + _bs) / 2) call _down;
                        _stack pushBack [_mid, _b, _depth + 1];
                        _stack pushBack _mid;
                        _stack pushBack [_a, _mid, _depth + 1];
                    };
                    if (!_link) exitWith {};
                    private _pa = [_ox + _ux * _as, _oy + _uy * _as, _ah + LAY_LIFT];
                    private _pb = [_ox + _ux * _bs, _oy + _uy * _bs, _bh + LAY_LIFT];
                    LAY_RAY(_hit,_pa,_pb);
                    _rays = _rays + 1;
                    if (_hit isEqualTo []) exitWith {};
                    // Something stands between them. Its near face is where this ray stopped, its far face where the one
                    // back does.
                    private _nearS = (((_hit select 0) select 0) - _ox) * _ux + (((_hit select 0) select 1) - _oy) * _uy;
                    LAY_RAY(_hit,_pb,_pa);
                    _rays = _rays + 1;
                    private _farS = if (_hit isEqualTo []) then { _nearS } else { (((_hit select 0) select 0) - _ox) * _ux + (((_hit select 0) select 1) - _oy) * _uy };
                    private _found = [];
                    private _last = _as;
                    {
                        if (_x > _last + _nudge / 2 && { _x < _bs }) then {
                            _found pushBack (_x call _down);
                            _last = _x;
                        };
                    } forEach [_nearS - _nudge, _nearS + _nudge, _farS - _nudge, _farS + _nudge];
                    private _inner = _found findIf { (_x select 0) >= _nearS };
                    for "_q" from (count _found - 1) to 0 step -1 do {
                        _stack pushBack (_found select _q);
                        if (_inner >= 0 && { _q == _inner + 1 } && { ((_found select _q) select 0) <= _farS }) then {
                            _stack pushBack [_found select _inner, _found select _q, _depth + 1];
                        };
                    };
                } else {
                    if (_i < 0) exitWith {
                        _profile pushBack (_start call _down);
                        _i = 0;
                    };
                    if (_i >= _n) exitWith { _more = false };
                    // As many points as fit in what is left of the frame, their rays down in one command and the rays from
                    // hit to hit in another, which costs a fraction of one at a time.
                    private _take = (_n - _i) min (1 max floor ((_budget - _used) / LAY_UNITS_PAIR));
                    private _lines = [];
                    private _ss = [];
                    for "_q" from (_i + 1) to (_i + _take) do {
                        if (_q < _n) then {
                            private _s = _start + _whole * _q / _n;
                            private _d = _touch - _s;
                            private _x0 = _ox + _ux * _s;
                            private _y0 = _oy + _uy * _s;
                            private _z = if (_d < 0) then { _height max (_t get "endZ") } else { _height - _d * (_m + _k * _d) };
                            _ss pushBack _s;
                            _lines pushBack [[_x0, _y0, _z], [_x0, _y0, (_z min (getTerrainHeightASL [_x0, _y0])) - 1], _ign, objNull, true, 1, "GEOM", "VIEW"];
                        };
                    };
                    private _new = [];
                    if (_lines isNotEqualTo []) then {
                        {
                            private _h = _x param [0, []];
                            private _s = _ss select _forEachIndex;
                            if (_h isEqualTo [] || { !isNull (_h select 2) && { !((_h select 2) in _solid) } }) then {
                                _new pushBack (_s call _down);
                            } else { _new pushBack [_s, (_h select 0) select 2] };
                        } forEach (lineIntersectsSurfaces [_lines]);
                        _rays = _rays + count _lines;
                    };
                    _i = _i + _take;
                    if (_i >= _n) then { _new pushBack _end };
                    // The rays from hit to hit, but where the height jumps.
                    private _a = _profile select -1;
                    private _links = [];
                    private _which = _new apply {
                        _x params ["_bs", "_bh"];
                        _a params ["_as", "_ah"];
                        _a = _x;
                        private _dh = abs (_bh - _ah);
                        if (_dh > _jump && { _dh > LAY_STEEP * (_bs - _as) }) then { -1 } else {
                            _links pushBack [[_ox + _ux * _as, _oy + _uy * _as, _ah + LAY_LIFT], [_ox + _ux * _bs, _oy + _uy * _bs, _bh + LAY_LIFT], _ign, objNull, true, 1, "GEOM", "VIEW"]
                        }
                    };
                    private _met = [];
                    if (_link && { _links isNotEqualTo [] }) then {
                        _met = lineIntersectsSurfaces [_links];
                        _rays = _rays + count _links;
                    };
                    // Clear ones go into the profile; from the first that is not, the rest go on the stack in their order.
                    _a = _profile select -1;
                    private _later = [];
                    {
                        private _w = _which select _forEachIndex;
                        private _clear = _w >= 0 && { !_link || { ((_met select _w) isEqualTo []) } };
                        if (_later isEqualTo [] && _clear) then { _x call _add } else {
                            if (!_clear) then { _later pushBack [_a, _x, 0] };
                            _later pushBack _x;
                        };
                        _a = _x;
                    } forEach _new;
                    reverse _later;
                    _stack append _later;
                    _fast = _take * LAY_UNITS_PAIR;
                };
                _used = _used + (if (_fast > 0) then { _fast } else { _rays - _r0 });
            };
            _part set [3, _i];
            if (!_more) then {
                private _tail = _t get "tail";
                if (_tail isNotEqualTo []) exitWith {
                    // The stretch before the catch ends on the first point of what was looked at for it.
                    _profile deleteAt (count _profile - 1);
                    _profile append _tail;
                    _t set ["simple", []];
                    _t set ["phase", "corners"];
                };
                private _lip = _t get "lip";
                if (_lip isNotEqualTo []) then {
                    _profile pushBack [((_end select 0) + _nudge) max (_lip select 0), _lip select 1];
                    _t set ["phase", "corners"];
                } else { _t set ["phase", "catch"] };
            };
        };
        case "catch";
        case "corners": {
            private _profile = _t get "profile";
            private _st = _t get "simple";
            if (_st isEqualTo []) then {
                private _keep = _profile apply { false };
                _keep set [0, true];
                _keep set [count _keep - 1, true];
                _st = [_profile, _keep, [[0, count _profile - 1]], [], _o get "tolerance"];
                _t set ["simple", _st];
            };
            if ((_st select 2) isNotEqualTo [] || { (_st select 3) isNotEqualTo [] }) exitWith {
                _used = _used + ((([_st, ((_budget - _used) max 1) * LAY_LOOKS] call agh_fnc_laySimplify) / LAY_LOOKS) max 1);
            };
            private _need = 1 + (count _profile) / LAY_KEEP;
            if (_used > 0 && { _used + _need > _budget }) exitWith { _going = false };
            _used = _used + _need;
            private _keep = _st select 1;
            private _at = [];
            { if (_x) then { _at pushBack _forEachIndex } } forEach _keep;
            private _corners = _at apply { _profile select _x };
            if ((_t get "phase") isEqualTo "catch") exitWith {
                private _lip = [_corners, _o] call agh_fnc_layLip;
                if (_lip >= 0) then {
                    _t set ["caught", true];
                    _profile resize ((_at select _lip) + 1);
                };
                _t set ["simple", []];
                if (_lip < 0 && { _t get "mustCatch" }) exitWith { _t set ["phase", "done"] };
                private _near = _t get "near";
                private _first = _t get "first";
                if (_near <= _first) exitWith { _t set ["phase", "corners"] };
                _t set ["tail", _profile];
                _t set ["profile", []];
                _t set ["part", [_first, _profile select 0, (ceil ((_near - _first) / (_o get "spacing"))) max 1, -1]];
                _t set ["phase", "stretch"];
            };
            _t set ["taut", [_corners, _o get "standDepth", _o get "bridge"]];
            _t set ["phase", "taut"];
        };
        case "taut": {
            private _st = _t get "taut";
            _used = _used + ((([_st, ceil (((_budget - _used) max 1) * LAY_LOOKS_TAUT)] call agh_fnc_layTaut) / LAY_LOOKS_TAUT) max 0.3);
            if ((_st param [3, 0]) == 3) then {
                _t set ["taut", _st select 0];
                _t set ["phase", "lay"];
            };
        };
        case "lay": {
            private _corners = _t get "taut";
            private _need = ceil ((count _corners) * LAY_UNITS_LAY);
            if (_used > 0 && { _used + _need > _budget }) exitWith { _going = false };
            _used = _used + _need;
            reverse _corners;
            // A rope that goes down from a lip with no arc ends at the first thing under it that can be stood on, as the
            // taut rope has it: no steeper than what is climbed, over the stand depth. Over anything else it goes on down,
            // and it ends at its last foot where that leads nowhere or up.
            if (_t getOrDefault ["foot", false]) then {
                private _foot = 0;
                private _i = 1;
                private _on = true;
                while { _on && { _i < count _corners } } do {
                    (_corners select (_i - 1)) params ["_as", "_ah"];
                    (_corners select _i) params ["_bs", "_bh"];
                    private _rise = LAY_STEEP * abs (_bs - _as);
                    if (_ah - _bh > _rise) then { _foot = _i } else {
                        _on = _bh - _ah <= _rise && { _foot == 0 || { abs (_bs - ((_corners select _foot) select 0)) < (_o get "standDepth") } };
                    };
                    _i = _i + 1;
                };
                if (_foot == 0) then {
                    private _heights = _corners apply { _x select 1 };
                    _foot = _heights find (selectMin _heights);
                };
                _corners resize (_foot + 1);
            };
            ([_corners, _o get "length"] call agh_fnc_layLength) params ["_laid", "_spare"];
            _t set ["laid", _laid];
            _t set ["spare", _spare];
            _t set ["climbs", [_laid] call agh_fnc_layClimbs];
            _t set ["parts", []];
            _t set ["phase", "faces"];
        };
        case "faces": {
            private _laid = _t get "laid";
            private _climbs = _t get "climbs";
            private _parts = _t get "parts";
            if (count _parts >= count _climbs) exitWith {
                _t set ["result", [_laid apply { [_ox + _ux * (_x select 0), _oy + _uy * (_x select 0), _x select 1] }, _t get "spare", _parts]];
                _t set ["phase", "done"];
            };
            (_climbs select (count _parts)) params ["_i", "_j"];
            (_laid select _i) params ["", "_ih"];
            (_laid select _j) params ["", "_jh"];
            // The face is on the hook's side of a part that hangs down from the hook, on the thrower's of one that goes
            // down the far side of something.
            private _in = [-1, 1] select (_ih > _jh);
            private _facing = [];
            private _reach = 0;
            // One height a turn of this loop: half way up first; last just under the top, where a part that hangs free of
            // everything below it leaves the edge of a balcony or a roof.
            private _tall = abs (_ih - _jh);
            private _heights = [0.5, 0.3, 0.7, 0.9, 1 - 0.1 / _tall, 1 - 0.04 / _tall];
            private _no = _t getOrDefault ["height", 0];
            private _h = (_ih min _jh) + _tall * (_heights select _no);
            // Where the rope is at that height.
            private _q = _i + 1;
            while { _q < _j && { (((_laid select _q) select 1) > _h) isEqualTo (_ih > _h) } } do { _q = _q + 1 };
            (_laid select (_q - 1)) params ["_as", "_ah"];
            (_laid select _q) params ["_bs", "_bh"];
            private _s = _as + (_bs - _as) * ([0, (_h - _ah) / (_bh - _ah)] select (abs (_bh - _ah) > 0.001));
            private _rope = [_ox + _ux * _s, _oy + _uy * _s, _h];
            _from = _rope vectorAdd [-_in * 0.3 * _ux, -_in * 0.3 * _uy, 0];
            _to = _rope vectorAdd [_in * 0.3 * _ux, _in * 0.3 * _uy, 0];
            LAY_RAY(_hit,_from,_to);
            _rays = _rays + 1;
            _used = _used + 1;
            if (_hit isNotEqualTo [] && { abs ((_hit select 1) select 2) < 0.7 } && { (_hit select 0) distance _rope < 0.01 }) then { _facing = _hit select 1 } else {
                _reach = 1;
                private _lines = LAY_ROUND apply {
                    private _w = [_x select 0, _x select 1, 0];
                    [_rope vectorAdd _w, _rope vectorDiff _w, _ign, objNull, true, 1, "GEOM", "VIEW"]
                };
                {
                    _hit = _x param [0, []];
                    (_lines select _forEachIndex) params ["_from", "_to"];
                    if (_hit isNotEqualTo [] && { !isNull (_hit select 2) } && { !((_hit select 2) in _solid) }) then {
                        _hit = [_from, _to, _ign, _solid, _past] call agh_fnc_layPast;
                    };
                    if (_hit isNotEqualTo [] && { abs ((_hit select 1) select 2) < 0.7 }) then {
                        private _d = (_hit select 0) distance _rope;
                        // One that begins in a solid says nothing.
                        if (_d < _reach && { (_hit select 0) distance _from > 0.01 }) then { _reach = _d; _facing = _hit select 1 };
                    };
                } forEach (lineIntersectsSurfaces [_lines]);
                _rays = _rays + count _lines;
                _used = _used + LAY_UNITS_ROUND;
            };
            // A part that hangs clear of what is under its edge takes the face nearest to it at any of the first four
            // heights, not one that stands beside it at one.
            private _best = _t getOrDefault ["best", [1, []]];
            if (_facing isNotEqualTo [] && { _reach < (_best select 0) }) then { _best = [_reach, _facing] };
            if ((_best select 0) > 0.1 && { _no < ([3, count _heights - 1] select ((_best select 1) isEqualTo [])) }) exitWith {
                _t set ["best", _best];
                _t set ["height", _no + 1];
            };
            _facing = _best select 1;
            private _found = _facing isNotEqualTo [];
            _t set ["best", [1, []]];
            _t set ["height", 0];
            if (!_found) then { _facing = [-_in * _ux, -_in * _uy, 0] };
            _parts pushBack [_i, _j, (((_facing select 0) atan2 (_facing select 1)) + 360) mod 360, _found];
        };
        default { _going = false };
    };
};
_t set ["rays", (_t get "rays") + _rays];
_used
