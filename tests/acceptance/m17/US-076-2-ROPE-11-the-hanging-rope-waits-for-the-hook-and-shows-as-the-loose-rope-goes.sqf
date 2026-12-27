// @check US-076-2 The rope of a hook that caught waits out of sight for the hook in flight to come in, shows whole with the hook on its lip in the frame the loose rope goes, and shows at once when a player gets on it
// @tags acceptance acceptance-m17 US-076 ROPE-11 FB-01 ROPE-05 GUN-02 M06-015
// @setups sp-cba
// @timeout 240
//
// ROPE-11 (spec/04, section 1, "The loose rope as a check reads it"): "Once the hook has touched, the
// drawn hook flies on with its rope to where it touched, in at most 0.5 s after a miss or a catch,
// and only there does ... after a catch the hanging rope with the bare hook on the lip, show ... it
// shows in the frame the loose rope goes, within the second of FB-01, or at once when a player gets
// on it"; US-076 criterion 2, "I never see both, nor neither"; spec/07, section 6.4, agh_ropeDrawn,
// "nil while the rope of a hook that caught waits for the hook in flight to come in"; docs/thrown-
// hook.md, "The touch". On the "wall" scene p1's machine is read in every frame it draws (lib
// "catchWatch"):
// 1. A hook thrown at the lip and one fired below it catch. The rope is up and not drawn for some
//    frames, in which no piece of it and no hook on the lip shows; then it shows, all its pieces,
//    with the one hook on its lip, in the frame the loose rope goes: no frame has both ropes and
//    none has neither. That is at most 0.5 s after the touch, with a drawn frame's 0.1 s.
// 2. p1 fires from the foot of the face, within reach of the rope, and asks for it in the first
//    frame p1's machine has it. The rope is drawn no later than the frame after the one that has p1
//    as its holder, and one rope and one hook show in every frame of that too.
// How far the hook flew in before the other showed is US-076-1-2's.

private _m17 = call skd_lib_acceptance_m17;
[["agh_hook_short"]] call (_m17 get "begin");
(call (_m17 get "wall")) params ["_top", "_fy", "_g"];

// Holds the frames of the catch _what, whose hook touched at tick _touch.
private _judge = {
    params ["_what", "_touch"];
    ["p1", { diag_tickTime > (_this select 0) + 2 }, "2 s pass after the touch", 10, [_touch]] call skd_fnc_waitUntil;
    private _pairs = ["p1", { call ((call skd_lib_acceptance_m17) get "catchRead") }] call skd_fnc_on;
    [format ["%1: the touch; the ropes and hooks p1 drew", _what], [_touch, _pairs]] call skd_fnc_evidence;
    private _r = createHashMapFromArray _pairs;
    [_r get "loose", "==", true, format ["%1 has its loose rope", _what]] call skd_fnc_expect;
    [_r get "shownAt", ">", 0, format ["the hanging rope of %1 shows", _what]] call skd_fnc_expect;
    [(_r get "shownAt") - _touch, "<=", 0.6, format ["the hanging rope of %1 shows within 0.5 s of the touch, and a frame", _what]] call skd_fnc_expect;
    [_r get "neither", "==", 0, format ["no frame of %1 has neither rope", _what]] call skd_fnc_expect;
    [_r get "both", "==", 0, format ["no frame of %1 has both ropes: the hanging one shows in the frame the loose one goes", _what]] call skd_fnc_expect;
    [_r get "not1", "==", 0, format ["every frame of %1 shows one hook", _what]] call skd_fnc_expect;
    [_r get "piecesWaiting", "==", 0, format ["no piece of the hanging rope of %1 shows while it waits", _what]] call skd_fnc_expect;
    [_r get "lipBefore", "==", 0, format ["no hook shows on the lip while the rope of %1 waits", _what]] call skd_fnc_expect;
    [_r get "hooksShown", "==", ["lip"], format ["the hanging rope of %1 shows with the hook on its lip", _what]] call skd_fnc_expect;
    _r
};

