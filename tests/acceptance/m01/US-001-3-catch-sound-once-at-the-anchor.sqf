// @check US-001-3 A catch plays the catch sound once, at the anchor
// @tags acceptance acceptance-m01 US-001 FB-02
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 60
//
// US-001 criterion 3 and FB-02 for a catch. The server raises agh_soundPlayed once for each
// catch or miss sound it plays, at the point it plays it (spec/07-tech-stack.md, 6.6), and one
// playSound3D from the server reaches every machine (docs/thrown-hook.md). The check holds that
// a catch plays agh_snd_catch once, within 0.5 m of the anchor, and no other sound within 3 s
// of it. How far players hear it, about 50 m, is a hearing: the user's, in M01's G7.

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
["server", { ["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;
["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;

private _r = ["agh_hook_short"] call (_acc get "catchAt");
_r params ["_anchor", "_shot", "_lip", "_obj", "_dec"];
[_dec select 2, "==", "catch", "the hook catches on the container's lip"] call skd_fnc_expect;

["the catch sound plays once, at the anchor", {
    params ["_anchor"];
    ["server", { count (["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "heard")) > 0 }, "the server plays a sound", 5] call skd_fnc_waitUntil;
    private _second = ["server", { count (["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "heard")) > 1 }, "a second sound", 3] call skd_fnc_tryWaitUntil;
    private _sounds = ["server", { (["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "heard")) apply { _x select 1 } }] call skd_fnc_on;
    private _apos = ["server", { getPosASL (_this select 0) }, [_anchor]] call skd_fnc_on;
    ["sounds the server played, and the anchor", [_sounds, _apos]] call skd_fnc_evidence;
    [count _sounds, "==", 1, "the server plays one sound for the catch, and no second within 3 s"] call skd_fnc_expect;
    [(_sounds select 0) select 0, "==", "agh_snd_catch", "the sound is the catch sound"] call skd_fnc_expect;
    [((_sounds select 0) select 1) distance _apos, "<", 0.5, "the catch sound plays at the anchor"] call skd_fnc_expect;
}, [_anchor]] call skd_fnc_step;
