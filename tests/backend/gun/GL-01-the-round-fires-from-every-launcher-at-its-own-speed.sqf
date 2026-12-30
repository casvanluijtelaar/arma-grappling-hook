// @check GL-01 The 40mm round loads in every 40mm launcher of the game and in no multi-shot or GP-25 well, leaves each at the launch speed setting from its muzzle, and comes back as a round to load again
// @tags backend backend-m07 backend-gun GL-01 GL-02 CFG-01 RET-01 ROPE-02 US-002
// @setups sp-cba dedicated-two-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// No other test covers the launchers: which muzzles take the round, by the game's own list of compatible magazines, that
// two launchers whose configs differ, the EGLM and the MX 3GL, send it off at agh_40mmSpeed, how far and how high it
// goes, and that the round a retrieved rope gives back loads and fires. The shooter is the last player there is, so in
// dedicated-two-cba it is p2, and p1 draws the rope of a round another player fired. What the round's landing leaves and
// what the server refuses is throw/THR-03-every-hook-leaves-a-rope's.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call skd_lib_backend_lay;
call (bk_rope get "cleanup");
private _players = call (bk_rope get "players");
private _m = _players select -1;
private _u = [_m] call skd_fnc_player;
{ ["server", _x] call skd_fnc_record } forEach ["agh_decided", "agh_ropeLaid", "agh_soundPlayed"];
[{ call (bk_lay get "clear") }, [], "server"] call skd_fnc_cleanup;
[{
    player removeMagazines "agh_40mm";
    { if (primaryWeapon player isEqualTo _x) then { player removeWeapon _x } } forEach ["arifle_MX_GL_F", "arifle_Katiba_GL_F"];
}, [], _m] call skd_fnc_cleanup;
private _egl = ["arifle_Katiba_GL_F", "EGLM", "Single"];
private _mx = ["arifle_MX_GL_F", "GL_3GL_F", "Single"];

["every muzzle that takes the game's 40mm grenade takes the round, and no multi-shot or GP-25 well holds it", {
    ([_m, {
        private _of = { params ["_w", "_mz"]; (compatibleMagazines [_w, _mz]) apply { toLowerANSI _x } };
        private _he = [];
        private _not = [];
        private _only = [];
        {
            private _w = configName _x;
            {
                private _mags = [_w, [_x, _w] select (_x == "this")] call _of;
                if ("1rnd_he_grenade_shell" in _mags) then {
                    _he pushBackUnique _x;
                    if !("agh_40mm" in _mags) then { _not pushBack [_w, _x] };
                } else {
                    if ("agh_40mm" in _mags) then { _only pushBack [_w, _x] };
                };
            } forEach (getArray (_x >> "muzzles") - ["SAFE"]);
        } forEach ("getNumber (_x >> 'scope') == 2 && { getNumber (_x >> 'type') in [1, 2, 4] }" configClasses (configFile >> "CfgWeapons"));
        private _wells = ("true" configClasses (configFile >> "CfgMagazineWells")) select {
            (configProperties [_x, "isArray _x"]) findIf { "agh_40mm" in (getArray _x apply { toLowerANSI _x }) } >= 0
        };
        [_he, _not, _only, _wells apply { configName _x }]
    }] call skd_fnc_on) params ["_he", "_not", "_only", "_wells"];
    ["the launchers' muzzles, by class", _he] call skd_fnc_evidence;
    [count _he, ">", 1, "the game has 40mm launchers"] call skd_fnc_expect;
    [_not, "==", [], "each takes the round"] call skd_fnc_expect;
    [_only, "==", [], "nothing else does"] call skd_fnc_expect;
    _wells sort true;
    [_wells, "==", ["CBA_40mm_M203", "UGL_40x36"], "the round is in the two single-shot wells alone"] call skd_fnc_expect;
}] call skd_fnc_step;

