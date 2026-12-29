// @check ROPE-03 A hook thrown with the game's throw at a lip whose touch the engine reports off the geometry LOD, across a seam, or at a slant over a rock's lip catches
// @tags backend backend-m01 backend-throw ROPE-03 US-025 M01-004
// @setups sp-cba dedicated-hc-cba
// @timeout 420

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ROPE-03 and US-025 criterion 3, at the lips where the throws of finding M01-004 missed (docs/thrown-hook.md,
// "The edge finder"; docs/milestones/m01.md). First the server's edge check at the touches the verify reported,
// then p1 throws with the game's throw (backend_throw, "throw"), steered from 7 m out, straight on and 45 degrees
// either way, onto:
// - the 0.18 m ledge on the north side of Land_Cargo_Patrol_V1_F: its face 0.3 m below the lip, which the
//   engine reports on the fire geometry flush with the wall above the ledge, inside the geometry LOD's ledge
//   (a touch the verify reported 0.004 m above the ledge, on the wall behind it, is checked as a touch only: a
//   throw aimed at the narrow ledge itself meets that wall higher up, a face that runs on, with no edge);
// - the post on the east side of Land_Cargo_Patrol_V1_F, 0.35 m below its roof, whose geometry has a 0.04 m
//   seam between two roof panels right there (the verify touched it 0.2 m below the roof; the game's level throw
//   from 7 m flies about 0.25 m above its aim there, which from 0.2 m below carries it over the roof), thrown at
//   straight on and from 45 degrees north: from 45 degrees south the shutter over the window south of the post,
//   0.7 m out with its lower edge level with the aim, stands in the way, and the hook, still rising there, meets its
//   underside, where there is no edge; the first step holds that touch, and the verify's own touch from that side;
// - the roof of Land_Cargo_HQ_V1_F 0.35 m behind its west lip, where a 0.05 m slot runs between the roof and the
//   awning below it; and the face of its east rim, a 1 m parapet that leans out, standing 1.003 m above the roof;
// - the lips of Land_SharpRock_monolith, whose fire geometry stands 0.2 m to 0.4 m out from its geometry LOD,
//   sunk 10 m so its lips are within the short rope's reach of a thrower on the ground;
// - the east lip of Land_BluntRock_spike, pulled at 45 degrees across its 66-degree face.
// Each must catch: agh_decided [p1, item, catch, ""]. A throw the game's throw carries over the target, reported just
// above its top with an arrival that meets no surface of the geometry LOD within 1 m, flies on by ROPE-03 and is thrown
// again, up to three times. The evidence holds each throw's report and decision.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;

private _hit = {
    params ["_a", "_b"];
    private _ix = lineIntersectsSurfaces [_a, _b, objNull, objNull, true, 1, "GEOM", "VIEW"];
    if (_ix isEqualTo []) then { [] } else { _ix select 0 }
};

// [class, x, sink]: each target stands at [x, 3000], straight, with its simulation off, sunk by sink.
private _objs = createHashMap;
["the targets stand on VR, straight, with their simulation off", {
    {
        _x params ["_cls", "_px", "_sink"];
        private _o = [_cls, [_px, 3000, getTerrainHeightASL [_px, 3000]], 0] call skd_fnc_create;
        _o enableSimulationGlobal false;
        _o setDir 0;
        _o setPosATL [_px, 3000, -_sink];
        _objs set [_cls, _o];
    } forEach [
        ["Land_Cargo_Patrol_V1_F", 1100, 0],
        ["Land_Cargo_HQ_V1_F", 1200, 0],
        ["Land_SharpRock_monolith", 1300, 10],
        ["Land_BluntRock_spike", 1400, 0]
    ];
    ["server", { ((_this select 0) findIf { ((getPosATL _x) select 1) < 2999 }) == -1 }, "every target stands", 10, [values _objs]] call skd_fnc_waitUntil;
    ["p1", {
        params ["_o"];
        private _ix = lineIntersectsSurfaces [(getPosASL _o) vectorAdd [0, 2.56, 8], (getPosASL _o) vectorAdd [0, 2.56, 2], objNull, objNull, true, 1, "GEOM", "NONE"];
        _ix isNotEqualTo []
    }, "p1 has the targets", 20, [_objs get "Land_Cargo_Patrol_V1_F"]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

// The touches the engine reported in the verify of M01-004 that missed (run r-20261210-022137-1, the targets at
// [130, 130] facing north), relative to the target's position, each with an arrival of the way it was thrown:
// [label, class, touched, arrival]. The server's edge check on each must find an edge.
["the server's edge check finds an edge at the touches the verify of M01-004 reported", {
    private _touches = [
        ["Patrol north ledge, the wall 0.004 m above the ledge, level", "Land_Cargo_Patrol_V1_F", [0.003, 2.482, 5.2689], [0, -1, 0]],
        ["Patrol north ledge, inside the ledge, from 45 degrees, level", "Land_Cargo_Patrol_V1_F", [0.186, 2.482, 5.0002], [-0.7071, -0.7071, 0]],
        ["Patrol north ledge, inside the ledge, from 45 degrees, rising", "Land_Cargo_Patrol_V1_F", [0.186, 2.482, 5.0002], [-0.66, -0.66, 0.34]],
        ["Patrol east post below the roof's seam, level", "Land_Cargo_Patrol_V1_F", [3.048, 0, 6.4649], [-1, 0, 0]],
        ["Patrol east post below the roof's seam, from 45 degrees", "Land_Cargo_Patrol_V1_F", [3.048, 0, 6.4643], [-0.7071, 0.7071, 0]],
        ["Cargo HQ west roof by the awning's slot, descending", "Land_Cargo_HQ_V1_F", [-5.153, 0.004, 3.018], [0.7071, 0, -0.7071]],
        ["Cargo HQ east rim, level", "Land_Cargo_HQ_V1_F", [7.509, 0.004, 3.6046], [-1, 0, 0]],
        ["Cargo HQ east rim, from 45 degrees, level", "Land_Cargo_HQ_V1_F", [7.511, 0.09, 3.6113], [-0.7071, 0.7071, 0]],
        ["monolith west, fire geometry 0.3 m out, descending", "Land_SharpRock_monolith", [-6.671, -0.025, 16.3683], [0.906, 0, -0.423]],
        ["monolith west face, fire geometry 0.4 m out, level", "Land_SharpRock_monolith", [-6.904, -0.019, 16.1116], [1, 0, 0]],
        ["monolith north, fire geometry, descending", "Land_SharpRock_monolith", [5.976, 6.282, 15.3011], [0, -0.906, -0.423]],
        ["monolith east, fire geometry, level", "Land_SharpRock_monolith", [7.064, 4.013, 15.1355], [-1, 0, 0]],
        ["Blunt rock spike east, pulled at 45 degrees across its face", "Land_BluntRock_spike", [5.093, -2.044, 9.0341], [-0.5, -0.5, -0.7071]]
    ];
    private _bad = [];
    {
        _x params ["_label", "_cls", "_rel", "_arr"];
        private _o = _objs get _cls;
        private _p = (getPosASL _o) vectorAdd _rel;
        private _r = [_p, _arr, _p vectorAdd ((vectorNormalized _arr) vectorMultiply -7), _o] call (call skd_lib_backend_lay get "catch");
        if !(_r select 0) then { _bad pushBack [_label, _r select 1] };
    } forEach _touches;
    [_bad, "==", [], "each reported touch has an edge there (ROPE-03), [touch, reason]"] call skd_fnc_expect;
    // South of the east post, the shutter over the open window stands 0.7 m out from the wall, its outer edge from
    // 0.25 m to 0.4 m below the roof: a hook rising toward the post from the south-east meets it before the post, and
    // the engine reports the touch on the shutter's outer edge on the fire geometry, 0.2 m out from the geometry
    // LOD, along whose arrival the hook meets the shutter's underside, which has no edge (ROPE-03).
    private _under = ["Land_Cargo_Patrol_V1_F", [3.72, -0.63, 6.315], [-0.71, 0.66, 0.22]];
    _under params ["_cls", "_rel", "_arr"];
    private _p = (getPosASL (_objs get _cls)) vectorAdd _rel;
    private _r = [_p, _arr, _p vectorAdd ((vectorNormalized _arr) vectorMultiply -7), _objs get _cls] call (call skd_lib_backend_lay get "catch");
    ["the edge check at the shutter's outer edge, rising", _r] call skd_fnc_evidence;
    [_r select 0, "==", false, "a hook rising under the east shutter meets its underside: no edge (ROPE-03)"] call skd_fnc_expect;
}] call skd_fnc_step;

// [label, class, kind, rel, out, yaws, angle, standoff]: the aim, relative to the target's position: for "top",
// the top straight below rel; for "face", the face a level ray meets coming in along -out at rel's height. out
// is horizontal, from the lip toward the thrower; the throw comes from standoff metres out, 7 when left out,
// along out turned by each yaw, arriving at angle degrees below level. The spike's east lip is thrown at from
// 9 m: from 7 m at 45 degrees the rising hook meets the spike's lower flank beside the thrower first.
private _cases = [
    ["Patrol north ledge, face 0.3 m below", "Land_Cargo_Patrol_V1_F", "face", [0, 3.5, 4.965], [0, 1, 0], [0, -45, 45], 0],
    ["Patrol east post, 0.35 m below the roof", "Land_Cargo_Patrol_V1_F", "face", [4, 0, 6.31], [1, 0, 0], [0, 45], 0],
    ["Cargo HQ west roof, 0.35 m in", "Land_Cargo_HQ_V1_F", "top", [-5.15, 0, 0], [-1, 0, 0], [0], 45],
    ["Cargo HQ east rim, face", "Land_Cargo_HQ_V1_F", "face", [8.5, 0, 3.6], [1, 0, 0], [0, -45, 45], 0],
    ["monolith west lip, top", "Land_SharpRock_monolith", "top", [-6.12, 0, 0], [-1, 0, 0], [0], 45],
    ["monolith west lip, face 0.3 m below", "Land_SharpRock_monolith", "face", [-8, 0, 15.92], [-1, 0, 0], [0, 45], 0],
    ["monolith east lip, top", "Land_SharpRock_monolith", "top", [6.43, 4, 0], [1, 0, 0], [0, 45], 45],
    ["Blunt rock spike east lip, top", "Land_BluntRock_spike", "top", [5.134, -2, 0], [1, 0, 0], [0, 45, -45], 45, 9]
];

private _results = [];
{
    _x params ["_label", "_cls", "_kind", "_rel", "_out", "_yaws", "_angle", ["_standoff", 7]];
    private _o = _objs get _cls;
    private _base = getPosASL _o;
    private _aim = [];
    if (_kind == "top") then {
        private _q = _base vectorAdd [_rel select 0, _rel select 1, 0];
        private _t = [_q vectorAdd [0, 0, 30], _q vectorAdd [0, 0, -5]] call _hit;
        if (_t isNotEqualTo []) then { _aim = _t select 0 };
    } else {
        private _q = _base vectorAdd _rel;
        private _t = [_q, _q vectorAdd (_out vectorMultiply -6)] call _hit;
        if (_t isNotEqualTo []) then { _aim = _t select 0 };
    };
    [format ["%1: the aim is found on the target", _label], {
        [_aim isNotEqualTo [], "==", true, "the aim lies on the target's geometry"] call skd_fnc_expect;
    }] call skd_fnc_step;
    {
        private _yaw = _x;
        private _w = [((_out select 0) * cos _yaw) - ((_out select 1) * sin _yaw), ((_out select 0) * sin _yaw) + ((_out select 1) * cos _yaw), 0];
        [format ["%1, %2 degrees off straight on, catches", _label, _yaw], {
            private _st = _aim vectorAdd (_w vectorMultiply _standoff);
            _st set [2, getTerrainHeightASL _st];
            [_st, ((-(_w select 0)) atan2 (-(_w select 1)) + 360) mod 360] call (bk_throw get "stand");
            // The game's throw varies: a hook can fly a little high and graze over the target's top, reported
            // just above it with an arrival that meets no surface of the geometry LOD within 1 m. By ROPE-03 that
            // hook flies on, and it has not touched the lip this test is about, so it is
            // thrown again, up to three times; the throw that touches the target must catch.
            // A hook aimed at a top that meets a slope steeper than a top there, as the shoulder 0.3 m above the
            // monolith's east lip, may also leave its rope from where it lies (THR-03): a lip a rock rounds over to is
            // not held to ROPE-03's bar (DEF-06).
            private _dec = [];
            private _onTarget = false;
            private _slope = false;
            for "_try" from 1 to 3 do {
                if (_onTarget) exitWith {};
                ["p1", { params ["_u"]; _u removeMagazines "agh_hook_short"; _u addMagazine "agh_hook_short" }, [_p1]] call skd_fnc_on;
                (["agh_hook_short", _aim, _angle] call (bk_throw get "decideP1")) params ["_t", "_d"];
                _dec = _d;
                private _rep = _t get "report";
                private _met = if (_rep isEqualTo []) then { [] } else { ["server", {
                    params ["_p", "_a"];
                    _a = vectorNormalized _a;
                    // The drawn ropes and hooks and the thrower are no surface the hook touches.
                    ((lineIntersectsSurfaces [_p vectorAdd (_a vectorMultiply -0.5), _p vectorAdd _a, objNull, objNull, true, 16, "GEOM", "VIEW"]) select {
                        private _o = _x select 2;
                        isNull _o || { !(_o isKindOf "AllVehicles") && { !(_o isKindOf "agh_hook_holder") } && { !(((getModelInfo _o) select 0) in ["rope.p3d", "hook_bare.p3d", "hook_bare_fly.p3d"]) } }
                    }) apply { (_x select 1) select 2 }
                }, [_rep select 3, _rep select 6]] call skd_fnc_on };
                _onTarget = _met isNotEqualTo [];
                _slope = _onTarget && { _kind == "top" } && { _met select 0 < agh_edgeTopNormal };
                private _row = [_label, _yaw, _try, _onTarget, _aim apply { round (_x * 1000) / 1000 }, if (_rep isEqualTo []) then { [] } else { [(_rep select 3) apply { round (_x * 1000) / 1000 }, (_rep select 4) apply { round (_x * 100) / 100 }, (_rep select 6) apply { round (_x * 100) / 100 }, if (isNull (_rep select 5)) then { "" } else { (getModelInfo (_rep select 5)) select 0 }] }, _dec select [2, 2]];
                _results pushBack _row;
                [format ["%1, %2, throw %3: aim, [touched, normal, arrival, model touched], decision", _label, _yaw, _try], _row] call skd_fnc_evidence;
            };
            [_onTarget, "==", true, format ["%1, %2 degrees: a throw of three touches the target", _label, _yaw]] call skd_fnc_expect;
            private _right = [["catch", ""]] + ([[], [["rest", ""]]] select _slope);
            [_dec select [2, 2], "in", _right, format ["%1, %2 degrees: the server decides a catch (ROPE-03), or where the hook met a slope a rope from where it lies", _label, _yaw]] call skd_fnc_expect;
        }] call skd_fnc_step;
    } forEach _yaws;
} forEach _cases;
["every throw", _results] call skd_fnc_evidence;
