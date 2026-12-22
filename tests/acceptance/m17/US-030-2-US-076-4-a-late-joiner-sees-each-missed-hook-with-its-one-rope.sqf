// @check US-030-2 A player who joins later has each missed hook, thrown and fired, where every other machine has it, with its one game rope tied to it
// @tags acceptance acceptance-m17 US-030 US-076 ROPE-11 PLAT-08 THR-03 GUN-04
// @setups dedicated-late-cba
// @timeout 300
//
// US-030 criterion 2 ("Missed hooks lie where they lie for others, each with its loose rope"),
// US-076 criterion 4 for "a player who joins later", PLAT-08 and ROPE-11 (spec/04, section 1,
// "The loose rope's physics": "the engine makes a rope on every machine, a player who joins later
// included"; "The loose rope as a check reads it"). DEF-07; plan/milestones/m17.md, "What only
// more machines show".
// 1. p1 throws the short hook at open ground, which misses and lies (as US-076-1-6), and fires
//    the gun's long hook at the "wall" scene's face 4 m above the ground, where there is no edge,
//    which misses and lies (as US-017-1-3).
// 2. p2 joins. Before it acts, p2 has each missed hook within 0.3 m of where the server has it,
//    holding the item that missed, laid, with its game rope tied to it at its eye, as long as the
//    item's rope, and one rope there, never a copy (lib "expectLying"); the server and p1 still
//    have them so. p2 reads the server's rope count.
// How each loose rope lies is each machine's own physics; no bar holds it.

private _m17 = call skd_lib_acceptance_m17;
[["agh_gunhook_long"]] call (_m17 get "begin");

private _hooks = [];

["a thrown hook misses on open ground and lies", {
    private _m17 = call skd_lib_acceptance_m17;
    [[100, 90, getTerrainHeightASL [100, 90]], 180] call (_m17 get "standAt");
    private _reach = ["p1", { (agh_throwSpeed ^ 2) / 9.81 }] call skd_fnc_on;
    private _target = [100, 90 - _reach, getTerrainHeightASL [100, 90 - _reach]];
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = ["p1", "agh_hook_short", _target] call ((call skd_lib_acceptance_m01) get "throw");
    private _dec = [_seen] call ((call skd_lib_acceptance_m01) get "decided");
    ["the throw [fire, contact, aim]; the decision", [_shot, _dec]] call skd_fnc_evidence;
    [_dec select [1, 2], "==", ["agh_hook_short", "miss"], "the thrown short hook misses on open ground"] call skd_fnc_expect;
    private _h = [15, "agh_hook_short"] call (_m17 get "laid");
    ["the thrown hook on the server [holder, position, cargo, origin, up]", _h] call skd_fnc_evidence;
    _h
}] call skd_fnc_step;
_hooks pushBack (["server", { private _h = (allMissionObjects "agh_hook_holder") select { "agh_hook_short" in magazineCargo _x }; [_h select 0, getPosASL (_h select 0)] }] call skd_fnc_on);

["a gun's hook misses at a face with no edge and lies", {
    private _m17 = call skd_lib_acceptance_m17;
    (call (_m17 get "wall")) params ["_top", "_fy", "_g"];
    ["p1", { if !("agh_gunhook_long" in magazines player) then { player addMagazine "agh_gunhook_long" }; true }] call skd_fnc_on;
    [[100, _fy - 10, getTerrainHeightASL [100, _fy - 10]], 0] call (_m17 get "standAt");
    call (_m17 get "load");
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = [[100, _fy, _g + 4]] call (_m17 get "fire");
    private _dec = [_seen] call ((call skd_lib_acceptance_m01) get "decided");
    ["the shot [fire, contact, aim]; the decision", [_shot, _dec]] call skd_fnc_evidence;
    [_dec select [1, 2], "==", ["agh_gunhook_long", "miss"], "the gun's long hook misses at the face"] call skd_fnc_expect;
    private _h = [15, "agh_gunhook_long"] call (_m17 get "laid");
    ["the gun's hook on the server [holder, position, cargo, origin, up]", _h] call skd_fnc_evidence;
}] call skd_fnc_step;
_hooks pushBack (["server", { private _h = (allMissionObjects "agh_hook_holder") select { "agh_gunhook_long" in magazineCargo _x }; [_h select 0, getPosASL (_h select 0)] }] call skd_fnc_on);

["p2 joins and has each missed hook where the others have it, with its one rope", {
    params ["_hooks"];
    private _m17 = call skd_lib_acceptance_m17;
    ["the missed hooks on the server [holder, position]", _hooks] call skd_fnc_evidence;
    ["p2"] call skd_fnc_join;
    private _lens = ["server", { [agh_ropeLengthShort, agh_ropeLengthLong] }] call skd_fnc_on;
    (_hooks select 0) params ["_h1", "_at1"];
    (_hooks select 1) params ["_h2", "_at2"];
    // Each machine still has them as before the join, the server's place now the place to match.
    _at1 = ["server", { getPosASL (_this select 0) }, [_h1]] call skd_fnc_on;
    _at2 = ["server", { getPosASL (_this select 0) }, [_h2]] call skd_fnc_on;
    [["p2", "server", "p1"], _h1, _at1, "agh_hook_short", _lens select 0, "the thrown hook that missed", 30] call (_m17 get "expectLying");
    [["p2", "server", "p1"], _h2, _at2, "agh_gunhook_long", _lens select 1, "the gun's hook that missed", 30] call (_m17 get "expectLying");
    private _count = ["server", { agh_ropeCount }] call skd_fnc_on;
    ["p2", { agh_ropeCount }, "==", _count, "p2 reads the server's rope count", 10] call skd_fnc_expectOn;
}, [_hooks]] call skd_fnc_step;
