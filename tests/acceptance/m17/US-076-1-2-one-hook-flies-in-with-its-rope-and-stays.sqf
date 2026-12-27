// @check US-076-1-2 In every frame of a throw and a gun shot, caught and missed, the player sees one hook, joined to where its rope is drawn to start, that flies in to where it touched and stays, and never two hooks, none, or one that jumps
// @tags acceptance acceptance-m17 US-076 ROPE-11 ROPE-05 THR-03 GUN-02 M06-015
// @setups sp-cba
// @timeout 300
//
// US-076 criteria 1 ("joined to it in every frame I see") and 2 ("I see one hook fly in and stay,
// none that jumps"), ROPE-11 (spec/04, section 1, "The loose rope as a check reads it": "Once the
// hook has touched, the drawn hook flies on with its rope to where it touched, in at most 0.5 s
// after a miss or a catch, and only there does the missed hook, or after a catch the hanging rope with
// the bare hook on the lip, show: a player sees one hook in every frame, never two, and never one that
// jumps ahead of its rope"). On the "wall" scene, four hooks one after the other, the rope or the hook of each gone
// before the next: a throw at the face where there is no edge and a gun shot there, which miss, a
// throw at the lip and a gun shot below it, which catch. p1's machine is read in every
// frame it draws from the frame the hook leaves until 6 s later (lib "oneWatch"). In each:
// 1. Every frame from the first with a hook shows exactly one, of the hook in flight, the bare hook
//    on a lip and the missed hook.
// 2. The hook in flight is within 0.3 m of where the rope is drawn to start in every frame that
//    draws the rope, the frames after the touch among them, and no other hook shows before the
//    touch.
// 3. The hook in flight goes on after the touch to within 0.5 m of where it touched (the end it is
//    tied to is held 0.3 m behind the hook, docs/thrown-hook.md, "In flight"), but for what it flies
//    until the next drawn frame, which on a machine that draws none for 80 ms is 2.5 m; and only
//    then does the other show, the missed hook or the hook on the lip, within 0.5 s of the touch, with a
//    drawn frame's 0.1 s. It never flies back further
//    than the 0.5 m its coming in is read to, or than it flew in the frame before, which for the
//    gun's hook is 0.51 m at 60 frames a second.
//    How near each came is held last, so that a hook cut short hides nothing else.
// 4. What shows next is the missed hook after a miss and the hook on the lip after a catch, and it
//    is still the one hook at the end.

private _m17 = call skd_lib_acceptance_m17;
[[]] call (_m17 get "begin");
(call (_m17 get "wall")) params ["_top", "_fy", "_g"];

acc_m17_shorts = [];
[{ acc_m17_shorts = nil }, [], "server"] call skd_fnc_cleanup;

private _judge = {
    params ["_what", "_kind", "_late", "_shot"];
    ["p1", { isNil "acc_m17_oneEh" }, "the frames of the hook are over", 15] call skd_fnc_waitUntil;
    private _pairs = ["p1", { call ((call skd_lib_acceptance_m17) get "oneRead") }] call skd_fnc_on;
    [format ["%1: the shot; the hooks shown", _what], [_shot, _pairs]] call skd_fnc_evidence;
    private _r = createHashMapFromArray _pairs;
    [_r get "rows", ">", 0, format ["p1 sees %1", _what]] call skd_fnc_expect;
    [_r get "not1", "==", [], format ["every frame of %1 shows one hook", _what]] call skd_fnc_expect;
    [_r get "kinds", "==", ["fly", _kind], format ["%1 is seen in flight and then as it stays", _what]] call skd_fnc_expect;
    [_r get "early", "==", 0, format ["nothing but the hook in flight shows before the touch (%1)", _what]] call skd_fnc_expect;
    [_r get "apart", "<=", 0.3, format ["%1 in flight is within 0.3 m of where its rope is drawn to start in every frame", _what]] call skd_fnc_expect;
    [_r get "back", "<=", 0.5 max ((_r get "step") + 0.05), format ["%1 never flies back, by more than 0.5 m or the frame of flight before", _what]] call skd_fnc_expect;
    [_r get "drawnAfter", "<=", 0.2, format ["the rope of %1 is drawn within 0.2 s of its first frame", _what]] call skd_fnc_expect;
    acc_m17_shorts pushBack [_what, _r get "short", (_r get "flyLast") select 2, _r get "gap", (_r get "flyLast") select 0];
    [(_r get "next") param [0, 1e9], "<=", _late, format ["%1 is in and the hook that stays shows within %2 s of the touch", _what, _late]] call skd_fnc_expect;
};

