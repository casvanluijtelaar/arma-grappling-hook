// @check PERF-05 With 20 ropes up at one place, drawing the rope of a climber among them takes under 1.30 ms and moves no simple object
// @tags backend backend-m06 backend-perf PERF-05 PERF-02 PERF-01 C4
// @setups sp-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// PERF-02 and PERF-05 on one machine (docs/placed-rope.md, "How the rope is drawn"). The engine looks through every
// simple object in a square of the map each time one there is moved, up to 7 ms a move among 20 ropes at one lip, so a
// held rope drawn with simple objects costs more the more ropes stand by it. 20 long ropes hang 0.25 m apart. While p1 is on one, every object that
// draws the hanging part of its rope is no simple object, and the rope's objects at rest stand still and hidden, shown again
// once p1 is off. A drawing of the held rope with all of it moved, on average over 40, takes under PERF-02's 1.30 ms. The
// objects are read before p1 climbs, so a rope drawn with simple objects fails here and not on the frame rate its climb leaves.

call skd_lib_backend_rope;
call skd_lib_backend_swing;
call (bk_rope get "cleanup");
call (bk_swing get "cleanup");
private _scene = call (bk_rope get "scene");

private _ropes = [];
["20 long ropes go up along the lip, 0.25 m apart", {
    _ropes = ["server", {
        params ["_topZ"];
        private _out = [];
        for "_i" from 0 to 19 do {
            _out pushBack ([[997.6 + _i * 0.25, 1038.76, _topZ], 180, agh_ropeLengthLong, "agh_placed_long", "placed"] call (call skd_lib_backend_rope get "put"));
        };
        _out
    }, [_scene get "topZ"]] call skd_fnc_on;
    ["p1", { count (agh_rope_list select { !isNull _x }) == 20 }, "p1 lists the 20 ropes", 30] call skd_fnc_waitUntil;
}] call skd_fnc_step;

private _a = _ropes select 2;
["p1 gets on one of them", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    private _on = ["p1", { params ["_a"]; [player, _a] call (call skd_lib_backend_swing get "getOn") }, [_a], 30] call skd_fnc_on;
    [_on, "==", true, "p1 is on its rope"] call skd_fnc_expect;
}] call skd_fnc_step;

["the held rope's hanging part is drawn with no simple object, its objects at rest hidden", {
    (["p1", {
        params ["_a"];
        private _e = agh_rope_drawn get (netId _a);
        private _hang = (_e get "moving") - [objNull];
        ((([_a] call agh_fnc_layPose) select 3) select (_a getVariable "agh_holderPart")) params ["", "", "", "_first", "_last"];
        private _from = (_e get "starts") select _first;
        private _rest = (_e get "laid") select [_from, ((_e get "starts") select _last) - _from];
        [{ isSimpleObject _x } count _hang, count _hang, { !isObjectHidden _x } count _rest, count _rest]
    }, [_a]] call skd_fnc_on) params ["_simple", "_hang", "_shown", "_rest"];
    ["simple objects among the objects of the held part, those objects; objects at rest still shown, those objects", [_simple, _hang, _shown, _rest]] call skd_fnc_evidence;
    [_simple, "==", 0, "the held rope's hanging part is drawn with no simple object"] call skd_fnc_expect;
    [_hang, ">", 2, "it is drawn"] call skd_fnc_expect;
    [[_shown, _rest > 2], "==", [0, true], "its objects at rest are hidden"] call skd_fnc_expect;
}] call skd_fnc_step;

["a drawing of the held rope, all of it moved, takes under 1.30 ms", {
    private _ms = ["p1", {
        params ["_a"];
        private _key = netId _a;
        private _hang = (agh_rope_drawn get _key) get "moving";
        private _n = 40;
        private _ms = 0;
        isNil {
            // The check's own moving of the objects off their points, which each drawing puts right, is timed alone first.
            private _t = diag_tickTime;
            for "_i" from 1 to _n do { { _x setPosWorld ((getPosWorld _x) vectorAdd [0.03, 0, 0]) } forEach _hang };
            private _own = diag_tickTime - _t;
            _t = diag_tickTime;
            // Drawn again as if the hip had moved since: the hip and the time it was last drawn at are put out of date.
            for "_i" from 1 to _n do {
                (agh_rope_drawn get _key) set ["hip", [0, 0, 0]];
                (agh_rope_drawn get _key) set ["at", -1];
                { _x setPosWorld ((getPosWorld _x) vectorAdd [0.03, 0, 0]) } forEach _hang;
                [_a] call agh_fnc_ropeDraw;
            };
            _ms = 1000 * (diag_tickTime - _t - _own) / _n;
        };
        _ms
    }, [_a], 40] call skd_fnc_on;
    [_ms, "<", 1.3, "ms a drawing of the held rope, on average over 40 (PERF-02)"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 climbs", {
    private _climb = ["p1", { [player, "up", 3] call (call skd_lib_backend_rope get "climb") }, [], 30] call skd_fnc_on;
    [_climb select 2, ">", 2.5, "p1 climbs"] call skd_fnc_expect;
}] call skd_fnc_step;

["off the rope, its objects at rest show again and the others are gone", {
    ["p1", {
        player call (call skd_lib_backend_rope get "keepAlive");
        [player] call agh_fnc_letGo;
        true
    }] call skd_fnc_on;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { player call (call skd_lib_backend_rope get "stopKeepAlive"); player call (call skd_lib_backend_rope get "heal") }] call skd_fnc_on;
    ["p1", {
        params ["_a"];
        private _e = agh_rope_drawn get (netId _a);
        [(_e get "moving") isEqualTo [], { isObjectHidden _x } count (_e get "laid"), { (typeOf _x) select [0, 9] == "agh_rope_" && { !isNull _x } && { isNull (ropeAttachedTo _x) } } count (nearestObjects [player, ["RopeSegment"], 60])]
    }, "==", [true, 0, 0], "the rope is drawn by its objects at rest alone", 10, [_a]] call skd_fnc_expectOn;
}] call skd_fnc_step;
