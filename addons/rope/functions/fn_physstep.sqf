// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [rope, world, dt, passes, stretch, taut] call agh_fnc_physStep: one step of dt s of the rope's physics of
// SPK-09 (C4, 04-functional-requirements.md, section 1), the SQF of prototypes/rope/src/physics/rope.js,
// ropeStep, line for line. The rope is a HashMap of agh_fnc_physMake. One step moves every point by its
// velocity, then finds the pull in every length that brings the chain back to its lengths, all lengths at
// once by one walk down the band of equations and one back up (agh_fnc_physBand), then takes the velocity
// from where the points ended. The world is [touch, cutsLip, data] (agh_fnc_physWorld). `stretch` is how much
// a metre of the rope gives for each newton, 1/N. The first `taut` points after the first ride on a straight,
// tight length between it and the point after them, which then counts as one length.
#include "..\script_component.hpp"

params ["_r", "_world", "_dt", "_passes", "_stretch", ["_taut", 0]];
_world params ["_touch", "_cuts", "_wd"];

private _pm = _r get "pointMass";
private _light = 0.5 / _pm;
private _pos = _r get "pos";
private _prev = _r get "prev";
private _vel = _r get "vel";
private _acc = _r get "acc";
private _winv = _r get "winv";
private _rad = _r get "rad";
private _damp = _r get "damp";
private _len = _r get "len";
private _pull = _r get "pull";
private _lateR = _r get "late";
private _dt2 = _dt * _dt;

// A length that goes loose carries its own weight from now on, not the climber's.
if (_taut == 0 && { (_r get "taut") > 0 }) then {
    for "_i" from 0 to (_r get "taut") do { _pull set [_i, (_pull select _i) min (_pm * AGH_GRAVITY)] };
};
_r set ["taut", _taut];
private _at = [0];
for "_i" from _taut + 1 to (count _pos - 1) do { _at pushBack _i };
private _n = count _at;
private _xp = [];
private _fly = [];
private _nrm = [];
private _pressed = [];
private _w = [];
private _ln = [];
private _lam = [];
private _along = [];
private _fixed = [];
private _late = [];

// 1. Where every point flies to if nothing holds it, and the first guess, the same without the new pull of
// gravity. A point that would fly into something lies on it.
for "_k" from 0 to (_n - 1) do {
    private _i = _at select _k;
    private _p = _pos select _i;
    _prev set [_i, _p];
    private _wk = _winv select _i;
    _w pushBack _wk;
    _nrm pushBack [];
    _pressed pushBack 0;
    if (_wk > 0) then {
        private _slow = 1 / (1 + (_damp select _i) * _dt);
        private _q = _p vectorAdd ((_vel select _i) vectorMultiply (_dt * _slow));
        private _f = _q vectorAdd (((_acc select _i) vectorAdd [0, 0, -AGH_GRAVITY]) vectorMultiply _dt2);
        private _hit = [_wd, _f, _p, _rad select _i] call _touch;
        if (_hit isNotEqualTo []) then {
            _nrm set [_k, _hit select 1];
            private _into = ((_hit select 0) vectorDiff _q) vectorDotProduct (_hit select 1);
            if (_into > 0) then { _q = _q vectorAdd ((_hit select 1) vectorMultiply _into) };
        };
        _xp pushBack _q;
        _fly pushBack _f;
    } else {
        _xp pushBack _p;
        _fly pushBack _p;
    };
};
for "_k" from 0 to (_n - 2) do {
    private _i = (_at select (_k + 1)) - 1;
    private _l = _len select _i;
    if (_k == 0) then { for "_j" from 0 to (_taut - 1) do { _l = _l + (_len select _j) } };
    _ln pushBack _l;
    _lam pushBack ((_pull select _i) * _dt2);
    // What the last step left too long is taken in over a few steps: taken in at once it would turn into
    // speed, and a rope at rest would hop.
    _late pushBack ([(_lateR select _i) * AGH_PHYS_LATE_LEFT, 0] select (_k == 0 && { _taut > 0 }));
    _along pushBack [0, 0, 0];
    _fixed pushBack false;
};