// Holds a rope nobody gets on: it waits for the hook, and shows whole.
private _whole = {
    params ["_what", "_r"];
    [_r get "waited", ">", 0, format ["the rope of %1 is up and not drawn while the hook flies in", _what]] call skd_fnc_expect;
    [(_r get "piecesShown") > 0 && { (_r get "piecesShown") == (_r get "piecesEnd") }, "==", true, format ["the hanging rope of %1 shows whole: %2 pieces, %3 at the end", _what, _r get "piecesShown", _r get "piecesEnd"]] call skd_fnc_expect;
};

["a thrown hook catches", {
    params ["_top", "_fy", "_judge", "_whole"];
    private _block = (["p1", [100, _fy, _top - 0.1], 180, 6, 1] call ((call skd_lib_acceptance_m01) get "stand")) select 1;
    ["p1", { _this call ((call skd_lib_acceptance_m17) get "catchWatch") }, [[100, _fy, _top], 20]] call skd_fnc_on;
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = ["p1", "agh_hook_short", [100, _fy, _top - 0.1]] call ((call skd_lib_acceptance_m01) get "throw");
    private _dec = [_seen] call ((call skd_lib_acceptance_m01) get "decided");
    [_dec select 2, "==", "catch", "the thrown hook catches (the check's staging)"] call skd_fnc_expect;
    private _r = ["the thrown hook", (_shot select 1) select 0] call _judge;
    ["the thrown hook", _r] call _whole;
    if (!isNull _block) then { deleteVehicle _block };
    call ((call skd_lib_acceptance_m00) get "takeDown");
}, [_top, _fy, _judge, _whole]] call skd_fnc_step;

["a fired hook catches", {
    params ["_top", "_fy", "_judge", "_whole"];
    private _m17 = call skd_lib_acceptance_m17;
    ["p1", { player addMagazine "agh_gunhook_short"; true }] call skd_fnc_on;
    [[100, _fy - 10, getTerrainHeightASL [100, _fy - 10]], 0] call (_m17 get "standAt");
    call (_m17 get "load");
    ["p1", { _this call ((call skd_lib_acceptance_m17) get "catchWatch") }, [[100, _fy, _top], 20]] call skd_fnc_on;
    ([_top, _fy] call (_m17 get "catch")) params ["_a", "_shot"];
    private _r = ["the fired hook", (_shot select 1) select 0] call _judge;
    ["the fired hook", _r] call _whole;
    call ((call skd_lib_acceptance_m00) get "takeDown");
}, [_top, _fy, _judge, _whole]] call skd_fnc_step;

["a player gets on as the rope goes up", {
    params ["_top", "_fy", "_judge"];
    private _m17 = call skd_lib_acceptance_m17;
    ["p1", { player addMagazine "agh_gunhook_short"; true }] call skd_fnc_on;
    // Turned from the wall, as the hook flies a frame the way the gun points before the check aims it.
    [[100, _fy - 2, getTerrainHeightASL [100, _fy - 2]], 180] call (_m17 get "standAt");
    call (_m17 get "load");
    ["p1", { _this call ((call skd_lib_acceptance_m17) get "catchWatch") }, [[100, _fy, _top], 20, true]] call skd_fnc_on;
    ([_top, _fy] call (_m17 get "catch")) params ["_a", "_shot"];
    ["p1", { (player getVariable ["agh_onRope", objNull]) isEqualTo (_this select 0) }, "p1 gets on the rope that went up", 5, [_a]] call skd_fnc_waitUntil;
    private _r = ["the hook whose rope p1 gets on", (_shot select 1) select 0] call _judge;
    ["[p1 the holder, the rope drawn], s after the touch", [(_r get "holdAt") - ((_shot select 1) select 0), (_r get "shownAt") - ((_shot select 1) select 0)]] call skd_fnc_evidence;
    [_r get "holdAt", ">", 0, "p1's machine has p1 as the rope's holder"] call skd_fnc_expect;
    [_r get "heldUndrawn", "<=", 1, "the rope is drawn no later than the frame after it has p1 as its holder"] call skd_fnc_expect;
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    call ((call skd_lib_acceptance_m00) get "takeDown");
}, [_top, _fy, _judge]] call skd_fnc_step;
