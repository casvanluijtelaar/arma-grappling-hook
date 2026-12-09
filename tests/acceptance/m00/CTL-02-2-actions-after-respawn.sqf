// @check CTL-02-2 A player who dies and respawns is offered the actions as before
// @tags acceptance acceptance-m00 CTL-02 US-009 M00-006
// @setups dedicated-hc-cba dedicated-hc-cba-ace dedicated-two-cba dedicated-two-cba-ace
// @timeout 180
//
// CTL-02 puts every action in the scroll menu, for every player, and spec/05-integrations.md
// defines them for every client so a player who joins in progress has them. A player who dies
// and respawns is the same player in a new body: the place, get on, retrieve and let go actions
// are on the new unit, offered when they apply. The mission respawns at once (Shakedown's
// mission, respawn on base, no delay); singleplayer has no respawn, so this runs on a dedicated
// server. The check reads what it holds, and asserts last. Where the respawned unit is not as
// promised, it first has p1 leave, so the next check's reset brings p1 back as a fresh join and
// a respawned unit without the actions does not spill into the checks that follow. A respawned
// unit that holds the promise stays: a leave and a join for nothing cost 40 s and, with a
// second player in the game, starve that player's frames while p1 joins.

private _titles = ["Place hook (15 m)", "Place hook (30 m)", "Get on rope", "Retrieve rope", "Let go of the rope"];
private _missing = {
    ["p1", { private _have = (actionIDs player) apply { (player actionParams _x) select 0 }; (_this select 0) select { !(_x in _have) } }, [_this select 0]] call skd_fnc_on
};

call ((call skd_lib_acceptance_m00) get "cleanup");
private _before = [_titles] call _missing;
private _first = ["p1", { netId player }] call skd_fnc_on;

["p1", { player setDamage 1; true }] call skd_fnc_on;
private _back = ["p1", { alive player && { netId player != (_this select 0) } }, "p1 is alive again in a new unit", 30, [_first]] call skd_fnc_tryWaitUntil;
private _carried = ["p1", { private _have = (actionIDs player) apply { (player actionParams _x) select 0 }; (_this select 0) select { !(_x in _have) } isEqualTo [] }, "the respawned unit carries the five actions", 10, [_titles]] call skd_fnc_tryWaitUntil;
private _after = [_titles] call _missing;
private _kit = ["p1", { call ((call skd_lib_acceptance_m00) get "kit") }] call skd_fnc_on;
private _place = ["p1", { ["Place hook (30 m)"] call ((call skd_lib_acceptance_m00) get "offered") }, "Place hook (30 m) is offered to the respawned p1", 5] call skd_fnc_tryWaitUntil;
["the actions missing: [on the first unit, on the respawned unit]", [_before, _after]] call skd_fnc_evidence;
// p1's body lies where p1 starts, and the next check's reset puts p1 there: the body goes.
["server", { private _body = objectFromNetId (_this select 0); if (!isNull _body) then { deleteVehicle _body }; true }, [_first]] call skd_fnc_on;

if !(_before isEqualTo [] && { _back } && { _after isEqualTo [] } && { _kit } && { _place }) then { ["p1"] call skd_fnc_leave };

[_before, "==", [], "p1's first unit carries the five actions"] call skd_fnc_expect;
[_back, "==", true, "p1 is alive again in a new unit"] call skd_fnc_expect;
[_after, "==", [], "the respawned unit carries the five actions"] call skd_fnc_expect;
[_kit, "==", true, "the respawned p1 carries the long hook"] call skd_fnc_expect;
[_place, "==", true, "Place hook (30 m) is offered to the respawned p1 with the long hook"] call skd_fnc_expect;
