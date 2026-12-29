// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_ropeDraw, on a machine with a player: draws the rope where agh_fnc_ropePose puts it, as local
// objects of the mod's rope pieces, which look as the game's own rope does (agh_fnc_ropePieces; ROPE-01, ROPE-05, C4), its
// coil in ready-made pieces, and the bare hook. The whole rope is laid once, as simple objects that are never moved
// (PERF-01, PERF-02, PERF-05). While it is held, those of the part its holder is on are hidden and objects made to move
// stand in for them, drawn again once the hip has moved 2 cm: in any frame within AGH_ROPE_NEAR of the player's view, where
// a rope beside the hip of a swinging climber would show, and at most 20 times a second further off. Keeps the points it
// drew the rope through in the anchor's local variable agh_ropeDrawn.
#include "..\script_component.hpp"

params ["_anchor"];
if (!hasInterface || {isNull _anchor} || {_anchor getVariable ["agh_rope_removed", false]}) exitWith {};

private _key = netId _anchor;
if !(_key in agh_rope_drawn) then {
    ([_anchor] call agh_fnc_layPose) params ["_pts", "_coil", "_hookAt", "", "_line", "_coilAt"];
    private _straights = [_line] call agh_fnc_ropePieces;
    // The coil: its ready-made pieces, all from the rope's end, and what is left of it in short ones.
    private _made = floor (count _coil / AGH_ROPE_COIL) min AGH_ROPE_COILS;
    private _rest = ([_line select -1] + _coil) select [_made * AGH_ROPE_COIL];
    private _objs = [];
    // How many pieces lie before each point of the line.
    private _starts = [0];
    {
        _x params ["_way", "_pieces"];
        {
            _x params ["_piece", "_from"];
            private _o = [_piece] call agh_fnc_ropeObject;
            _o setVectorDirAndUp ([_o, _way] call agh_fnc_pieceTurn);
            _o setPosWorld _from;
            _objs pushBack _o;
        } forEach _pieces;
        _starts pushBack count _objs;
    } forEach (_straights + ([_rest] call agh_fnc_ropePieces));
    for "_i" from 0 to (_made - 1) do {
        private _o = [AGH_ROPE_STRAIGHTS + _i] call agh_fnc_ropeObject;
        _o setVectorDirAndUp _coilAt;
        _o setPosWorld (_line select -1);
        _objs pushBack _o;
    };
    _hookAt params ["_pos", "_dir", "_up"];
    private _hook = createSimpleObject [AGH_BARE_HOOK_DRAWN, _pos, true];
    _hook setVectorDirAndUp [_dir, _up];
    _hook setPosASL _pos;
    agh_rope_drawn set [_key, createHashMapFromArray [
        ["anchor", _anchor], ["laid", _objs], ["starts", _starts], ["hook", _hook], ["moving", []], ["kinds", []], ["part", -1], ["hip", []], ["at", -1]
    ]];
    _anchor setVariable ["agh_ropeDrawn", _pts + _coil];
};
private _entry = agh_rope_drawn get _key;
private _hip = [_anchor] call agh_fnc_ropeHands;
private _part = if (_hip isEqualTo []) then { -1 } else { _anchor getVariable "agh_holderPart" };
private _was = _entry get "part";
if (_part == _was && { _part < 0 || { private _last = _entry get "hip"; _last distance _hip < 0.02 || { diag_tickTime - (_entry get "at") < 0.05 && { _hip distance (AGLToASL positionCameraToWorld [0, 0, 0]) > AGH_ROPE_NEAR } } } }) exitWith {};

private _ends = ([_anchor] call agh_fnc_layPose) select 3;
private _laid = _entry get "laid";
private _moving = _entry get "moving";
if (_part != _was) then {
    private _starts = _entry get "starts";
    {
        _x params ["_i", "_hide"];
        if (_i < 0) then { continue };
        (_ends select _i) params ["", "", "", "_first", "_last"];
        private _from = _starts select _first;
        { _x hideObject _hide } forEach (_laid select [_from, (_starts select _last) - _from]);
    } forEach [[_was, false], [_part, true]];
    _entry set ["part", _part];
};
if (_part < 0) exitWith {
    deleteVehicle _moving;
    _entry set ["moving", []];
    _entry set ["kinds", []];
    _anchor setVariable ["agh_ropeDrawn", [_anchor, []] call agh_fnc_ropePose];
};
([_anchor, _hip] call agh_fnc_ropeHeld) params ["_from", "_to", "_held", "_line"];
private _kinds = _entry get "kinds";
private _now = [];
private _nowKinds = [];
{
    _x params ["_way", "_pieces"];
    // One turn for all the pieces of a straight.
    private _turn = [];
    {
        _x params ["_piece", "_start"];
        private _i = _kinds find _piece;
        private _o = if (_i < 0) then { [_piece, true] call agh_fnc_ropeObject } else { _kinds deleteAt _i; _moving deleteAt _i };
        if (_turn isEqualTo []) then { _turn = [_o, _way] call agh_fnc_pieceTurn };
        _o setVectorDirAndUp _turn;
        _o setPosWorld _start;
        _now pushBack _o;
        _nowKinds pushBack _piece;
    } forEach _pieces;
} forEach ([_line] call agh_fnc_ropePieces);
deleteVehicle _moving;
_entry set ["moving", _now];
_entry set ["kinds", _nowKinds];
_entry set ["hip", _hip];
_entry set ["at", diag_tickTime];
([_anchor] call agh_fnc_layPose) params ["_pts", "_coil"];
_anchor setVariable ["agh_ropeDrawn", (_pts select [0, _from]) + _held + (_pts select [_to + 1]) + _coil];
