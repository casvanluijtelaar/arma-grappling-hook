// @check US-001-2 The rope runs from the lip toward the thrower, its spare length on the ground toward them in the same place for every player, and is not attached to them
// @tags acceptance acceptance-m01 US-001 ROPE-01 THR-02 M06-002
// @setups sp-cba sp-cba-ace dedicated-two-cba dedicated-two-cba-ace
// @timeout 90
//
// US-001 criterion 2 and ROPE-01 for a thrown hook. p1 throws the short hook onto the top of a
// container 2.6 m high from 6 m south of it ("catchAt"), so 12 m of the 15 m rope is spare.
// The rope faces out over the drop toward where p1 threw from (agh_facing); every machine with a
// player draws it hanging from the lip down the face with the spare length as a coil on the
// ground out from the face, toward p1 ("hangs"), and within 1 m of the server's rope, the pose
// of agh_fnc_ropePose on the server (MP-01's bar, spec/07-tech-stack.md, 6.5); in
// dedicated-two-* p2 watches. It is not attached to p1: nothing is attached to p1, p1 is on no
// rope, and when p1 walks off 15 m the rope stays where it lay on every machine.

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;
private _players = call (_acc get "players");

private _r = ["agh_hook_short"] call (_acc get "catchAt");
_r params ["_anchor", "_shot", "_lip", "_obj", "_dec"];
["the throw", [_shot, _lip, _dec]] call skd_fnc_evidence;
[_dec select 2, "==", "catch", "the hook catches on the container's lip"] call skd_fnc_expect;

["the rope faces out over the drop toward where p1 threw from", {
    params ["_anchor", "_shot"];
    private _origin = (_shot select 0) select 1;
    private _st = ["server", { [getPosASL (_this select 0), (_this select 0) getVariable ["agh_facing", -1], (_this select 0) getVariable ["agh_source", ""]] }, [_anchor]] call skd_fnc_on;
    _st params ["_apos", "_facing", "_source"];
    private _toward = ((_origin select 0) - (_apos select 0)) atan2 ((_origin select 1) - (_apos select 1));
    private _off = abs (((_facing - _toward) + 540) mod 360 - 180);
    ["anchor, facing, source, bearing to the throw's origin", [_apos, _facing, _source, _toward]] call skd_fnc_evidence;
    [_source, "==", "thrown", "the rope's source is thrown"] call skd_fnc_expect;
    [_off, "<", 45, "the rope faces toward where p1 threw from, within 45 degrees"] call skd_fnc_expect;
}, [_anchor, _shot]] call skd_fnc_step;

["every player draws the rope from the lip down the face, its coil on the ground toward p1", {
    params ["_anchor", "_lip", "_players"];
    [_players, { [_this select 0, _this select 1] call ((call skd_lib_acceptance_m01) get "hangs") }, "==", [], "the rope hangs from the lip, its spare length coiled on the ground out from the face (ROPE-01)", 5, [_anchor, _lip]] call skd_fnc_expectEach;
}, [_anchor, _lip, _players]] call skd_fnc_step;

["every player draws the rope where the server's rope is, within 1 m", {
    params ["_anchor", "_players"];
    private _pose = ["server", { [_this select 0] call agh_fnc_ropePose }, [_anchor]] call skd_fnc_on;
    {
        private _apart = [_x, { [_this select 0, _this select 1] call ((call skd_lib_acceptance_m01) get "apart") }, [_anchor, _pose]] call skd_fnc_on;
        [format ["%1: points drawn, points posed, farthest apart m", _x], _apart] call skd_fnc_evidence;
        [_apart select 2, "<", 1, format ["%1 draws the rope within 1 m of the server's rope", _x]] call skd_fnc_expect;
    } forEach _players;
}, [_anchor, _players]] call skd_fnc_step;

["the rope is not attached to p1, and stays when p1 walks off", {
    params ["_anchor", "_players"];
    ["p1", { [attachedObjects player, isNull (player getVariable ["agh_onRope", objNull]), player getVariable ["agh_climbState", "OFF"]] }, "==", [[], true, "OFF"], "nothing is attached to p1 and p1 is on no rope", 5] call skd_fnc_expectOn;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "==", true, "the rope has no holder", 5, [_anchor]] call skd_fnc_expectOn;
    private _before = _players apply { [_x, { +((_this select 0) getVariable ["agh_ropeDrawn", []]) }, [_anchor]] call skd_fnc_on };
    private _acc = call skd_lib_acceptance_m01;
    ["p1", [(_acc get "X") + 15, (_acc get "Y") - 15, getTerrainHeightASL [(_acc get "X") + 15, (_acc get "Y") - 15]], 0] call skd_fnc_place;
    ["p1", { player distance2D (_this select 0) > 14 }, "p1 has walked off", 5, [_anchor]] call skd_fnc_waitUntil;
    {
        private _was = _before select _forEachIndex;
        private _apart = [_x, { [_this select 0, _this select 1] call ((call skd_lib_acceptance_m01) get "apart") }, [_anchor, _was]] call skd_fnc_on;
        [_apart select 2, "<", 0.05, format ["%1 draws the rope where it lay before p1 walked off", _x]] call skd_fnc_expect;
    } forEach _players;
}, [_anchor, _players]] call skd_fnc_step;
