// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [startASL, toward, maxWalk, floorLevel, further, steps] call agh_fnc_edgeWalk: from a point on a surface, walks
// toward the rope's side (horizontal) the way a hook is dragged when the rope is pulled, and judges each place
// the surface falls away (agh_fnc_edgeJudge), until one is an edge or the walk has gone maxWalk, or maxWalk
// plus further for the top of a railing, parapet or sill (ROPE-03). floorLevel is whether the start lies on a
// top as level as the top-normal setting. steps is whether a hook's drag goes on down a step whose top the walk's
// own probe misses, as across a gap between the lip and the top below it (a landing, ROPE-03: "down any step").
// Returns [found, reason, lipASL, host].
//
// Steps of 0.1 m. Each probe starts the catch height above the surface, so the hook is dragged up and over what
// rises in its way (a railing, a parapet, a sill), and reaches the drop setting below it. The surface falls
// away where nothing lies within the drop setting below, or where it falls more than 0.3 m in a step (a face
// steeper than about 70 degrees), and a level top ends where it turns down into a face; a fall that is not an
// edge is a step the hook is dragged down, and at most three are judged. A probe goes across a gap narrower
// than 0.1 m (agh_fnc_edgeDown). A railing or a sheet thinner than a step is found by a ray along the walk at the hook's
// height where the surface seems to fall away or goes on level; the hook is dragged up onto its top, and the lip
// is there.
#include "..\script_component.hpp"

