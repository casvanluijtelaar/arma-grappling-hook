// @check US-017-2 Fired where nothing lies within its rope's length, short or long, the gun hook runs out of rope at its length from the shooter and falls from there; picked up, it is the gun hook of the same version, its loose rope goes with it, it is no throwable, and it loads and fires again
// @tags acceptance acceptance-m17 US-017 US-076 GUN-03 GUN-04 GUN-06 ITM-04 ROPE-11 THR-03 M17-012
// @setups sp-cba
// @timeout 240
//
// US-017 criteria 2 and 4, US-076 criteria 5 (picking the hook up takes its rope away) and 6
// (the gun's reach is its rope), GUN-04, GUN-06, ITM-04. p1 stands on open ground at [100, 90]
// and fires up and away to the south, 45 degrees over the ground, where nothing lies:
// 1. the short gun hook: the server decides a miss, "outOfReach"; the missed
//    hook lies on the ground where it falls from the point its rope ran out: across the ground
//    from agh_origin the rope's length times cos 45, within the range tolerance 1.5 m, laid,
//    holding agh_gunhook_short (spec/07, section 6.4: a missed gun hook's holder holds the gun
//    hook fired).
// 2. the long gun hook, the same with agh_ropeLengthLong and agh_gunhook_long.
// 3. p1 takes the short hook up with the game's Take (TakeMagazine): it carries agh_gunhook_short,
//    the holder is gone, and p1's machine removes its loose rope within 1 s (agh_looseGone).
//    It loads it into the gun with the game's reload and fires it again: agh_gunhook_short leaves
//    the gun.
// 4. p1 takes the long hook up: it carries agh_gunhook_long and no thrown hook; the game's
//    throwable (currentThrowable) is not it, as a gun hook is no throwable (ITM-04); dragged onto
//    the empty gun it loads, and fired it leaves the gun as agh_gunhook_long (US-017 criterion 4).

private _m17 = call skd_lib_acceptance_m17;
[["agh_gunhook_short", "agh_gunhook_long"]] call (_m17 get "begin");
private _here = [100, 90, getTerrainHeightASL [100, 90]];

private _sky = {
    params ["_mag", "_here", "_label"];
    private _m17 = call skd_lib_acceptance_m17;
    ["p1", { params ["_mag"]; acc_m17_kept = (magazines player) select { _x in ["agh_gunhook_short", "agh_gunhook_long"] && { _x isNotEqualTo _mag } }; { player removeMagazine _x } forEach acc_m17_kept; true }, [_mag]] call skd_fnc_on;
    [_here, 180] call (_m17 get "standAt");
    call (_m17 get "load");
    ["p1", { { player addMagazine _x } forEach acc_m17_kept; true }] call skd_fnc_on;
    private _len = ["server", { [agh_ropeLengthShort, agh_ropeLengthLong] select ((_this select 0) isEqualTo "agh_gunhook_long") }, [_mag]] call skd_fnc_on;
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = [_here vectorAdd [0, -100, 101.5], 4] call (_m17 get "fire");
    private _dec = [_seen] call ((call skd_lib_acceptance_m01) get "decided");
    [format ["%1: the flight's frames [s, projectile from where it left, drawn hook from there, hidden]", _label], ["p1", { private _f = acc_m17_shot get "fire"; (acc_m17_shot get "rows") apply { [(_x select 0) - (_f select 0), (_x select 1) distance (_f select 1), if ((_x select 4) isEqualTo []) then { -1 } else { ((_x select 4) select 1) distance (_f select 1) }, _x select 5] } }] call skd_fnc_on] call skd_fnc_evidence;
    private _far = ["p1", { private _o = (acc_m17_shot get "fire") select 1; private _d = 0; private _b = 0; { _d = _d max ((_x select 1) distance _o); if ((_x select 4) isNotEqualTo []) then { _b = _b max (((_x select 4) select 1) distance _o) } } forEach (acc_m17_shot get "rows"); [_b, count (acc_m17_shot get "rows"), _d] }] call skd_fnc_on;
    [format ["%1: the shot [fire, contact, aim]; the decision; [the furthest the drawn hook went from where it left, rows, the furthest the hidden projectile went]", _label], [_shot, _dec, _far]] call skd_fnc_evidence;
    [_dec select [1, 3], "==", [_mag, "miss", "outOfReach"], format ["the server decides a miss out of reach (%1)", _label]] call skd_fnc_expect;
    private _h = [15, _mag] call (_m17 get "laid");
    private _origin = ((_shot select 0) select 1);
    [format ["%1: the missed hook [holder, position, cargo, origin, up]", _label], _h] call skd_fnc_evidence;
    [(_h select 2), "==", [_mag], format ["the missed hook holds the %1 (%2)", _mag, _label]] call skd_fnc_expect;
    private _across = ((_h select 1) select [0, 2]) distance2D ((_h select 3) select [0, 2]);
    [abs (_across - _len * cos 45), "<=", 1.5, format ["the hook falls from where its rope ran out, %1 m out along the 45 degree shot, %2 m across the ground, within the range tolerance (%3)", _len, _len * cos 45, _label]] call skd_fnc_expect;
    [abs (((_h select 1) select 2) - getTerrainHeightASL (_h select 1)), "<=", 0.3, format ["the hook lies on the ground (%1)", _label]] call skd_fnc_expect;
    missionNamespace setVariable [format ["acc_m17_h_%1", _label], _h select 0];
};

