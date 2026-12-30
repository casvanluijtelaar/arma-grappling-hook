// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Pre-init on every machine: the rope list and the drawn ropes of a machine with a player, and the relays
// that raise the server's rope events as local events on every machine with a player (07-tech-stack.md,
// section 6.6).
#include "script_component.hpp"

agh_rope_list = [];
agh_rope_cache = [-1, objNull, objNull, objNull, objNull, objNull];
// The ropes this machine draws, by the anchor's netId, each a HashMap (agh_fnc_ropeDraw); and the EachFrame handler that
// keeps the held ones drawn, or -1.
agh_rope_drawn = createHashMap;
// The pieces a rope is drawn with (tools/model_ropes.py), as agh_fnc_ropeObject takes them: the straight ones, those that lie
// back over the piece before them, and the coil's.
agh_rope_pieces = ["rope_030", "rope_090", "rope_300", "rope_900", "rope_030_end", "rope_090_end", "rope_300_end", "rope_900_end"];
for "_i" from 0 to (AGH_ROPE_COILS - 1) do { agh_rope_pieces pushBack format ["rope_coil_%1%2", ["", "0"] select (_i < 10), _i] };
// The models' names that are a piece of a rope, the engine's own rope among them, and those that are that or a bare hook: the
// one rule for what is only drawn and no surface (AGH_IS_ROPE and AGH_IS_DRAWN in addons/main/script_macros.hpp).
agh_rope_models = createHashMapFromArray ((["rope"] + agh_rope_pieces) apply { [_x + ".p3d", true] });
agh_drawn_models = +agh_rope_models;
{ agh_drawn_models set [_x, true] } forEach ["hook_bare.p3d", "hook_bare_fly.p3d"];
// 1, 2, 3 and on, to more points than any straight of a rope has (agh_fnc_ropeHeld).
agh_rope_steps = [];
for "_i" from 1 to 1000 do { agh_rope_steps pushBack _i };
// How many drawn objects the engine refused as a feature (agh_fnc_ropeObject).
agh_rope_nearOnly = 0;
agh_rope_drawEh = -1;
// The frame this machine last put a rope up in (agh_fnc_clRopeAppeared).
agh_rope_upFrame = -1;

["agh_rope_holder", {
    // The rope this machine draws runs through its new holder's hip, or hangs free, from this frame on (C4).
    if (hasInterface) then {
        call agh_fnc_ropeDrawHeld;
        // The holder's public variable can reach this machine after the event; look again once it has.
        [{ call agh_fnc_ropeDrawHeld }, [], 1] call CBA_fnc_waitAndExecute;
        ["agh_holderChanged", _this] call CBA_fnc_localEvent;
    };
}] call CBA_fnc_addEventHandler;

["agh_rope_down", {
    params ["_anchor"];
    if (!hasInterface) exitWith {};
    if (!isNull _anchor && {!(_anchor getVariable ["agh_rope_removed", false])}) exitWith {};
    [_anchor] call agh_fnc_ropeUndraw;
    agh_rope_list = agh_rope_list - [_anchor, objNull];
    agh_rope_cache = [-1, objNull, objNull, objNull, objNull, objNull];
    ["agh_ropeDown", _this] call CBA_fnc_localEvent;
}] call CBA_fnc_addEventHandler;

// Whether the player stands where a hook can be placed (agh_fnc_placeLook): the unit an edge was found for or objNull, the
// unit, place and direction it last looked for, and the handler of a look under way, or -1.
agh_place_edge = objNull;
agh_place_at = [objNull, [0, 0, 0], 0];
agh_place_eh = -1;

// The laying of a rope (ROPE-10, agh_fnc_layTick): metres between two rays down; and the ms a frame the trace is
// given while a hook waits for its rope, which brings one of 100 m up within FB-01's 1 s on a dedicated server (PERF-06).
agh_lay_spacing = 0.5;
agh_lay_ms = 0.9;
agh_lay_queue = [];
agh_lay_eh = -1;