params ["_t", "_u", "_max", "_floorLevel", ["_further", 0], ["_steps", false]];
// Beyond maxWalk, up to maxWalk plus further, the walk goes on across the floor and takes only a lip that is the
// top of a railing, parapet or sill: more than 0.3 m and no more than the catch height above where it started.
private _z0 = _t select 2;
// Heights against the catch height are judged to 0.05 m (ROPE-03): a 1 m parapet stands within a few
// millimetres of 1 m, as the rim of Land_Cargo_HQ_V1_F stands 1.003 m above its roof.
private _faceH = agh_edgeCatchHeight + 0.05;
private _drop = agh_edgeDrop;
private _depth = agh_edgeTopDepth;
private _topN = agh_edgeTopNormal;
private _z = _t select 2;
private _last = 0;
// The level surface the hook has crossed: the longest run of level steps, and where the last one was. A lip up
// to 0.6 m beyond a level run the top-depth setting long holds the hook: a rounded shoulder, or a railing,
// parapet or sill the hook is dragged up onto.
// A hook on a level top lies on all of it, so the run counts the level top behind it too, up to the top-depth
// setting: a hook that lands just behind a parapet lies on the floor behind it.
private _run = [0, 0.1] select _floorLevel;
if (_floorLevel) then {
    for "_b" from 0.05 to (_depth + 0.01) step 0.05 do {
        private _pb = _t vectorAdd (_u vectorMultiply -_b);
        private _hb = [[_pb select 0, _pb select 1, _z + 0.15], [_pb select 0, _pb select 1, _z - 0.15]] call agh_fnc_edgeRay;
        if (_hb isEqualTo []) then { _hb = [[_pb select 0, _pb select 1, _z + 0.15], [_pb select 0, _pb select 1, _z - 0.15], _u, _z, _hb] call agh_fnc_edgeDown };
        if (_hb isEqualTo [] || { ((_hb select 1) select 2) < _topN }) exitWith {};
        _run = 0.1 + _b;
    };
};
private _bestRun = _run;
private _lastLevel = [-1, 0] select _floorLevel;
// The level run the last level step ended, its height, and where the walk last judged a fall: a top that rounds
// over to a lip (ROPE-03 part 1) is that run, the top-depth setting long, within 1.2 m before the lip with no fall
// judged between, which the walk has already crossed, so the judge need not look for it again.
private _levelRun = _run;
private _levelZ = _z;
private _judgedAt = -1;
private _res = [false, "no lip within reach", [], objNull];
private _obst = [];
private _obstS = -1;
private _done = false;
private _judged = 0;
for "_s" from 0.1 to (_max + _further + 0.05) step 0.1 do {
    if (_done) exitWith {};
    private _beyond = _s > _max + 0.05;
    private _p = _t vectorAdd (_u vectorMultiply _s);
    private _pt = [_p select 0, _p select 1, _z + _faceH];
    private _pd = [_p select 0, _p select 1, _z - _drop];
    private _h = EDGE_RAY(_pt,_pd);
    if (_h isEqualTo [] || { ((_h select 0) select 2) < _z - 0.3 }) then { _h = [_pt, _pd, _u, _z, _h] call agh_fnc_edgeDown };
    // A probe whose first surface faces down started inside something solid: the hook cannot be dragged there.
    if (_h isNotEqualTo [] && { ((_h select 1) select 2) < 0 }) exitWith {};
    private _hz = if (_h isEqualTo []) then { -1e6 } else { (_h select 0) select 2 };
    private _climbed = false;
    // Where the surface falls away, and where it goes on level: a parapet or railing thinner than a step can
    // stand between two probes that both find the floor, the one behind it and a ledge in front. On a level
    // surface only a level top more than 0.3 m up counts, so the rise of a rough top is walked as before.
    if (_hz < _z - 0.3 || { _hz <= _z + 0.15 }) then {
        private _pl = _t vectorAdd (_u vectorMultiply _last);
        private _ra = [_pl select 0, _pl select 1, _z + 0.1];
        private _rb = [_p select 0, _p select 1, _z + 0.1] vectorAdd (_u vectorMultiply 0.05);
        private _hb = EDGE_RAY(_ra,_rb);
        if (_hb isNotEqualTo [] && { abs (((_hb select 1) select 2)) < 0.5 }) then {
            private _c = (_hb select 0) vectorAdd (_u vectorMultiply 0.02);
            private _ht = [[_c select 0, _c select 1, _z + _faceH], [_c select 0, _c select 1, _z + 0.05]] call agh_fnc_edgeRay;
            private _top = if (_ht isEqualTo []) then { [] } else { _ht select 0 };
            private _pa = _pl vectorAdd [0, 0, (_top param [2, 0]) - (_pl select 2) + 0.1];
            if (_ht isNotEqualTo [] && { _hz < _z - 0.3 || { (((_ht select 1) select 2)) >= _topN && { (_top select 2) - _z > 0.3 } } } && { ([[_pa select 0, _pa select 1, (_top select 2) + 0.1], [_top select 0, _top select 1, (_top select 2) + 0.1] vectorAdd (_u vectorMultiply 0.1)] call agh_fnc_edgeRay) isEqualTo [] }) then {
                _climbed = true;
                _obst = _ht select 0;
                _obstS = _s;
                _z = _obst select 2;
            };
        };
    };
    // Beyond maxWalk only a railing, parapet or sill rising from the floor counts: a floor that falls away there,
    // with nothing climbed, ends the walk.
    if (_beyond && { !_climbed } && { _z - _z0 <= 0.3 } && { _hz < _z0 - 0.15 }) exitWith {};
    // Where a level top turns down into a face, steeper than the top normal, is a lip too (ROPE-03): a face of
    // 60 to 70 degrees falls less than 0.3 m in a step, and less still to a walk that crosses it at a slant,
    // as a hook pulled at 45 degrees across a rock's lip does. The drop is then followed down the face.
    private _turn = !_climbed && { !_beyond } && { _h isNotEqualTo [] } && { _hz >= _z - 0.3 } && { ((_h select 1) select 2) < _topN } && { _lastLevel >= 0 } && { _judgedAt < _lastLevel } && { _s - _lastLevel <= 0.25 } && { _hz < _levelZ - 0.05 };
    if (!_climbed && { _hz < _z - 0.3 || _turn } && { _judged < 3 }) then {
        private _l = [];
        if (_obstS >= 0 && { _s - _obstS < 0.15 }) then { _l = +_obst } else {
            // Where the surface ends, between the last probe on it and this one; or where the level top ends,
            // between the last level probe and this one.
            private _zl = [_z, _levelZ] select _turn;
            private _lo = [_last, _lastLevel] select _turn;
            private _hi = _s;
            // The lip lies at the height of the surface where it ends: a top that rises toward its lip, as an eave
            // does, stands higher there than at the last probe, and the lip's own end is not something in front of it.
            private _lz = _zl;
            for "_i" from 1 to 3 do {
                private _m = (_lo + _hi) / 2;
                private _pm = _t vectorAdd (_u vectorMultiply _m);
                private _ma = [_pm select 0, _pm select 1, _zl + 0.15];
                private _mb = [_pm select 0, _pm select 1, _zl - 0.3];
                private _hm = EDGE_RAY(_ma,_mb);
                if (_hm isEqualTo [] || { _turn && { ((_hm select 1) select 2) < _topN || { ((_hm select 0) select 2) < _zl - 0.05 } } }) then { _hi = _m } else { _lo = _m; _lz = _zl max ((_hm select 0) select 2) };
            };
            _l = _t vectorAdd (_u vectorMultiply _lo);
            _l set [2, _lz];
        };
        if (_beyond && { (_l select 2) - _z0 <= 0.3 || { (_l select 2) - _z0 > _faceH } }) exitWith { _done = true };
        _judged = _judged + 1;
        private _ls = (_l vectorDiff _t) vectorDotProduct _u;
        private _round = _lastLevel >= 0 && { _judgedAt < _lastLevel } && { _levelRun >= _depth } && { _ls - _lastLevel <= 1.25 } && { _levelZ - (_l select 2) <= _faceH } && { _levelZ - (_l select 2) >= -0.15 };
        private _j = [_l, _u, _bestRun >= _depth && { _lastLevel >= 0 } && { _s - _lastLevel <= 0.6 }, _round, _lastLevel < 0] call agh_fnc_edgeJudge;
        _judgedAt = _s;
        _res = [_j select 0, _j select 1, [[], _l] select (_j select 0), _j select 2];
        if (_beyond && { !(_j select 0) }) then { _done = true; _res = [false, "no lip within reach", [], objNull] };
        // The lip is a step whose top the probe missed: the hook is dragged down onto it and on from there.
        private _stepAt = _j param [3, []];
        if (_steps && { !_beyond } && { !(_j select 0) } && { _stepAt isNotEqualTo [] } && { _h isEqualTo [] || { _hz < (_stepAt select 2) - 0.05 } }) then {
            _h = [_stepAt, [0, 0, 1]];
            _hz = _stepAt select 2;
        };
    };
    if (!_climbed) then {
        if ((_res select 0) || { _h isEqualTo [] } || { (_res select 1) in ["host", "lip closed"] }) then { _done = true } else {
            if (((_h select 1) select 2) >= _topN && { abs (_hz - _z) <= 0.15 }) then {
                _run = _run + 0.1;
                _bestRun = _bestRun max _run;
                _lastLevel = _s;
                _levelRun = _run;
                _levelZ = _hz;
            } else { _run = 0 };
            _z = _hz;
        };
    };
    _last = _s;
};
_res