["the short hook at the sky", _sky, ["agh_gunhook_short", _here, "short"]] call skd_fnc_step;
["the long hook at the sky", _sky, ["agh_gunhook_long", _here, "long"]] call skd_fnc_step;

["p1 takes the short hook up and fires it again", {
    params ["_h"];
    private _m17 = call skd_lib_acceptance_m17;
    private _at = getPosASL _h;
    [_at vectorAdd [0, 0.8, 0], 180] call (_m17 get "standAt");
    ["p1", { ["agh_looseGone"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;
    ["p1", { private _r = (_this select 0) getVariable ["agh_looseRope", objNull]; _r isEqualType objNull && { !isNull _r } }, "the short hook lies with its loose rope, the game's rope", 3, [_h]] call skd_fnc_waitUntil;
    private _rope = ["p1", { (_this select 0) getVariable ["agh_looseRope", objNull] }, [_h]] call skd_fnc_on;
    ["p1", { player action ["TakeMagazine", _this select 0, "agh_gunhook_short"]; true }, [_h]] call skd_fnc_on;
    ["server", { isNull (_this select 0) }, "the holder of the short hook is gone", 5, [_h]] call skd_fnc_waitUntil;
    private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
    // The rope goes with the hook (ROPE-11, "On a miss": "until the hook is picked up, which
    // takes both"), within 1 s, and p1's machine raises agh_looseGone (docs/thrown-hook.md).
    private _gone = ["p1", { isNull (_this select 0) }, "the loose rope is gone", 1, [_rope]] call skd_fnc_tryWaitUntil;
    ["p1", { count (["agh_looseGone"] call ((call skd_lib_acceptance_m01) get "heard")) > 0 }, "p1's machine removes the loose rope", 3] call skd_fnc_tryWaitUntil;
    private _g = ["p1", { [["agh_looseGone"] call ((call skd_lib_acceptance_m01) get "heard"), magazines player] }] call skd_fnc_on;
    ["taken: [agh_looseGone heard, magazines]; p1's tick when the holder was seen gone; the rope gone within 1 s", [_g, _t, _gone]] call skd_fnc_evidence;
    ["agh_gunhook_short" in (_g select 1), "==", true, "p1 carries the short hook it fired"] call skd_fnc_expect;
    [_gone, "==", true, "the game's rope goes with the hook within 1 s"] call skd_fnc_expect;
    [count (_g select 0) == 1 && { (((_g select 0) select 0) select 0) <= _t + 1 }, "==", true, "p1's machine removes the loose rope within 1 s"] call skd_fnc_expect;
    ["p1", { { if (_x isEqualTo "agh_gunhook_long") then { player removeMagazine _x } } forEach (magazines player); true }] call skd_fnc_on;
    private _in = call (_m17 get "load");
    [_in, "==", ["agh_gunhook_short"], "p1 loads the short hook into the gun"] call skd_fnc_expect;
    private _shot = [_at vectorAdd [0, -100, 101.5], 4] call (_m17 get "fire");
    [((_shot select 0) select [3, 2]), "==", ["agh_gunhook_short", "agh_gun"], "the short hook leaves the gun again"] call skd_fnc_expect;
}, [missionNamespace getVariable ["acc_m17_h_short", objNull]]] call skd_fnc_step;

["p1 takes the long hook up, no throwable, and loads and fires it", {
    params ["_h"];
    private _m17 = call skd_lib_acceptance_m17;
    private _at = getPosASL _h;
    [_at vectorAdd [0, 0.8, 0], 180] call (_m17 get "standAt");
    ["p1", { player action ["TakeMagazine", _this select 0, "agh_gunhook_long"]; true }, [_h]] call skd_fnc_on;
    ["p1", { "agh_gunhook_long" in magazines player }, "p1 carries the long hook it fired", 5] call skd_fnc_waitUntil;
    private _r = ["p1", { [magazines player, currentThrowable player, handgunMagazine player] }] call skd_fnc_on;
    ["taken: [magazines, currentThrowable, the gun's magazine]", _r] call skd_fnc_evidence;
    [(_r select 0) select { _x in ["agh_hook_short", "agh_hook_long", "agh_gunhook_short", "agh_gunhook_long"] }, "==", ["agh_gunhook_long"], "p1 carries the long gun hook it fired, and no thrown hook"] call skd_fnc_expect;
    [(_r select 1) param [0, ""], "!=", "agh_gunhook_long", "the long gun hook is not p1's throwable"] call skd_fnc_expect;
    private _in = ["agh_gunhook_long"] call (_m17 get "drag");
    [_in, "==", ["agh_gunhook_long"], "dragged onto the gun, the picked-up long gun hook loads"] call skd_fnc_expect;
    private _shot = [_at vectorAdd [0, -100, 101.5], 4] call (_m17 get "fire");
    [((_shot select 0) select [3, 2]), "==", ["agh_gunhook_long", "agh_gun"], "the long gun hook leaves the gun again"] call skd_fnc_expect;
}, [missionNamespace getVariable ["acc_m17_h_long", objNull]]] call skd_fnc_step;
