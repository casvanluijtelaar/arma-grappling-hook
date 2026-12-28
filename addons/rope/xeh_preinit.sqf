// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Pre-init on every machine: the rope list and the drawn ropes of a machine with a player, and the relays
// that raise the server's rope events as local events on every machine with a player (07-tech-stack.md,
// section 6.6).
#include "script_component.hpp"

agh_rope_list = [];
agh_rope_cache = [-1, objNull, objNull, objNull];
// The ropes this machine draws, by the anchor's netId: [anchor, objects that show its hanging part,
// its coil's objects, hip drawn through, coil objects shown, when, bare hook, objects of its hanging part at rest]; and the
// EachFrame handler that keeps the held ones drawn, or -1.
agh_rope_drawn = createHashMap;
// How many drawn objects the engine refused as a feature (agh_fnc_ropeObject).
agh_rope_nearOnly = 0;
agh_rope_drawEh = -1;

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
    agh_rope_cache = [-1, objNull, objNull, objNull];
    ["agh_ropeDown", _this] call CBA_fnc_localEvent;
}] call CBA_fnc_addEventHandler;

// The laid rope (plan/milestones/m14.md, "The order of the build"). Off: a landing is decided by agh_fnc_landingDecide
// and no code of the laid rope runs but the reading of this variable, there and where a landing is reported. A check turns
// it on, on every machine, and every hook that may then leaves a rope (agh_fnc_layDecide), which nobody can climb.
agh_lay_live = false;
// Metres between two rays down; and the ms a frame the trace is given.
agh_lay_spacing = 0.5;
agh_lay_ms = 0.45;
agh_lay_queue = [];
agh_lay_eh = -1;
agh_lay_anchors = [];
// What this machine draws the laid ropes with, by the anchor's netId.
agh_lay_drawn = createHashMap;
["agh_lay_up", { _this call agh_fnc_layDraw }] call CBA_fnc_addEventHandler;
["agh_lay_clear", {
    { deleteVehicle _y } forEach agh_lay_drawn;
    agh_lay_drawn = createHashMap;
}] call CBA_fnc_addEventHandler;
