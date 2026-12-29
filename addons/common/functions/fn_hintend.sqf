// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [s] call agh_fnc_hintEnd, on a machine with a player that has just shown a hint of the mod: takes it from the screen
// that many seconds later (FB-03, FB-04), but where the mod has shown a newer one since, which has its own time. Keeps
// when it goes in agh_hint_until, -1 with none. The game lets no script read what hint is on the screen, so one that
// another script shows within that time goes with it.
#include "..\script_component.hpp"

params ["_secs"];
agh_hint_until = CBA_missionTime + _secs;
[{
    if (CBA_missionTime < agh_hint_until || { agh_hint_until < 0 }) exitWith {};
    agh_hint_until = -1;
    hintSilent "";
}, 0, _secs] call CBA_fnc_waitAndExecute;
