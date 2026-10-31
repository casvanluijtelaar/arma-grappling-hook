params ["_player", "_didJIP"];
diag_log format ["AGHT_ACT init player=%1 didJIP=%2", _player, _didJIP];

// A: once on the player, as Advanced Grappling did.
_player addAction ["A: once on player", { hint "A" }];

// B: on the player, re-added on every respawn.
AGHT_fnc_addB = { (_this select 0) addAction ["B: re-added on respawn", { hint "B" }]; };
[_player] call AGHT_fnc_addB;
_player addEventHandler ["Respawn", { params ["_new"]; [_new] call AGHT_fnc_addB; }];

// Lists the action titles on the player and on rope1.
AGHT_act_log = {
    params ["_label"];
    private _titles = { params ["_o"]; (actionIDs _o) apply { (_o actionParams _x) select 0 } };
    diag_log format ["AGHT_ACT %1 player=%2 didJIP=%3 onPlayer=%4 onRope=%5",
        _label, player, didJIP, [player] call _titles, [rope1] call _titles];
};

[] spawn {
    // rope1 is created by the server.
    waitUntil { !isNil "rope1" };

    // C: on the rope object, on this machine only (addAction has local effect).
    rope1 addAction ["C: on rope", { hint "C" }, nil, 1.5, true, true, "", "_this distance _target < 4"];

    // D arrives through the JIP queue when it is allowed; wait for it up to 15 s.
    private _t = diag_tickTime;
    waitUntil { sleep 0.25; (actionIDs rope1) findIf { ((rope1 actionParams _x) select 0) find "D:" == 0 } >= 0 || { diag_tickTime - _t > 15 } };
    ["start"] call AGHT_act_log;

    // Respawn exists only in multiplayer.
    if (isMultiplayer) then {
        private _old = player;
        player setDamage 1;
        waitUntil { sleep 0.25; alive player && { player != _old } };
        private _f = diag_frameNo;
        waitUntil { diag_frameNo > _f + 10 };
        ["respawned"] call AGHT_act_log;
    };
    [name player] remoteExecCall ["AGHT_fnc_actDone", 2];
};