private _work = _n * AGH_PHYS_WORK_STEP;
for "_pass" from 1 to _passes do {
    // 2. A length that cuts a lip's corner is lifted over it, and its light ends are then held off the corner.
    for "_k" from 0 to (_n - 2) do {
        private _cut = [_wd, _xp select _k, _xp select (_k + 1), AGH_PHYS_RADIUS] call _cuts;
        if (_cut isNotEqualTo []) then {
            private _t = _cut select 2;
            private _wa = _w select _k;
            private _wb = _w select (_k + 1);
            private _s = _wa * (1 - _t) * (1 - _t) + _wb * _t * _t;
            if (_s > 0) then {
                private _push = (_cut select 1) / _s;
                _xp set [_k, (_xp select _k) vectorAdd ((_cut select 0) vectorMultiply (_push * _wa * (1 - _t)))];
                _xp set [_k + 1, (_xp select (_k + 1)) vectorAdd ((_cut select 0) vectorMultiply (_push * _wb * _t))];
                if (_wa > _light && { (_nrm select _k) isEqualTo [] }) then { _nrm set [_k, _cut select 3] };
                if (_wb > _light && { (_nrm select (_k + 1)) isEqualTo [] }) then { _nrm set [_k + 1, _cut select 3] };
            };
        };
    };

    // 3. Each length's direction and how far it is over its own. One well short of itself is slack.
    private _over = [];
    private _side = [];
    for "_k" from 0 to (_n - 2) do {
        private _d = (_xp select (_k + 1)) vectorDiff (_xp select _k);
        private _l = vectorMagnitude _d;
        _along set [_k, if (_l > 0.00001) then { _d vectorMultiply (1 / _l) } else { [0, 0, -1] }];
        private _o = _l - (_ln select _k) - (_late select _k);
        _over pushBack _o;
        private _fx = _o < -0.02 * (_ln select _k);
        _fixed set [_k, _fx];
        if (_fx) then { _lam set [_k, 0] };
        // A pull also holds its ends against going sideways, the more so the shorter it is.
        _side pushBack (([2, 1] select ((_w select _k) == 0)) * (_lam select _k) / (_ln select _k));
    };

    // 4. What still pushes each point, and how readily it gives: its weight and that hold together.
    private _give = [];
    private _u = [];
    private _rest = [];
    for "_k" from 0 to (_n - 1) do {
        private _wk = _w select _k;
        if (_wk > 0) then {
            private _up = if (_k > 0) then { _side select (_k - 1) } else { 0 };
            private _down = if (_k < _n - 1) then { _side select _k } else { 0 };
            private _g = 1 / (1 / _wk + _up + _down);
            _give pushBack _g;
            private _f = ((_fly select _k) vectorDiff (_xp select _k)) vectorMultiply (1 / _wk);
            if (_k < _n - 1) then { _f = _f vectorAdd ((_along select _k) vectorMultiply (_lam select _k)) };
            if (_k > 0) then { _f = _f vectorDiff ((_along select (_k - 1)) vectorMultiply (_lam select (_k - 1))) };
            private _nk = _nrm select _k;
            if (_nk isNotEqualTo [] && { (_f vectorDotProduct _nk) > 0 }) then { _nrm set [_k, []]; _nk = [] };
            _rest pushBack _f;
            _u pushBack ((if (_nk isEqualTo []) then { _f } else { _f vectorDiff (_nk vectorMultiply (_f vectorDotProduct _nk)) }) vectorMultiply _g);
        } else {
            _give pushBack 0;
            _rest pushBack [0, 0, 0];
            _u pushBack [0, 0, 0];
        };
    };

    // 5. The band of equations for the change of each pull.
    private _diag = [];
    private _off = [];
    private _rhs = [];
    for "_k" from 0 to (_n - 2) do {
        private _soft = _stretch * (_ln select _k) / _dt2;
        private _al = _along select _k;
        private _na = _nrm select _k;
        private _nb = _nrm select (_k + 1);
        private _a = if (_na isEqualTo []) then { _al } else { _al vectorDiff (_na vectorMultiply (_al vectorDotProduct _na)) };
        private _b = if (_nb isEqualTo []) then { _al } else { _al vectorDiff (_nb vectorMultiply (_al vectorDotProduct _nb)) };
        _diag pushBack ((_give select _k) * (_a vectorDotProduct _a) + (_give select (_k + 1)) * (_b vectorDotProduct _b) + _soft + 0.0000001);
        _off pushBack (if (_k < _n - 2) then { -(_give select (_k + 1)) * (_b vectorDotProduct (_along select (_k + 1))) } else { 0 });
        _rhs pushBack ((_over select _k) - _soft * (_lam select _k) + (_al vectorDotProduct ((_u select (_k + 1)) vectorDiff (_u select _k))));
    };
    private _dl = [_diag, _off, _rhs, _lam, _fixed, _n - 1] call agh_fnc_physBand;
    // A rope cannot push: a length whose pull comes out under 0 is let go, and the rest is solved once more.
    private _again = false;
    for "_k" from 0 to (_n - 2) do {
        if (!(_fixed select _k) && { (_lam select _k) + (_dl select _k) < 0 }) then {
            _fixed set [_k, true];
            _again = true;
        };
    };
    if (_again) then {
        _dl = [_diag, _off, _rhs, _lam, _fixed, _n - 1] call agh_fnc_physBand;
        _work = _work + 18 * _n;
    };

    // 6. Take the pulls on and move the points by them. A point on a surface stays on it unless it is pulled
    // off it.
    for "_k" from 0 to (_n - 2) do {
        if ((_lam select _k) + (_dl select _k) < 0) then { _dl set [_k, -(_lam select _k)] };
        _lam set [_k, (_lam select _k) + (_dl select _k)];
    };
    for "_k" from 0 to (_n - 1) do {
        private _wk = _w select _k;
        if (_wk > 0) then {
            private _f = _rest select _k;
            if (_k < _n - 1) then { _f = _f vectorAdd ((_along select _k) vectorMultiply (_dl select _k)) };
            if (_k > 0) then { _f = _f vectorDiff ((_along select (_k - 1)) vectorMultiply (_dl select (_k - 1))) };
            private _nk = _nrm select _k;
            if (_nk isNotEqualTo []) then {
                private _c = _f vectorDotProduct _nk;
                _pressed set [_k, (-_c * _wk) max 0];
                _f = _f vectorDiff (_nk vectorMultiply _c);
                if (_c > 0) then { _nrm set [_k, []] };
            };
            private _m = _f vectorMultiply (_give select _k);
            // A light point is put right by no more than its own length at once: Newton's method oversteps where
            // few points and long steps leave it a poor first guess.
            private _far = vectorMagnitude _m;
            private _most = _ln select (_k min (_n - 2));
            if (_wk > _light && { _far > _most }) then { _m = _m vectorMultiply (_most / _far) };
            _xp set [_k, (_xp select _k) vectorAdd _m];
        };
    };
    _work = _work + _n * AGH_PHYS_WORK_PASS;
};

