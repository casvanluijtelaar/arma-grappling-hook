// @check US-076-2 When a thrown or fired hook catches, the rope that hangs from the edge takes the loose rope's place within one second of the touch, and the two are never both drawn nor both missing for more than 0.1 s
// @tags acceptance acceptance-m17 US-076 ROPE-11 THR-03 GUN-01 GUN-02 M17-012
// @setups sp-cba
// @timeout 240
//
// US-076 criteria 1 (for a thrown hook) and 2, ROPE-11's "it and the rope that takes its place
// are never both there, nor both gone, for more than 0.1 s" (spec/04, section 1, "The loose rope
// as a check reads it"). On the "wall" scene:
// 1. p1 throws the short hook from 6 m out and 1 m below the lip, standing on a sunk VR block
//    (M01's "stand"), at 0.1 m below the lip (the M01 way): from the throw on, the loose rope,
//    the game's rope object on the hook in flight (agh_looseRope), is there within 0.1 s; on the
//    catch, the rope p1's machine draws for the anchor (agh_ropeDrawn) is there within 1 s of the
//    touch, and every frame from the first loose rope until 2 s after the touch has exactly one
//    of the two, but for stretches of at most 0.1 s (lib "swapWatch").
// 2. The same for the short gun hook fired at the face 0.3 m below the lip from 10 m, whose
//    catch is placed by the same code (GUN-02).

private _m17 = call skd_lib_acceptance_m17;
[["agh_hook_short"]] call (_m17 get "begin");
(call (_m17 get "wall")) params ["_top", "_fy", "_g"];

private _judge = {
    params ["_r", "_label"];
    [(_r select 0) >= 0 && { (_r select 0) <= 0.1 }, "==", true, format ["the loose rope is there within 0.1 s of the hook leaving (%1): %2 s", _label, _r select 0]] call skd_fnc_expect;
    [(_r select 1) >= 0 && { (_r select 1) <= 1 }, "==", true, format ["the hanging rope is drawn within 1 s of the touch (%1)", _label]] call skd_fnc_expect;
    [_r select 2, "<=", 0.1, format ["the loose and the hanging rope are never both drawn for more than 0.1 s (%1)", _label]] call skd_fnc_expect;
    [_r select 3, "<=", 0.1, format ["the loose and the hanging rope are never both missing for more than 0.1 s (%1)", _label]] call skd_fnc_expect;
};

["a thrown hook catches", {
    params ["_top", "_fy", "_judge"];
    // A thrown hook rises no higher than its reach allows: p1 stands, as M01's checks do, 6 m out and 1 m below the lip, on a VR block sunk so its top is there (M01's "stand").
    private _block = (["p1", [100, _fy, _top - 0.1], 180, 6, 1] call ((call skd_lib_acceptance_m01) get "stand")) select 1;
    ["p1", { call ((call skd_lib_acceptance_m17) get "swapWatch") }] call skd_fnc_on;
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = ["p1", "agh_hook_short", [100, _fy, _top - 0.1]] call ((call skd_lib_acceptance_m01) get "throw");
    private _dec = [_seen] call ((call skd_lib_acceptance_m01) get "decided");
    ["the throw [fire, contact, aim]; the decision", [_shot, _dec]] call skd_fnc_evidence;
    [_dec select 2, "==", "catch", "the thrown hook catches (the check's staging)"] call skd_fnc_expect;
    ["p1", { diag_tickTime > (_this select 0) + 2 }, "2 s pass after the touch", 10, [(_shot select 1) select 0]] call skd_fnc_waitUntil;
    private _r = ["p1", { _this call ((call skd_lib_acceptance_m17) get "swapRead") }, [(_shot select 0) select 0, (_shot select 1) select 0]] call skd_fnc_on;
    ["thrown: the shot; [first loose s, first hanging s after the touch, both s, neither s, frames]", [_shot, _r]] call skd_fnc_evidence;
    ["thrown: frames around the touch [s after the touch, loose pieces, drawn points]", ["p1", { (acc_m17_swap select { abs ((_x select 0) - (_this select 0)) < 0.5 }) apply { [(_x select 0) - (_this select 0), _x select 1, _x select 2] } }, [(_shot select 1) select 0]] call skd_fnc_on] call skd_fnc_evidence;
    [_r, "thrown"] call _judge;
    if (!isNull _block) then { deleteVehicle _block };
    call ((call skd_lib_acceptance_m00) get "takeDown");
}, [_top, _fy, _judge]] call skd_fnc_step;

["a fired hook catches", {
    params ["_top", "_fy", "_judge"];
    private _m17 = call skd_lib_acceptance_m17;
    ["p1", { player addMagazine "agh_gunhook_short"; true }] call skd_fnc_on;
    [[100, _fy - 10, getTerrainHeightASL [100, _fy - 10]], 0] call (_m17 get "standAt");
    call (_m17 get "load");
    ["p1", { call ((call skd_lib_acceptance_m17) get "swapWatch") }] call skd_fnc_on;
    ([_top, _fy] call (_m17 get "catch")) params ["_a", "_shot"];
    ["p1", { diag_tickTime > (_this select 0) + 2 }, "2 s pass after the touch", 10, [(_shot select 1) param [0, (_shot select 0) select 0]]] call skd_fnc_waitUntil;
    private _r = ["p1", { _this call ((call skd_lib_acceptance_m17) get "swapRead") }, [(_shot select 0) select 0, (_shot select 1) param [0, (_shot select 0) select 0]]] call skd_fnc_on;
    ["fired: the shot; [first loose s, first hanging s after the touch, both s, neither s, frames]", [_shot, _r]] call skd_fnc_evidence;
    [_r, "fired"] call _judge;
}, [_top, _fy, _judge]] call skd_fnc_step;
