// @check US-076-4 Another player sees a thrown hook and a gun's hook fly with one game rope behind each and lie where they lie for the thrower, each rope tied to its hook
// @tags acceptance acceptance-m17 US-076 ROPE-11 THR-03 GUN-04 M06-001
// @setups dedicated-two-cba
// @timeout 300
//
// US-076 criterion 4 for a second player (DEF-07; plan/milestones/m17.md, "What only more
// machines show"), ROPE-11 with its bars (spec/04, section 1, "The loose rope as a check reads it":
// "made once, by the machine where the thrower is local, and on every machine through the engine
// ... in flight the bare hook each machine draws is within 0.3 m of where that machine draws the
// rope to start, in every frame it draws the rope"). p2 stands 20 m off and watches, in every frame it draws (lib "looseWatch"):
// 1. p1 throws the short hook at open ground, the flat range of a throw at 45 degrees away
//    (as US-076-1-6), and it misses. p2 draws it in flight as the bare hook, with the game's rope
//    behind it in every frame it draws the hook, the bare hook within 0.3 m of where p2 draws the
//    rope to start, one rope there and never a copy, as long as the short rope.
// 2. The hook lies: the server, p1 and p2 each have it where the server has it, within 0.3 m,
//    holding the short hook, laid, with its one game rope tied to it (lib "expectLying").
// 3. p1 fires the gun's short hook at the "wall" scene's face 4 m above the ground, where there is
//    no edge, and it misses (as US-017-1-3); p2 sees its flight and every machine its lie the same
//    way.
// The flights are held last, so that both lies are held whatever a flight shows. "In flight" is
// each frame p2 draws the bare hook more than 0.01 m from where it drew it the frame before. A bare
// hook p2 has but hides is not drawn: p2 shows it from the first frame it draws the rope there
// and hides it until then (docs/thrown-hook.md, "The loose rope"); the frames it hides it are kept.
// How the loose rope flies and lies is each machine's own physics; no bar holds it (criterion 4).

private _m17 = call skd_lib_acceptance_m17;
[["agh_gunhook_short"]] call (_m17 get "begin");
["p2", [120, 95], 230] call (_m17 get "putAt");
acc_def07_flights = [];
[{ acc_def07_flights = nil }, [], "server"] call skd_fnc_cleanup;
[{ if (!isNil "acc_m17_lwEh") then { removeMissionEventHandler ["Draw3D", acc_m17_lwEh]; acc_m17_lwEh = nil } }, [], "p2"] call skd_fnc_cleanup;

// Holds p2's frames of a hook in flight, read by lib "looseRead" as _pairs.
private _flightSeen = {
    params ["_what", "_len", "_pairs"];
    private _f = createHashMapFromArray _pairs;
    [_f get "fly", ">", 0, format ["p2 draws %1 in flight as the bare hook", _what]] call skd_fnc_expect;
    [_f get "withRope", "==", _f get "fly", format ["p2 has the game's rope in every frame it draws %1 in flight", _what]] call skd_fnc_expect;
    [_f get "most", "<=", 1, "p2 has no end object with more than one rope"] call skd_fnc_expect;
    [((_f get "near") param [1, 0]) <= 1, "==", true, format ["p2 has at most one rope at %1 in flight, never a copy", _what]] call skd_fnc_expect;
    [(_f get "lengths") isNotEqualTo [] && { ((_f get "lengths") findIf { abs (_x - _len) > 0.05 * _len }) < 0 }, "==", true, format ["p2's rope at %1 is as long as the short rope, %2 m", _what, _len]] call skd_fnc_expect;
    [_f get "worst", "<=", 0.3, format ["p2 draws %1 within 0.3 m of where it draws its rope to start, in every frame of its flight", _what]] call skd_fnc_expect;
};

["a thrown hook that misses on open ground, as p2 sees it", {
    private _m17 = call skd_lib_acceptance_m17;
    private _here = [100, 90, getTerrainHeightASL [100, 90]];
    [_here, 180] call (_m17 get "standAt");
    private _reach = ["p1", { (agh_throwSpeed ^ 2) / 9.81 }] call skd_fnc_on;
    private _len = ["p1", { agh_ropeLengthShort }] call skd_fnc_on;
    private _target = [100, 90 - _reach, getTerrainHeightASL [100, 90 - _reach]];
    ["p2", { [30] call ((call skd_lib_acceptance_m17) get "looseWatch") }] call skd_fnc_on;
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = ["p1", "agh_hook_short", _target] call ((call skd_lib_acceptance_m01) get "throw");
    private _dec = [_seen] call ((call skd_lib_acceptance_m01) get "decided");
    ["the throw [fire, contact, aim]; the decision", [_shot, _dec]] call skd_fnc_evidence;
    [_dec select [1, 2], "==", ["agh_hook_short", "miss"], "the thrown short hook misses on open ground"] call skd_fnc_expect;
    private _h = [15, "agh_hook_short"] call (_m17 get "laid");
    ["the missed hook on the server [holder, position, cargo, origin, up]", _h] call skd_fnc_evidence;
    acc_def07_flights = [["the thrown hook", _len, ["p2", { call ((call skd_lib_acceptance_m17) get "looseRead") }] call skd_fnc_on]];
    [["server", "p1", "p2"], _h select 0, _h select 1, "agh_hook_short", _len, "the thrown hook that missed"] call (_m17 get "expectLying");
}] call skd_fnc_step;

["a gun's hook that misses at a face with no edge, as p2 sees it", {
    private _m17 = call skd_lib_acceptance_m17;
    (call (_m17 get "wall")) params ["_top", "_fy", "_g"];
    ["p1", { player addMagazine "agh_gunhook_short"; true }] call skd_fnc_on;
    [[100, _fy - 10, getTerrainHeightASL [100, _fy - 10]], 0] call (_m17 get "standAt");
    call (_m17 get "load");
    ["p2", [115, _fy - 15], 315] call (_m17 get "putAt");
    private _len = ["p1", { agh_ropeLengthShort }] call skd_fnc_on;
    ["p2", { [30] call ((call skd_lib_acceptance_m17) get "looseWatch") }] call skd_fnc_on;
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = [[100, _fy, _g + 4]] call (_m17 get "fire");
    private _dec = [_seen] call ((call skd_lib_acceptance_m01) get "decided");
    ["the shot [fire, contact, aim]; the decision", [_shot, _dec]] call skd_fnc_evidence;
    [_dec select [1, 2], "==", ["agh_gunhook_short", "miss"], "the gun's short hook misses at the face"] call skd_fnc_expect;
    private _h = [15, "agh_gunhook_short"] call (_m17 get "laid");
    ["the missed hook on the server [holder, position, cargo, origin, up]", _h] call skd_fnc_evidence;
    acc_def07_flights pushBack ["the gun's hook", _len, ["p2", { call ((call skd_lib_acceptance_m17) get "looseRead") }] call skd_fnc_on];
    [["server", "p1", "p2"], _h select 0, _h select 1, "agh_gunhook_short", _len, "the gun's hook that missed"] call (_m17 get "expectLying");
}] call skd_fnc_step;

["p2 sees each hook fly with its rope", {
    params ["_flightSeen"];
    { [format ["p2's frames of %1 in flight, read", _x select 0], _x select 2] call skd_fnc_evidence } forEach acc_def07_flights;
    { _x call _flightSeen } forEach acc_def07_flights;
}, [_flightSeen]] call skd_fnc_step;
