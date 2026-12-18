// @check SPK-10 The loose rope: hooks of 15 m and 30 m thrown and fired at open ground, a wall, a flat roof, a tower platform, a rock and the sky, two in flight at once and 20 lying
// @tags backend backend-m17 backend-rope SPK-10 ROPE-11 ROPE-10 PERF-01 PERF-02 THR-03
// @setups sp-cba dedicated-hc-cba
// @timeout 1500

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// SPK-10 step 2 (plan/implementation-plan.md, section 4): p1 throws and fires the short and the long hook at
// the default reach, steered onto each target (looseCase of skd_lib_backend_spk10), and p1's machine, the one
// that steps the loose rope (C18), is held to the spike's bars for the loose rope and its cost. Every reading
// is kept as evidence.

call skd_lib_backend_spk10;
// The rope's physics is off in the build until the user settles SPK-10's fallbacks; this check turns it on
// on every machine and off again however it ends.
{
    [_x, { agh_physLive = true; true }] call skd_fnc_on;
    [{ agh_physLive = false }, [], _x] call skd_fnc_cleanup;
} forEach (call skd_fnc_machines);
call skd_lib_backend_rope;
call (bk_rope get "cleanup");
// The hooks that missed lie in holders the mod makes; they go with the check, however it ends.
[{ { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder") }, [], "server"] call skd_fnc_cleanup;
private _p1 = ["p1"] call skd_fnc_player;

private _x0 = 3000;
private _y0 = 3000;
private _g = getTerrainHeightASL [_x0, _y0];
private _shop = ["Land_i_Shop_01_V1_F", [_x0, _y0, _g], 0] call skd_fnc_create;
private _tower = ["Land_Cargo_Tower_V1_F", [_x0 + 60, _y0, _g], 0] call skd_fnc_create;
private _rock = ["Land_BluntRock_wallH", [_x0 + 120, _y0, _g], 0] call skd_fnc_create;
{ _x enableSimulationGlobal false } forEach [_shop, _tower, _rock];
private _face = lineIntersectsSurfaces [[_x0, _y0 - 30, _g + 2], [_x0, _y0, _g + 2], objNull, objNull, true, 1, "GEOM", "VIEW"];
private _faceY = ((_face select 0) select 0) select 1;
private _roofZ = ([[_x0, _y0], _g + 30] call (bk_spk10 get "topAt")) select 2;
// The roof's south lip: the first top at the roof's height north of the face, 10 cm at a time.
private _lipY = _y0;
for "_y" from _faceY to _y0 step 0.1 do {
    private _t = [[_x0, _y], _g + 30] call (bk_spk10 get "topAt");
    if (_lipY == _y0 && { _t isNotEqualTo [] } && { abs ((_t select 2) - _roofZ) < 0.3 }) then { _lipY = _y };
};
// The tower's platform: the highest top 3 m out from its middle to the south under 20 m up.
private _plat = [];
{
    private _t = [[_x0 + 60 + (_x select 0), _y0 + (_x select 1)], _g + 19] call (bk_spk10 get "topAt");
    if (_plat isEqualTo [] && { _t isNotEqualTo [] } && { (_t select 2) > _g + 8 }) then { _plat = _t };
} forEach [[0, -3], [2, -3], [-2, -3], [0, -4], [3, 0], [-3, 0]];
private _rockTop = [[_x0 + 120, _y0], _g + 40] call (bk_spk10 get "topAt");
["scene: the shop's south face y, its roof's height and south lip y, the tower's platform, the rock's top", [_faceY, _roofZ - _g, _lipY, _plat, _rockTop]] call skd_fnc_evidence;
["p1", { params ["_x0", "_y0", "_g"]; !((lineIntersectsSurfaces [[_x0, _y0, _g + 30], [_x0, _y0, _g], objNull, objNull, true, 1, "GEOM", "VIEW"]) isEqualTo []) }, "p1 has the shop", 20, [_x0, _y0, _g]] call skd_fnc_waitUntil;

bk_costs = [];
// A bar this case misses is kept, and the check goes on to the next case, so one run reads every case; the
// last step fails on each bar missed.
bk_missed = [];
private _soft = {
    params ["_got", "_op", "_want", "_what"];
    private _ok = switch (_op) do {
        case "==": { _got isEqualTo _want };
        case "<=": { _got <= _want };
        case "<": { _got < _want };
        default { false };
    };
    if (!_ok) then { bk_missed pushBack [bk_case, _what, _got, _op, _want] };
};
private _case = {
    params ["_name", "_mag", "_stand", "_dir", "_target", "_gun", "_want", ["_pickUp", false], ["_high", false]];
    [_name, {
        bk_case = _name;
        ["p1", _stand, _dir] call skd_fnc_place;
        ["p1", { isTouchingGround (_this select 0) }, "p1 stands", 10, [_p1]] call skd_fnc_waitUntil;
        private _r = ["p1", {
            _this call ((call skd_lib_backend_spk10) get "looseCase")
        }, [_p1, _mag, _target, _gun, _pickUp, _high], 110] call skd_fnc_on;
        _r = createHashMapFromArray _r;
        [_name, _r] call skd_fnc_evidence;
        private _length = [agh_ropeLengthShort, agh_ropeLengthLong] select (_mag isEqualTo "agh_hook_long");
        [_r get "left", "==", true, "the hook leaves"] call skd_fnc_expect;
        [_r get "entry", "==", true, "p1 steps a loose rope at it"] call skd_fnc_expect;
        if (_want isNotEqualTo "any") then { [_r get "outcome", "==", _want, format ["the hook's %1", _want]] call _soft };
        [_r get "endGap", "<=", 0.3, "its end within 0.3 m of the hook p1 draws in every frame of the flight"] call _soft;
        [_r get "looseEndStart", "<=", 0.5, "its other end starts within 0.5 m of where the hook left"] call _soft;
        [abs ((_r get "length") - _length), "<=", 0.05 * _length, "it is as long as its version within 5 %"] call _soft;
        [_r get "mostSpan", "<=", 1.05 * _length, "it never stretches 5 % beyond its length"] call _soft;
        [_r get "flight", "<=", 0.05, "the hook flies as a throw with no rope (m/s)"] call _soft;
        [_r get "origin", "==", false, "no point is ever at the map origin"] call _soft;
        bk_costs pushBack [_name, _r get "msAvg", _r get "msMost", _r get "frames", _r get "rays", _r get "rayMs"];
        [_r get "looseLeft" && { (_r get "outcome") isEqualTo "catch" }, "==", false, "no loose rope stays after a catch"] call _soft;
        if ((_r get "outcome") isEqualTo "catch") then {
            [_r get "drawnS", "<=", 1, "the rope of ROPE-01 is there within 1 s of the touch"] call _soft;
            [_r get "both", "<=", 0.1, "no more than 0.1 s of both"] call _soft;
            [_r get "neither", "<=", 0.1, "no more than 0.1 s of neither"] call _soft;
        };
        if ((_r get "outcome") isEqualTo "miss") then {
            (_r get "lying") params ["_under", "_hanging", "_through", "_ground"];
            [_r get "still", "==", true, "after a miss the rope lies still"] call _soft;
            [_r get "stillS", "<=", 5, "within 5 s of the hook coming to rest"] call _soft;
            [_under, "<=", 0.1, "no point more than 0.1 m under the surface it lies on"] call _soft;
            [_through, "==", 0, "no length through a roof, floor or wall"] call _soft;
            [_ground, "==", 0, "no point under the ground"] call _soft;
            [_hanging, "==", 0, "no point hangs in the air but over an edge it crosses"] call _soft;
            if (_pickUp) then {
                [_r get "pickedUp", "==", true, "the hook is picked up"] call _soft;
                [_r get "looseAfterPickUp", "==", false, "no loose rope stays after the pick-up"] call _soft;
            };
        };
    }] call skd_fnc_step;
};

private _south = [_x0, _faceY - 8, _g];
{
    _x params ["_mag", "_gun"];
    private _how = format ["%1 %2", ["thrown", "fired"] select _gun, _mag];
    [format ["%1 at open ground: a miss, picked up", _how], _mag, [_x0 - 20, _y0 - 30, _g], 180, [_x0 - 20, _y0 - 40, _g], _gun, "miss", true] call _case;
    [format ["%1 at the shop's wall: a miss at its foot", _how], _mag, _south, 0, [_x0, _faceY, _g + 3], _gun, "miss"] call _case;
    [format ["%1 onto the shop's roof at its lip: a catch", _how], _mag, _south, 0, [_x0, _lipY + 0.4, _roofZ], _gun, "catch", false, true] call _case;
    [format ["%1 onto the middle of the shop's roof: a miss, the rope across the edge", _how], _mag, _south, 0, [_x0, _y0, _roofZ], _gun, "miss", false, true] call _case;
    if (_plat isNotEqualTo []) then {
        [format ["%1 onto the tower's platform", _how], _mag, [_x0 + 60, _y0 - 12, _g], 0, _plat, _gun, "any", false, true] call _case;
    };
    if (_rockTop isNotEqualTo []) then {
        [format ["%1 onto the rock", _how], _mag, [_x0 + 120, _y0 - 12, _g], 0, _rockTop, _gun, "any", false, true] call _case;
    };
    if (_gun) then {
        [format ["%1 at the sky: the rope runs out and the hook falls with it", _how], _mag, [_x0 - 40, _y0 - 60, _g], 0, [_x0 - 40, _y0 - 40, _g + 200], true, "miss"] call _case;
    };
} forEach [["agh_hook_short", false], ["agh_hook_long", false], ["agh_hook_short", true], ["agh_hook_long", true]];

["two hooks in flight at once, each with its loose rope", {
    ["p1", [_x0 - 60, _y0 - 30, _g], 180] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u"];
        private _lib = call skd_lib_backend_spk10;
        private _ai = (createGroup [side group _u, true]) createUnit ["B_Soldier_F", (getPosATL _u) vectorAdd [3, 0, 0], [], 0, "CAN_COLLIDE"];
        _ai addMagazine "agh_hook_long";
        private _keys0 = keys agh_sim;
        private _most = 0;
        private _cost = 0;
        _ai forceWeaponFire ["agh_muzzle_hook_long", "agh_muzzle_hook_long"];
        [_u, "agh_hook_short", [(getPosASL _u) select 0, ((getPosASL _u) select 1) - 12, (getPosASL _u) select 2], false] call (_lib get "shoot");
        private _t = diag_tickTime;
        waitUntil {
            private _new = ((keys agh_sim) - _keys0) select { private _e = agh_sim get _x; (_e get "kind") isEqualTo "loose" && { (typeOf (_e get "obj")) isEqualTo "agh_ammo_hook" } };
            _most = _most max (count _new);
            diag_tickTime - _t > 3
        };
        private _all = ((keys agh_sim) - _keys0) apply { agh_sim get _x };
        { _cost = _cost max (_x get "msMost") } forEach _all;
        deleteVehicle _ai;
        [_most, count _all, _cost]
    }, [_p1], 60] call skd_fnc_on;
    ["two in flight: most loose ropes in flight at once, loose ropes made, the dearest frame of one (ms)", _r] call skd_fnc_evidence;
    bk_case = "two in flight";
    [_r select 0, "==", 2, "two loose ropes fly at once"] call _soft;
}] call skd_fnc_step;

["20 missed hooks lie with 30 m ropes, still, and with them no per-frame script", {
    private _holders = [];
    for "_i" from 0 to 19 do {
        _holders pushBack (["server", {
            params ["_p"];
            ["agh_hook_long", _p, [0, 0, 1]] call agh_fnc_missedHook
        }, [[_x0 - 100 + (_i mod 5) * 8, _y0 - 100 + (floor (_i / 5)) * 8, _g]]] call skd_fnc_on);
    };
    private _r = ["p1", {
        params ["_holders"];
        private _t = diag_tickTime;
        waitUntil { (_holders findIf { isNull _x }) < 0 || { diag_tickTime - _t > 10 } };
        private _keys0 = keys agh_sim;
        { [_x, "agh_hook_long", (getPosASL _x) vectorAdd [0, 0, 1.5]] call agh_fnc_simLoose } forEach _holders;
        private _new = ((keys agh_sim) - _keys0) apply { agh_sim get _x };
        private _g0 = time;
        private _most = 0;
        _t = diag_tickTime;
        waitUntil {
            private _sum = 0;
            { _sum = _sum + (_x get "ms") } forEach _new;
            _most = _most max _sum;
            ((_new findIf { _x get "awake" }) < 0) || { diag_tickTime - _t > 60 }
        };
        private _lib = call skd_lib_backend_spk10;
        private _worst = [0, 0, 0, 0];
        {
            private _l = [(_x get "rope") get "pos", player] call (_lib get "lying");
            _worst = [(_worst select 0) max (_l select 0), (_worst select 1) + (_l select 1), (_worst select 2) + (_l select 2), (_worst select 3) + (_l select 3)];
        } forEach _new;
        [count _new, (time - _g0), (_new findIf { _x get "awake" }) < 0, agh_sim_eh, _worst]
    }, [_holders], 90] call skd_fnc_on;
    ["20 lying: loose ropes, s until all are still, all still, the handler (-1: none), [most under, hanging, through, under the ground]", _r] call skd_fnc_evidence;
    bk_case = "20 lying";
    [_r select 2, "==", true, "all 20 lie still"] call _soft;
    [_r select 3, "==", -1, "with every rope still no per-frame script runs (PERF-01)"] call _soft;
}] call skd_fnc_step;

["what a loose rope costs on p1's machine (PERF-02)", {
    ["each case: name, ms a frame on average, the dearest frame (ms), frames, rays cast, ms in rays", bk_costs] call skd_fnc_evidence;
    private _worst = 0;
    { _worst = _worst max (_x select 1) } forEach bk_costs;
    bk_case = "cost";
    [_worst, "<", 2.0, "a loose rope in flight or falling costs under 2.0 ms a frame on average, collision and drawing in"] call _soft;
    ["the bars missed: case, bar, reading", bk_missed] call skd_fnc_evidence;
    [count bk_missed, "==", 0, "the loose rope meets every bar of SPK-10 step 2"] call skd_fnc_expect;
}] call skd_fnc_step;
