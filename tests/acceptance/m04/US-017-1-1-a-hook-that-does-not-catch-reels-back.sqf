// @check US-017-1-1 A gun's hook that touches no edge is a miss: the miss sound plays once where it touched, the hook reels back over the way it went out, the shooter is not moved, nothing lies on the ground, and the gun fires again
// @tags acceptance acceptance-m04 US-017 GUN-04 FB-02 ITM-04
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// US-017 criteria 1 (the hook does not catch), 2 and 3, GUN-04 and FB-02 for the miss. p1 fires
// at the middle of the block's flat face, 4.5 m below its lip, which ROPE-03 gives no edge: the
// server decides agh_decided [p1, agh_gun_hook, "miss", "noEdge"], plays agh_snd_miss once
// (agh_soundPlayed) within 0.5 m of where the hook touched, as p1's machine saw it, and no other
// sound; it has the gun HOOK_OUT, REELING and LOADED, the reel taking the way the hook went out,
// from the muzzle to the touch, over the reel-in speed, within 0.5 s. p1 is never moved: every
// frame from before the shot until the gun is loaded it is attached to nothing, on no line, OFF
// and within 0.3 m of where it stood (M03's "track"). No line anchor, rope or missed hook stays.
// Then p1 fires again and the hook leaves the muzzle: the server has the gun HOOK_OUT.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
private _unit = ["p1"] call skd_fnc_player;
["server", { ["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;

["the hook at a flat face misses and reels back", {
    params ["_top", "_fy", "_unit"];
    private _m4 = call skd_lib_acceptance_m04;
    [_unit, _top, _fy, 6, 0] call (_m4 get "standAt");
    ["server", { _this call ((call skd_lib_acceptance_m04) get "gsWatch") }, [_unit]] call skd_fnc_on;
    ["p1", { [[player]] call ((call skd_lib_acceptance_m03) get "track") }] call skd_fnc_on;
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = ["p1", _unit, [100, _fy, _top - 4.5]] call (_m4 get "fire");
    private _dec = [_seen] call ((call skd_lib_acceptance_m01) get "decided");
    ["the shot [fire, contact, aim]; the decision", [_shot, _dec]] call skd_fnc_evidence;
    [count (_shot select 1), ">", 0, "the hook touches the face"] call skd_fnc_expect;
    [abs ((((_shot select 1) select 2) select 2) - (_top - 4.5)), "<", 0.6, "the hook touches the face where it was aimed (the check's aim)"] call skd_fnc_expect;
    [_dec, "==", [_unit, "agh_gun_hook", "miss", "noEdge"], "agh_decided [p1, agh_gun_hook, miss, noEdge]"] call skd_fnc_expect;
    private _out = (((_shot select 0) select 1) distance ((_shot select 1) select 2));
    [_unit, _out, "the reel after the miss"] call (_m4 get "reelHolds");
    private _track = ["p1", { call ((call skd_lib_acceptance_m03) get "trackStop") }] call skd_fnc_on;
    ["p1 from before the shot until loaded: [frames, ever attached, ever on a rope, climb states, farthest moved m]", _track] call skd_fnc_evidence;
    (_track select 0) params ["", "_att", "_on", "_states", "_far"];
    [[_att, _on, _states], "==", [false, false, ["OFF"]], "p1 is never attached, never on a line and stays OFF"] call skd_fnc_expect;
    [_far, "<", 0.3, "p1 is not moved"] call skd_fnc_expect;
    ["server", { count (["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "heard")) > 1 }, "a second sound", 2] call skd_fnc_tryWaitUntil;
    private _sounds = ["server", { (["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "heard")) apply { _x select 1 } }] call skd_fnc_on;
    ["the sounds the server played [class, position]; where the hook touched", [_sounds, (_shot select 1) select 2]] call skd_fnc_evidence;
    [_sounds apply { _x select 0 }, "==", ["agh_snd_miss"], "the miss sound plays once, and no other"] call skd_fnc_expect;
    [((_sounds select 0) select 1) distance ((_shot select 1) select 2), "<", 0.5, "the miss sound plays where the hook touched"] call skd_fnc_expect;
    [0, 0, "after the miss:"] call (_m4 get "nothingLeft");
}, [_top, _fy, _unit]] call skd_fnc_step;

["once the hook is back the gun fires again", {
    params ["_top", "_fy", "_unit"];
    private _m4 = call skd_lib_acceptance_m04;
    ["server", { _this call ((call skd_lib_acceptance_m04) get "gsWatch") }, [_unit]] call skd_fnc_on;
    ["p1", _unit, [100, _fy, _top - 4.5]] call (_m4 get "fire");
    ["server", { "HOOK_OUT" in ((missionNamespace getVariable ["acc_m04_gs", []]) apply { _x select 1 }) }, "the server has the gun HOOK_OUT again", 5] call skd_fnc_waitUntil;
    ["p1", _unit] call (_m4 get "loaded");
}, [_top, _fy, _unit]] call skd_fnc_step;