// [name, launcher, aim] call _shoot: a round fired south over open ground, and what it left. Returns [the shot, its anchor].
private _shoot = {
    params ["_name", "_launcher", "_aim"];
    private _from = [1000, 960, getTerrainHeightASL [1000, 960]];
    [_m, _from, 180] call skd_fnc_place;
    [_m, { isTouchingGround (_this select 0) && { vectorMagnitude velocity (_this select 0) < 0.1 } }, _name + ": the shooter stands still", 10, [_u]] call skd_fnc_waitUntil;
    ["server", { ((getPosASL (_this select 0)) distance2D (_this select 1)) < 1 }, _name + ": the server has the shooter there", 10, [_u, _from]] call skd_fnc_waitUntil;
    [[_m, { _this call (call skd_lib_backend_gun get "armLauncher") }, [_u, _launcher select 0, _launcher select 1], 40] call skd_fnc_on, "==", true, _name + ": the round is loaded"] call skd_fnc_expect;
    private _n = ["agh_decided", "agh_ropeLaid"] apply { count (["server", _x] call skd_fnc_events) };
    private _t = createHashMapFromArray ([_m, { _this call (call skd_lib_backend_gun get "fire") }, [_u, _aim, _launcher], 30] call skd_fnc_on);
    private _a = (["server", "agh_ropeLaid", 20, _n select 1] call skd_fnc_waitEvent) select 0;
    [((["server", "agh_decided"] call skd_fnc_events) select [_n select 0]) apply { _x get "args" }, "==", [[_u, "agh_40mm", "rest", ""]], _name + ": the server decides it once, a hook that lies"] call skd_fnc_expect;
    [["agh_source", "agh_item", "agh_length"] apply { _a getVariable _x }, "==", ["40mm", "agh_40mm", 100], _name + ": the rope is a 40mm round's, of 100 m"] call skd_fnc_expect;
    [_t get "looseAtShot", "==", true, _name + ": it flies with its loose rope"] call skd_fnc_expect;
    private _o = _t get "origin";
    [_name + ": speed, origin, highest over it, where it touched, m off across the ground", [_t get "speed", _o, (_t get "top") - (_o select 2), (_t get "hit") param [0, []], ((_t get "hit") param [0, _o]) distance2D _o]] call skd_fnc_evidence;
    [_t, _a]
};

["the game fires it as its own grenade, with no throw, and as soon as it can be fired after a load it goes where the player aims", {
    {
        _x params ["_name", "_launcher"];
        [_m, [1000, 960, getTerrainHeightASL [1000, 960]], 180] call skd_fnc_place;
        // Another player's machine has a copy of the round of its own: its speed in each of its first frames there.
        {
            [_x, {
                bk_copy = [];
                bk_copyU = _this select 0;
                bk_copyEh = bk_copyU addEventHandler ["FiredMan", {
                    params ["", "", "", "", "", "", "_p"];
                    [{
                        (_this select 0) params ["_p"];
                        if (isNull _p || { count bk_copy >= 20 }) exitWith { [_this select 1] call CBA_fnc_removePerFrameHandler };
                        bk_copy pushBack vectorMagnitude velocity _p;
                    }, 0, [_p]] call CBA_fnc_addPerFrameHandler;
                }];
                true
            }, [_u]] call skd_fnc_on;
        } forEach (_players - [_m]);
        private _t = createHashMapFromArray ([_m, { _this call (call skd_lib_backend_gun get "snap") }, [_u, _launcher], 40] call skd_fnc_on);
        [_name + ": the shot taken as soon as the load allows it", _t apply { [_x, _y] }] call skd_fnc_evidence;
        [_t get "fired", "==", true, _name + ": it fires"] call skd_fnc_expect;
        [_t get "thrown", "==", false, _name + ": the loaded round is none of the throwables, which the weapon key passes over"] call skd_fnc_expect;
        [(_t get "gestures") select { "throw" in _x }, "==", [], _name + ": no throw plays"] call skd_fnc_expect;
        [acos (((_t get "shot") vectorDotProduct (_t get "view")) min 1), "<", 1, _name + ": it leaves within 1 degree of where the player looks"] call skd_fnc_expect;
        {
            private _v = [_x, { bk_copyU removeEventHandler ["FiredMan", bk_copyEh]; bk_copy }] call skd_fnc_on;
            [format ["%1: the speed of %2's copy in its first frames", _name, _x], _v] call skd_fnc_evidence;
            [_v isNotEqualTo [] && { selectMax _v < 24 }, "==", true, format ["%1: %2 sees it leave at its launch speed and not at the grenade's", _name, _x]] call skd_fnc_expect;
        } forEach (_players - [_m]);
        ["server", { agh_lay_queue isEqualTo [] }, _name + ": its landing is decided", 25] call skd_fnc_waitUntil;
        call (bk_lay get "clear");
    } forEach [["EGLM", _egl], ["MX 3GL", _mx]];
}] call skd_fnc_step;

