// @check US-017 A grapple gun hook that does not catch, or passes the maximum range, reels back with the miss sound, the shooter unmoved, nothing on the ground, and the gun fires again
// @tags backend backend-m04 backend-gun US-017 US-018 US-028 GUN-04 GUN-06 FB-02 SIG-01
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-017 1 to 3, US-018 3, GUN-04 and GUN-06 (docs/grapple-gun.md, "A miss"). p1, armed and at rest, fires at
// the open ground 20 m ahead: the server decides a miss, noEdge, plays the miss sound once where the hook
// touched, and reels the hook back, LOADED within the way out divided by the reel-in speed; no line is made
// and nothing lies on the ground. p1 has not moved. It then fires level into the open sky: the hook passes
// the maximum range and misses, outOfReach, with the miss sound, and reels in within the maximum range
// divided by the reel-in speed. Each time, the gun holds its hook again.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;

private _nothingLies = {
    ["server", { (allMissionObjects "agh_anchor") isEqualTo [] && { (allMissionObjects "agh_hook_holder") isEqualTo [] }
        && { ((allMissionObjects "agh_line_anchor") select { !(_x getVariable ["agh_rope_removed", false]) }) isEqualTo [] } },
        "no rope, no hook and no line lies anywhere on the server", 5] call skd_fnc_waitUntil;
};

["p1 fires at the open ground: a miss, the miss sound where it touched, and the hook reels back", {
    call (bk_gun get "armP1");
    private _stood = ["p1", _scene, 40] call (bk_gun get "stand");
    call (bk_gun get "logStart");
    private _target = _stood vectorAdd [0, 20, 0];
    _target set [2, getTerrainHeightASL _target];
    (["p1", _target] call (bk_gun get "shoot")) params ["_t", "_dec", "_lines", "_snd"];
    ["the shot", _t] call skd_fnc_evidence;
    [_dec, "==", [_p1, "agh_gun_hook", "miss", "noEdge"], "agh_decided names p1, the gun's hook, a miss and noEdge"] call skd_fnc_expect;
    [count _lines, "==", 0, "no line is made"] call skd_fnc_expect;
    [_snd apply { _x select 0 }, "==", ["agh_snd_miss"], "one sound, the miss sound"] call skd_fnc_expect;
    [((_snd select 0) select 1) distance ((_t get "report") param [1, _target]), "<", 1, "the miss sound plays where the hook touched"] call skd_fnc_expect;
    private _way = (_t get "origin") distance ((_t get "report") param [1, _target]);
    private _s = ["p1", (_way / agh_reelSpeed) + 1.5] call (bk_gun get "expectBack");
    [_s, "~=", [_way / agh_reelSpeed, 1], "the reel takes the way out divided by the reel-in speed"] call skd_fnc_expect;
    private _at = ["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on;
    [_at distance _stood, "<", 0.3, "p1 has not moved"] call skd_fnc_expect;
    call _nothingLies;
}] call skd_fnc_step;

["p1 fires level into the open sky: past the maximum range the hook misses and reels back", {
    private _stood = ["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on;
    call (bk_gun get "logStart");
    (["p1", _stood vectorAdd [0, 300, 80], 80] call (bk_gun get "shoot")) params ["_t", "_dec", "_lines", "_snd"];
    ["the shot", _t] call skd_fnc_evidence;
    [_dec, "==", [_p1, "agh_gun_hook", "miss", "outOfReach"], "agh_decided names p1, the gun's hook, a miss and outOfReach"] call skd_fnc_expect;
    [(_t get "last") distance (_t get "origin"), "<", agh_gunRange + 5, "the hook goes no further than the maximum range"] call skd_fnc_expect;
    [_snd apply { _x select 0 }, "==", ["agh_snd_miss"], "one sound, the miss sound"] call skd_fnc_expect;
    ["p1", (agh_gunRange / agh_reelSpeed) + 1.5] call (bk_gun get "expectBack");
    private _at = ["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on;
    [_at distance _stood, "<", 0.3, "p1 has not moved"] call skd_fnc_expect;
    call _nothingLies;
}] call skd_fnc_step;