// What few passes leave over is taken in from the heavy end outward, so no setting stretches the rope.
for "_k" from 1 to (_n - 1) do {
    if ((_w select _k) > _light) then {
        private _d = (_xp select _k) vectorDiff (_xp select (_k - 1));
        private _l = vectorMagnitude _d;
        private _most = (_ln select (_k - 1)) * 1.02;
        if (_l > _most) then { _xp set [_k, (_xp select (_k - 1)) vectorAdd (_d vectorMultiply (_most / _l))] };
    };
};

// 7. Slack rope keeps some of its length: two light points much nearer than their length are eased apart,
// and on the ground each point leans its own way, so rope let down piles up in loops and not on one spot.
for "_k" from 0 to (_n - 2) do {
    if ((_w select _k) > _light && { (_w select (_k + 1)) > _light }) then {
        private _d = (_xp select (_k + 1)) vectorDiff (_xp select _k);
        private _na = _nrm select _k;
        private _nb = _nrm select (_k + 1);
        private _lying = _na isNotEqualTo [] && { _nb isNotEqualTo [] } && { (_na select 2) > 0.9 };
        if (_lying) then { _d = [_d select 0, _d select 1, 0] };
        private _l = vectorMagnitude _d;
        private _lk = _ln select _k;
        private _want = _lk * ([0.6, 0.95] select _lying);
        if (_l < _want) then {
            private _e = if (_l > 0.1 * _lk) then { _d vectorMultiply (1 / _l) } else { [0, 0, 0] };
            if (_lying && { _l <= 0.1 * _lk }) then {
                private _turn = deg ((_at select _k) * _lk / AGH_PHYS_LOOP_RADIUS);
                _e = [sin _turn, cos _turn, 0];
            };
            private _m = _e vectorMultiply ((0.15 * (_want - _l)) min (0.5 * _dt));
            _xp set [_k, (_xp select _k) vectorDiff _m];
            _xp set [_k + 1, (_xp select (_k + 1)) vectorAdd _m];
        };
    };
};

