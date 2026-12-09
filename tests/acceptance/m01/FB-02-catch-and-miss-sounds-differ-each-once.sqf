// @check FB-02 The catch sound and the miss sound are two different sounds, each played once, at the anchor or the touched point
// @tags acceptance acceptance-m01 FB-02 US-001 US-025
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 90
//
// FB-02. The server raises agh_soundPlayed [soundClass, positionASL] once for each catch or miss
// sound it plays (spec/07-tech-stack.md, 6.6). p1 throws onto a container's lip, a catch, and
// then at open ground, a miss. The catch plays agh_snd_catch once, within 0.5 m of the anchor;
// the miss plays agh_snd_miss once, within 0.5 m of where the hook touched, as p1's machine saw
// it. No other sound plays within 3 s of either. The two are different CfgSounds classes with
// different sound files. How each sounds and how far it carries is the user's, in M01's G7.

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
["server", { ["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;
["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;

["the catch and miss sounds are two sounds", {
    private _files = ["p1", { ["agh_snd_catch", "agh_snd_miss"] apply { (getArray (configFile >> "CfgSounds" >> _x >> "sound")) param [0, ""] } }] call skd_fnc_on;
    ["the sound files of agh_snd_catch and agh_snd_miss", _files] call skd_fnc_evidence;
    [(_files select 0) isNotEqualTo "" && { (_files select 1) isNotEqualTo "" }, "==", true, "both sounds are CfgSounds classes with a sound file"] call skd_fnc_expect;
    [_files select 0, "!=", _files select 1, "the catch and the miss play different sound files"] call skd_fnc_expect;
}] call skd_fnc_step;

private _r = ["agh_hook_short"] call (_acc get "catchAt");
_r params ["_anchor", "_shot", "_lip", "_obj", "_dec"];
[_dec select 2, "==", "catch", "the hook catches on the container's lip"] call skd_fnc_expect;

["the catch plays the catch sound once, at the anchor", {
    params ["_anchor"];
    ["server", { count (["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "heard")) > 0 }, "the server plays a sound", 5] call skd_fnc_waitUntil;
    ["server", { count (["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "heard")) > 1 }, "a second sound", 3] call skd_fnc_tryWaitUntil;
    private _sounds = ["server", { (["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "heard")) apply { _x select 1 } }] call skd_fnc_on;
    private _apos = ["server", { getPosASL (_this select 0) }, [_anchor]] call skd_fnc_on;
    ["the catch: sounds played, the anchor", [_sounds, _apos]] call skd_fnc_evidence;
    [_sounds apply { _x select 0 }, "==", ["agh_snd_catch"], "one sound plays for the catch, the catch sound"] call skd_fnc_expect;
    [((_sounds select 0) select 1) distance _apos, "<", 0.5, "it plays at the anchor"] call skd_fnc_expect;
}, [_anchor]] call skd_fnc_step;

["the miss plays the miss sound once, where the hook touched", {
    params ["_obj"];
    private _acc = call skd_lib_acceptance_m01;
    call (_acc get "takeDown");
    deleteVehicle _obj;
    ["server", { isNull (_this select 0) }, "the container is gone", 5, [_obj]] call skd_fnc_waitUntil;
    ["server", { ["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;
    private _x0 = _acc get "X";
    private _y0 = _acc get "Y";
    private _row = ["open ground", objNull, [_x0, _y0, getTerrainHeightASL [_x0, _y0]], 180, 2, 8] call (_acc get "throwOnce");
    [(_row select 2) select 2, "==", "miss", "the hook thrown at open ground misses"] call skd_fnc_expect;
    ["server", { count (["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "heard")) > 1 }, "a second sound", 3] call skd_fnc_tryWaitUntil;
    private _sounds = ["server", { (["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "heard")) apply { _x select 1 } }] call skd_fnc_on;
    private _touched = (_row select 1) select 1;
    ["the miss: sounds played, where the hook touched", [_sounds, _touched]] call skd_fnc_evidence;
    [_sounds apply { _x select 0 }, "==", ["agh_snd_miss"], "one sound plays for the miss, the miss sound"] call skd_fnc_expect;
    [((_sounds select 0) select 1) distance _touched, "<", 0.5, "it plays where the hook touched"] call skd_fnc_expect;
}, [_obj]] call skd_fnc_step;