["a thrown hook that misses", {
    params ["_fy", "_g", "_judge"];
    private _m17 = call skd_lib_acceptance_m17;
    [[100, _fy - 6, getTerrainHeightASL [100, _fy - 6]], 0] call (_m17 get "standAt");
    ["p1", { [6] call ((call skd_lib_acceptance_m17) get "oneWatch") }] call skd_fnc_on;
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = ["p1", "agh_hook_short", [100, _fy, _g + 3]] call ((call skd_lib_acceptance_m01) get "throw");
    private _dec = [_seen] call ((call skd_lib_acceptance_m01) get "decided");
    [_dec select 2, "==", "miss", "the thrown hook misses (the check's staging)"] call skd_fnc_expect;
    ["the thrown hook that misses", "missed", 0.6, _shot] call _judge;
    ["server", { { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder"); true }] call skd_fnc_on;
    ["p1", { (allMissionObjects "agh_hook_holder") isEqualTo [] }, "the missed hook is gone", 10] call skd_fnc_waitUntil;
}, [_fy, _g, _judge]] call skd_fnc_step;

["a fired hook that misses", {
    params ["_fy", "_g", "_judge"];
    private _m17 = call skd_lib_acceptance_m17;
    ["p1", { player addMagazine "agh_gunhook_short"; true }] call skd_fnc_on;
    [[100, _fy - 10, getTerrainHeightASL [100, _fy - 10]], 0] call (_m17 get "standAt");
    call (_m17 get "load");
    ["p1", { [6] call ((call skd_lib_acceptance_m17) get "oneWatch") }] call skd_fnc_on;
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = [[100, _fy, _g + 4]] call (_m17 get "fire");
    private _dec = [_seen] call ((call skd_lib_acceptance_m01) get "decided");
    [_dec select 2, "==", "miss", "the gun's hook misses (the check's staging)"] call skd_fnc_expect;
    ["the fired hook that misses", "missed", 0.6, _shot] call _judge;
    ["server", { { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder"); true }] call skd_fnc_on;
    ["p1", { (allMissionObjects "agh_hook_holder") isEqualTo [] }, "the missed hook is gone", 10] call skd_fnc_waitUntil;
}, [_fy, _g, _judge]] call skd_fnc_step;

["a thrown hook that catches", {
    params ["_top", "_fy", "_judge"];
    private _block = (["p1", [100, _fy, _top - 0.1], 180, 6, 1] call ((call skd_lib_acceptance_m01) get "stand")) select 1;
    ["p1", { [6] call ((call skd_lib_acceptance_m17) get "oneWatch") }] call skd_fnc_on;
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = ["p1", "agh_hook_short", [100, _fy, _top - 0.1]] call ((call skd_lib_acceptance_m01) get "throw");
    private _dec = [_seen] call ((call skd_lib_acceptance_m01) get "decided");
    [_dec select 2, "==", "catch", "the thrown hook catches (the check's staging)"] call skd_fnc_expect;
    ["the thrown hook that catches", "lip", 0.6, _shot] call _judge;
    if (!isNull _block) then { deleteVehicle _block };
    call ((call skd_lib_acceptance_m00) get "takeDown");
}, [_top, _fy, _judge]] call skd_fnc_step;

["a fired hook that catches", {
    params ["_top", "_fy", "_judge"];
    private _m17 = call skd_lib_acceptance_m17;
    ["p1", { player addMagazine "agh_gunhook_short"; true }] call skd_fnc_on;
    [[100, _fy - 10, getTerrainHeightASL [100, _fy - 10]], 0] call (_m17 get "standAt");
    call (_m17 get "load");
    ["p1", { [6] call ((call skd_lib_acceptance_m17) get "oneWatch") }] call skd_fnc_on;
    ([_top, _fy] call (_m17 get "catch")) params ["_a", "_shot"];
    ["the fired hook that catches", "lip", 0.6, _shot] call _judge;
    call ((call skd_lib_acceptance_m00) get "takeDown");
}, [_top, _fy, _judge]] call skd_fnc_step;

["each hook flies in to where it touched before the hook that stays shows", {
    ["[the hook, m short of the touch beyond a frame's flight, m from the touch where last shown in flight, m from there to the hook that stays, s after the touch]", acc_m17_shorts] call skd_fnc_evidence;
    { [_x select 1, "<=", 0.5, format ["%1 flies in to where it touched before the other hook shows", _x select 0]] call skd_fnc_expect } forEach acc_m17_shorts;
}] call skd_fnc_step;
