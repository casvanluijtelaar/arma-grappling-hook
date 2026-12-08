// @check PR-10 A free rope retrieved from its bottom comes down on every machine and gives its hook back
// @tags backend backend-m00 backend-rope PR-10 US-010 RET-01
// @setups sp-cba sp-cba-ace dedicated-two-cba dedicated-two-cba-ace
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// PR-10 (docs/placed-rope.md, "Retrieving"), toward US-010 1 to 3. p1 places the long rope; the retriever,
// p2 on a dedicated server and p1 in singleplayer, is refused 12 m away with outOfReach, then retrieves it
// from the foot of the face: the hook goes to the retriever, the count drops to 0 on every machine,
// agh_ropeDown with retrieved reaches every machine with a player, and none of them draws anything of it.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _players = call (bk_rope get "players");
private _dedicated = (call skd_fnc_setup) get "mode" == "dedicated";
private _rm = ["p1", "p2"] select _dedicated;
private _scene = call (bk_rope get "scene");
private _ru = [_rm] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
["all", "agh_ropeDown"] call skd_fnc_record;
["all", "agh_refused"] call skd_fnc_record;
[_rm, { _this call (call skd_lib_backend_rope get "give") }, [_ru, []]] call skd_fnc_on;

["retrieving from 12 m away is refused with outOfReach and the rope stays", {
    [_rm, (_scene get "belowA") vectorAdd [0, -12, 0], 0] call skd_fnc_place;
    [_rm, { _this call agh_fnc_retrieve; true }, [_ru, _a]] call skd_fnc_on;
    private _args = [_rm, "agh_refused", 10] call skd_fnc_waitEvent;
    [_args, "==", [_ru, "outOfReach"], "agh_refused names the retriever and outOfReach"] call skd_fnc_expect;
    [[isNull _a, agh_ropeCount], "==", [false, 1], "the rope stays up"] call skd_fnc_expect;
}] call skd_fnc_step;

["retrieving from the foot of the face takes the rope down and gives the long hook", {
    [_rm, _scene get "belowA", 0] call skd_fnc_place;
    [_rm, _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;

["the rope comes down on every machine with a player, which draws nothing of it", {
    [_players, { agh_ropeCount }, "==", 0, "every machine reads the count 0"] call skd_fnc_expectEach;
    {
        private _args = [_x, "agh_ropeDown", 10] call skd_fnc_waitEvent;
        [_args select 1, "==", "retrieved", format ["agh_ropeDown with retrieved reached %1", _x]] call skd_fnc_expect;
    } forEach _players;
    [_players, { [count (agh_rope_list select { !isNull _x }), count agh_rope_drawn, agh_rope_drawEh] }, "==", [0, 0, -1],
        "no rope listed, nothing drawn, no drawing handler"] call skd_fnc_expectEach;
}] call skd_fnc_step;
