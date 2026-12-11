// @check FB-02 The grapple gun's hook plays the catch sound once at the line's anchor when it catches, and the miss sound, a different sound, once where it touched when it misses
// @tags acceptance acceptance-m04 FB-02 SIG-01 GUN-04
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// FB-02 for the gun's hook (docs/grapple-gun.md: the server plays agh_snd_catch once at the
// anchor on a catch and agh_snd_miss on a miss). p1 fires at the block's lip: the server raises
// agh_soundPlayed once, agh_snd_catch, within 0.5 m of the line anchor, and no other sound within
// 3 s. p1 rides down off the line, and the reel plays nothing. Then p1 fires at the face 4.5 m
// under the lip: the server plays agh_snd_miss once, within 0.5 m of where the hook touched, and
// no other. The two are different CfgSounds classes with different files (M01's FB-02). How they
// sound is the user's, in G7.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
private _unit = ["p1"] call skd_fnc_player;

["the catch sound plays once at the anchor", {
    params ["_top", "_fy", "_unit"];
    private _m4 = call skd_lib_acceptance_m04;
    ["server", { ["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;
    ([_top, _fy] call (_m4 get "onLine")) params ["_line"];
    private _at = ["server", { getPosASL (_this select 0) }, [_line]] call skd_fnc_on;
    ["server", { count (["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "heard")) > 0 }, "the server plays a sound", 5] call skd_fnc_waitUntil;
    ["server", { count (["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "heard")) > 1 }, "a second sound", 3] call skd_fnc_tryWaitUntil;
    private _sounds = ["server", { (["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "heard")) apply { _x select 1 } }] call skd_fnc_on;
    ["the sounds [class, position]; the line anchor", [_sounds, _at]] call skd_fnc_evidence;
    [_sounds apply { _x select 0 }, "==", ["agh_snd_catch"], "the catch sound plays once, and no other"] call skd_fnc_expect;
    [((_sounds select 0) select 1) distance _at, "<", 0.5, "the catch sound plays at the anchor"] call skd_fnc_expect;
    ["server", { ["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" }, "p1 rides down off the line", 20] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
    ["p1", _unit] call (_m4 get "loaded");
    private _reel = ["server", { (["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "heard")) apply { _x select 1 } }] call skd_fnc_on;
    ["the sounds while p1 rode down and the line reeled in", _reel] call skd_fnc_evidence;
    [_reel, "==", [], "riding off and the reel play neither the catch nor the miss sound"] call skd_fnc_expect;
}, [_top, _fy, _unit]] call skd_fnc_step;

["the miss sound, a different one, plays once where the hook touched", {
    params ["_top", "_fy", "_unit"];
    private _m4 = call skd_lib_acceptance_m04;
    ["server", { ["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;
    [_unit, _top, _fy, 6, 0] call (_m4 get "standAt");
    private _shot = ["p1", _unit, [100, _fy, _top - 4.5]] call (_m4 get "fire");
    ["server", { count (["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "heard")) > 0 }, "the server plays a sound", 5] call skd_fnc_waitUntil;
    ["server", { count (["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "heard")) > 1 }, "a second sound", 3] call skd_fnc_tryWaitUntil;
    private _sounds = ["server", { (["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "heard")) apply { _x select 1 } }] call skd_fnc_on;
    ["the sounds [class, position]; the touch", [_sounds, _shot select 1]] call skd_fnc_evidence;
    [count (_shot select 1), ">", 0, "the hook touches the face (the check's staging)"] call skd_fnc_expect;
    [_sounds apply { _x select 0 }, "==", ["agh_snd_miss"], "the miss sound plays once, and no other"] call skd_fnc_expect;
    [((_sounds select 0) select 1) distance ((_shot select 1) select 2), "<", 0.5, "the miss sound plays where the hook touched"] call skd_fnc_expect;
    private _files = ["p1", { ["agh_snd_catch", "agh_snd_miss"] apply { (getArray (configFile >> "CfgSounds" >> _x >> "sound")) param [0, ""] } }] call skd_fnc_on;
    ["the sound files [catch, miss]", _files] call skd_fnc_evidence;
    [_files select 0, "!=", _files select 1, "the catch and the miss are different sounds"] call skd_fnc_expect;
    ["p1", _unit] call (_m4 get "loaded");
}, [_top, _fy, _unit]] call skd_fnc_step;
