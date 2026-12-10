// @check ROPE-07 A rope whose anchor is deleted from a player's machine, or destroyed, is taken down as broken just as one deleted on the server
// @tags acceptance acceptance-m03 ROPE-07 US-050 M03-001
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 300
//
// ROPE-07 for the other ways docs/multiplayer.md names: the anchor deleted "from any machine" and
// "destroyed". Two rounds, each with a fresh rope and p1 holding it 3 m up at rest, held as
// US-050 holds the server's delete (the helper "broken" of tests/_lib/acceptance_m03.sqf):
// 1. a script on p1's machine deletes the anchor (on a dedicated server a remote object to it);
// 2. the server sets the anchor's damage to 1. Where the engine does not destroy the anchor, the
//    rope must then stay exactly as it was, since nothing broke it (ROPE-06); that is evidence.

private _m3 = call skd_lib_acceptance_m03;
private _m0 = call skd_lib_acceptance_m00;
(call (_m3 get "rope")) params ["_top", "_anchor"];

{
    private _how = _x;
    [format ["the anchor is broken: %1", _how], {
        params ["_how", "_top", "_m3", "_m0"];
        private _anchor = if (count (["server", { allMissionObjects "agh_anchor" }] call skd_fnc_on) == 1) then {
            ["server", { allMissionObjects "agh_anchor" select 0 }] call skd_fnc_on
        } else { [_top] call (_m0 get "putUp") };
        [] call (_m3 get "getOnFoot");
        ["held at", [3] call (_m0 get "climbTo")] call skd_fnc_evidence;
        ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
        ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
        private _broke = [_anchor, ["client", "destroyed"] select (_how isEqualTo "destroyed")] call (_m3 get "broken");
        [format ["%1: the rope broke", _how], _broke] call skd_fnc_evidence;
        if (_how isEqualTo "deleted on p1's machine") then { [_broke, "==", true, "deleting the anchor from p1's machine breaks the rope"] call skd_fnc_expect };
        if (!_broke) then {
            ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
            ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
            call (_m0 get "takeDown");
        };
    }, [_how, _top, _m3, _m0]] call skd_fnc_step;
} forEach ["deleted on p1's machine", "destroyed"];
