// @check US-017-1-2 A gun's hook that passes the maximum range is a miss: the miss sound plays once at the shooter, the hook reels back over the range, the shooter is not moved, nothing lies on the ground, and the gun fires again
// @tags acceptance acceptance-m04 US-017 GUN-04 GUN-06 FB-02 ITM-04
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// US-017 criteria 1 (the hook passes the maximum range), 2 and 3, GUN-04, GUN-06 and FB-02 for a
// miss beyond the range. p1 fires up into the open sky (the suite's "skyShot"), where nothing
// lies within 51 m. The hook flies past agh_gunRange, 40 m, from the muzzle without touching
// anything first; the server decides agh_decided [p1, agh_gun_hook, "miss", "outOfReach"] and
// plays agh_snd_miss once, at the shooter, within 2 m of p1's feet (docs/grapple-gun.md, "A
// miss"), and no other sound. The gun is REELING and then LOADED after the maximum range over
// the reel-in speed, within 0.5 s. p1 is never moved, and nothing stays. Then p1 fires again.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
private _unit = ["p1"] call skd_fnc_player;
["server", { ["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;
private _range = ["server", { agh_gunRange }] call skd_fnc_on;

["the hook flies past the range and reels back", {
    params ["_top", "_fy", "_unit", "_range"];
    private _m4 = call skd_lib_acceptance_m04;
    ["server", { _this call ((call skd_lib_acceptance_m04) get "gsWatch") }, [_unit]] call skd_fnc_on;
    [_unit, _top, _fy, 12, 0, 180] call (_m4 get "standAt");
    ["p1", { [[player]] call ((call skd_lib_acceptance_m03) get "track") }] call skd_fnc_on;
    ([_top, _fy, 0, "", false] call (_m4 get "skyShot")) params ["_shot", "_dec", "_at"];
    // How far the hook flew from the muzzle before its first touch, if any, as p1's machine saw it.
    private _flight = ["p1", {
        private _p0 = (acc_m04_shot get "fire") select 1;
        private _c = acc_m04_shot getOrDefault ["contact", []];
        private _tc = if (_c isEqualTo []) then { 1e12 } else { _c select 0 };
        private _far = 0;
        { if ((_x select 0) < _tc) then { _far = _far max ((_x select 1) distance _p0) } } forEach (acc_m04_shot get "track");
        [_far, if (_c isEqualTo []) then { -1 } else { (_c select 2) distance _p0 }]
    }] call skd_fnc_on;
    ["the decision; [farthest from the muzzle before any touch, m; the touch from the muzzle, m (-1 none)]; the range", [_dec, _flight, _range]] call skd_fnc_evidence;
    [_flight select 0, ">=", _range - 1, "the hook flies out to the maximum range without touching anything (the check's aim)"] call skd_fnc_expect;
    [_dec, "==", [_unit, "agh_gun_hook", "miss", "outOfReach"], "agh_decided [p1, agh_gun_hook, miss, outOfReach]"] call skd_fnc_expect;
    [_unit, _range, "the reel after the miss beyond the range"] call (_m4 get "reelHolds");
    private _track = ["p1", { call ((call skd_lib_acceptance_m03) get "trackStop") }] call skd_fnc_on;
    ["p1 from before the shot until loaded: [frames, ever attached, ever on a rope, climb states, farthest moved m]", _track] call skd_fnc_evidence;
    (_track select 0) params ["", "_att", "_on", "_states", "_far"];
    [[_att, _on, _states], "==", [false, false, ["OFF"]], "p1 is never attached, never on a line and stays OFF"] call skd_fnc_expect;
    [_far, "<", 0.3, "p1 is not moved"] call skd_fnc_expect;
    ["server", { count (["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "heard")) > 1 }, "a second sound", 2] call skd_fnc_tryWaitUntil;
    private _sounds = ["server", { (["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "heard")) apply { _x select 1 } }] call skd_fnc_on;
    ["the sounds the server played [class, position]; p1's feet at the shot", [_sounds, _at]] call skd_fnc_evidence;
    [_sounds apply { _x select 0 }, "==", ["agh_snd_miss"], "the miss sound plays once, and no other"] call skd_fnc_expect;
    [((_sounds select 0) select 1) distance _at, "<", 2, "the miss sound plays at the shooter"] call skd_fnc_expect;
    [0, 0, "after the miss beyond the range:"] call (_m4 get "nothingLeft");
}, [_top, _fy, _unit, _range]] call skd_fnc_step;

["once the hook is back the gun fires again", {
    params ["_top", "_fy", "_unit"];
    private _m4 = call skd_lib_acceptance_m04;
    ["server", { _this call ((call skd_lib_acceptance_m04) get "gsWatch") }, [_unit]] call skd_fnc_on;
    [_top, _fy] call (_m4 get "skyShot");
    ["server", { "HOOK_OUT" in ((missionNamespace getVariable ["acc_m04_gs", []]) apply { _x select 1 }) }, "the server has the gun HOOK_OUT again", 5] call skd_fnc_waitUntil;
    ["p1", _unit] call (_m4 get "loaded");
}, [_top, _fy, _unit]] call skd_fnc_step;