["both launchers send it off at 22.1 m/s from the muzzle, 50 m far at 45 degrees and 25 m up", {
    [["server", { agh_40mmSpeed }] call skd_fnc_on, "~=", [22.1, 0.01], "the setting is 22.1 m/s"] call skd_fnc_expect;
    {
        _x params ["_name", "_launcher"];
        ([_name + " at 45 degrees", _launcher, 45] call _shoot) params ["_t"];
        [_t get "speed", "~=", [22.1, 0.4], _name + ": it leaves at 22.1 m/s"] call skd_fnc_expect;
        private _o = _t get "origin";
        [_o distance2D [1000, 960], "<", 1.5, _name + ": it leaves from the muzzle"] call skd_fnc_expect;
        [((_t get "hit") select 0) distance2D _o, "~=", [51, 2.5], _name + ": it carries about 50 m"] call skd_fnc_expect;
        call (bk_lay get "clear");
    } forEach [["EGLM", _egl], ["MX 3GL", _mx]];
    (["straight up", _mx, 88] call _shoot) params ["_t"];
    [(_t get "top") - ((_t get "origin") select 2), "~=", [24.9, 1], "straight up it rises about 25 m"] call skd_fnc_expect;
    call (bk_lay get "clear");
}] call skd_fnc_step;

["with the setting at 30 m/s it leaves at 30, and the round of its retrieved rope loads and fires again", {
    [{ agh_40mmSpeed = _this select 0 }, [agh_40mmSpeed], "server"] call skd_fnc_cleanup;
    [{ agh_40mmSpeed = _this select 0 }, [agh_40mmSpeed], _m] call skd_fnc_cleanup;
    { [_x, { agh_40mmSpeed = 30; true }] call skd_fnc_on } forEach ["server", _m];
    (["at 30 m/s", _egl, 20] call _shoot) params ["_t", "_a"];
    [_t get "speed", "~=", [30, 0.5], "it leaves at 30 m/s"] call skd_fnc_expect;
    [_a, _players] call (bk_rope get "expectDrawn");
    private _c = _a getVariable "agh_corners";
    [_m, (_c select 0) vectorAdd [1.2, 0, 0], 0] call skd_fnc_place;
    [_m, _a] call (bk_rope get "retrieve");
    [[_m, { { _x == "agh_40mm" } count magazines (_this select 0) }, [_u]] call skd_fnc_on, "==", 1, "the shooter has one round back"] call skd_fnc_expect;
    [[_m, { params ["_u"]; [_u, "agh_40mm", "arifle_Katiba_GL_F", "EGLM"] call (call skd_lib_backend_gun get "load") }, [_u]] call skd_fnc_on, "==", true, "it is there to load"] call skd_fnc_expect;
    [_m, { (_this select 0) ammo "EGLM" == 1 && { !("agh_40mm" in magazines (_this select 0)) } }, "the same round is loaded again", 10, [_u]] call skd_fnc_waitUntil;
    ["the round again", _egl, 20] call _shoot;
}] call skd_fnc_step;
