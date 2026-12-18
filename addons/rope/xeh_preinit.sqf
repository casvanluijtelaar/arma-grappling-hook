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
// The ropes this machine draws, by the anchor's netId: [anchor, objects, hip drawn through]; and the
// EachFrame handler that keeps the held ones drawn, or -1.
agh_rope_drawn = createHashMap;
// How many drawn objects the engine refused as a feature (agh_fnc_ropeObject).
agh_rope_nearOnly = 0;
agh_rope_drawEh = -1;
// The ropes and loose ropes this machine steps with the rope's physics, by key (agh_fnc_simAnchor,
// agh_fnc_simLoose), and the EachFrame handler that steps them while any moves, or -1 (agh_fnc_simTick).
agh_sim = createHashMap;
agh_sim_eh = -1;
agh_sim_count = 0;
// Whether ropes and hooks in flight run on the rope's physics. Off: SPK-10 measured it over PERF-02 and left
// the fallbacks to the user (plan/implementation-plan.md, section 4), so the posed rope stays. A check that
// measures the physics turns it on before its ropes are made.
if (isNil "agh_physLive") then { agh_physLive = false };

["agh_rope_holder", {
    // The rope this machine steps runs through its new holder's hip, or is let go, from this frame on (C4).
    if (agh_physLive) then { [_this select 0] call agh_fnc_simWake };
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