// 8. Nothing ends inside anything, friction holds back what presses on a surface, and the velocity is the
// way gone over the time.
for "_k" from 0 to (_n - 1) do {
    private _wk = _w select _k;
    if (_wk > 0) then {
        private _i = _at select _k;
        private _pi = _prev select _i;
        private _ri = _rad select _i;
        private _hit = [_wd, _xp select _k, _pi, _ri] call _touch;
        if (_hit isNotEqualTo []) then {
            _xp set [_k, _hit select 0];
            if ((_nrm select _k) isEqualTo []) then { _nrm set [_k, _hit select 1] };
        };
        private _gone = (_xp select _k) vectorDiff _pi;
        private _nk = _nrm select _k;
        if (_nk isNotEqualTo [] && { _wk > _light }) then {
            private _slid = _gone vectorDiff (_nk vectorMultiply (_gone vectorDotProduct _nk));
            private _l = vectorMagnitude _slid;
            if (_l > 0.000001 && { (_pressed select _k) > 0 }) then {
                _gone = _gone vectorDiff (_slid vectorMultiply ((AGH_PHYS_FRICTION * (_pressed select _k) / _l) min 1));
                // Held back on its way round a lip, a point can end inside the corner.
                private _back = [_wd, _pi vectorAdd _gone, _pi, _ri] call _touch;
                if (_back isNotEqualTo []) then { _gone = (_back select 0) vectorDiff _pi };
            };
        };
        _pos set [_i, _pi vectorAdd _gone];
        private _v = _gone vectorMultiply (1 / _dt);
        private _speed = vectorMagnitude _v;
        if (_speed > AGH_PHYS_FASTEST) then { _v = _v vectorMultiply (AGH_PHYS_FASTEST / _speed) };
        _vel set [_i, _v];
    };
};
for "_k" from 0 to (_n - 2) do {
    private _i = (_at select (_k + 1)) - 1;
    private _p = (_lam select _k) / _dt2;
    _pull set [_i, _p];
    _lateR set [_i, (((_pos select (_at select (_k + 1))) distance (_pos select (_at select _k))) - (_ln select _k) * (1 + _stretch * _p)) max 0];
};

// 9. The points of a tight length are drawn onto its line, quickly but not in one step.
if (_taut > 0) then {
    private _a = _pos select 0;
    private _d = (_pos select (_taut + 1)) vectorDiff _a;
    private _s = 0;
    private _keep = exp (-_dt / AGH_PHYS_TAUT_TIME);
    for "_i" from 1 to _taut do {
        _s = _s + (_len select (_i - 1));
        private _want = _a vectorAdd (_d vectorMultiply (_s / (_ln select 0)));
        private _p = _pos select _i;
        private _q = _want vectorAdd (((_p vectorAdd ((_vel select _i) vectorMultiply _dt)) vectorDiff _want) vectorMultiply _keep);
        private _hit = [_wd, _q, _p, _rad select _i] call _touch;
        if (_hit isNotEqualTo []) then { _q = _hit select 0 };
        _prev set [_i, _p];
        _pos set [_i, _q];
        _vel set [_i, (_q vectorDiff _p) vectorMultiply (1 / _dt)];
        _pull set [_i - 1, _pull select _taut];
    };
    _work = _work + 25 * _taut;
};
_r set ["work", _work];
