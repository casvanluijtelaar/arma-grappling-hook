// SPDX-License-Identifier: GPL-2.0-or-later
// SPK-02, functions every machine needs. See README.md.
// The climber's machine moves its own player each frame with setVelocityTransformation along a vertical
// line (a rope's line) toward a target point; watchers sample where they see the climber.

SPK_fnc_r = { round (_this * 1000) / 1000 };
SPK_fnc_rv = { _this apply { round (_x * 1000) / 1000 } };
SPK_fnc_log = { params ["_tag", "_data"]; diag_log format ["AGHT_SPK|%1|%2|%3|t=%4", _tag, name player, _data, time call SPK_fnc_r] };

// ---- the climber's machine -------------------------------------------------------------------

// The placeholder animation state for a movement, or none with SPK02_NOSTATE.
SPK_fnc_anim = {
    params ["_kind"];
    if (getMissionConfigValue ["spkNoState", 0] == 1) exitWith {};
    player switchMove [["LadderCivilStatic", "LadderCivilUpLoop", "LadderCivilDownLoop"] select ((["hold", "up", "down"] find _kind) max 0)];
};

// [posASL] call SPK_fnc_grab: holds the player at posASL from this frame on.
SPK_fnc_grab = {
    params ["_pos"];
    if (!isNil "SPK_mvEh") then { removeMissionEventHandler ["EachFrame", SPK_mvEh] };
    SPK_mv = createHashMapFromArray [["cmd", _pos], ["tgt", _pos], ["speed", 0], ["vel", [0, 0, 0]], ["dev", 0], ["devAt", []], ["frames", 0], ["f0", 0], ["released", ""], ["touch", 0]];
    SPK_mvEh = addMissionEventHandler ["EachFrame", { call SPK_fnc_frame }];
};

// One frame of the hold: releases a player who is down, measures how far the engine moved the player off
// the commanded point since the last frame, steps the commanded point toward the target and sets it.
SPK_fnc_frame = {
    private _m = SPK_mv;
    if (!alive player || { !(lifeState player in ["HEALTHY", "INJURED"]) }) exitWith { ["down"] call SPK_fnc_release };
    private _dt = diag_deltaTime;
    private _cmd = _m get "cmd";
    private _vel = _m get "vel";
    private _pre = getPosASL player;
    private _dev = (_pre distance _cmd) min (_pre distance (_cmd vectorAdd (_vel vectorMultiply _dt)));
    if (_dev > (_m get "dev")) then { _m set ["dev", _dev]; _m set ["devAt", [(_m get "frames") - (_m get "f0"), ((_pre # 2) - (SPK_scene # 0 # 2)) call SPK_fnc_r, (_pre vectorDiff _cmd) call SPK_fnc_rv]] };
    if (isTouchingGround player) then { _m set ["touch", (_m get "touch") + 1] };
    _m set ["frames", (_m get "frames") + 1];
    private _tgt = _m get "tgt";
    private _left = _cmd distance _tgt;
    private _step = (_m get "speed") * _dt;
    if (_step >= _left) then { _cmd = _tgt; _vel = [0, 0, 0] } else {
        private _dir = vectorNormalized (_tgt vectorDiff _cmd);
        _cmd = _cmd vectorAdd (_dir vectorMultiply _step);
        _vel = _dir vectorMultiply (_m get "speed");
    };
    _m set ["cmd", _cmd];
    _m set ["vel", _vel];
    // The player keeps the direction they face, so whether they can turn while held shows.
    private _vd = vectorDir player;
    _vd = vectorNormalized [_vd # 0, _vd # 1, 0];
    player setVelocityTransformation [_cmd, _cmd, _vel, _vel, _vd, _vd, [0, 0, 1], [0, 0, 1], 1];
};

// [reason] call SPK_fnc_release: stops the hold. A let go plays no state and keeps the velocity the player
// had; a player who is down is only let go of, so the engine's ragdoll takes the body.
SPK_fnc_release = {
    params ["_why"];
    if (isNil "SPK_mvEh") exitWith {};
    removeMissionEventHandler ["EachFrame", SPK_mvEh];
    SPK_mvEh = nil;
    SPK_mv set ["released", _why];
    if (_why == "letgo") then { player switchMove [""]; player setVelocity (SPK_mv get "vel") };
    ["released", [_why, "posASL", (getPosASL player) call SPK_fnc_rv, "anim", animationState player, "lifeState", lifeState player]] call SPK_fnc_log;
};

// [posASL, speed, ceiling] call SPK_fnc_moveTo: moves the held player toward posASL and waits until the
// commanded point is there. Returns [arrived, seconds, final posASL, max engine deviation, frames touching].
SPK_fnc_moveTo = {
    params ["_tgt", "_speed", ["_ceiling", 60]];
    SPK_mv set ["tgt", _tgt]; SPK_mv set ["speed", _speed]; SPK_mv set ["dev", 0]; SPK_mv set ["devAt", []]; SPK_mv set ["touch", 0]; SPK_mv set ["f0", SPK_mv get "frames"];
    private _t = diag_tickTime;
    waitUntil { ((SPK_mv get "cmd") isEqualTo _tgt) || { isNil "SPK_mvEh" } || { diag_tickTime - _t > _ceiling } };
    private _secs = diag_tickTime - _t;
    sleep 0.2;
    [(SPK_mv get "cmd") isEqualTo _tgt, _secs call SPK_fnc_r, (getPosASL player) call SPK_fnc_rv, (SPK_mv get "dev") call SPK_fnc_r, SPK_mv get "touch", SPK_mv get "devAt"]
};

// ---- every machine ---------------------------------------------------------------------------

// [unit] call SPK_fnc_body: where this machine has the unit and its body. The body points are the
// skeleton's memory points as drawn; their spread says whether the body is whole.
SPK_fnc_body = {
    params ["_u"];
    private _pts = [];
    {
        private _p = _u selectionPosition [_x, "Memory"];
        if (_p isNotEqualTo [0, 0, 0]) then { _pts pushBack [_x, AGLToASL (_u modelToWorldVisual _p)] };
    } forEach ["head", "pelvis", "spine3", "leftfoot", "rightfoot", "lefthand", "righthand", "leftleg", "rightleg"];
    private _spread = 0;
    { private _a = _x # 1; { _spread = _spread max (_a distance (_x # 1)) } forEach _pts } forEach _pts;
    private _hs = _pts apply { (_x # 1 # 2) - getTerrainHeightASL (_x # 1) };
    [(getPosASLVisual _u) call SPK_fnc_rv, ((getPosATLVisual _u) # 2) call SPK_fnc_r, lifeState _u, animationState _u,
        count _pts, _spread call SPK_fnc_r, (if (_hs isEqualTo []) then { -1 } else { selectMax _hs }) call SPK_fnc_r, _pts apply { _x # 0 }]
};

// Runs on each machine with a player but the climber: samples every frame where it sees the climber, and
// keeps the largest step back (fall below the highest point seen so far) of the drawn and simulated position.
SPK_fnc_watchStart = {
    params ["_climber"];
    if (!hasInterface || { player == _climber }) exitWith {};
    SPK_w = createHashMapFromArray [["u", _climber], ["topV", -1e9], ["topS", -1e9], ["backV", 0], ["backS", 0], ["n", 0], ["z0", (getPosASLVisual _climber) # 2], ["backAt", -1]];
    SPK_wEh = addMissionEventHandler ["EachFrame", {
        private _u = SPK_w get "u";
        private _zv = (getPosASLVisual _u) # 2; private _zs = (getPosASL _u) # 2;
        SPK_w set ["topV", (SPK_w get "topV") max _zv]; SPK_w set ["topS", (SPK_w get "topS") max _zs];
        private _bv = (SPK_w get "topV") - _zv;
        if (_bv > (SPK_w get "backV")) then { SPK_w set ["backV", _bv]; SPK_w set ["backAt", _zv] };
        SPK_w set ["backS", (SPK_w get "backS") max ((SPK_w get "topS") - _zs)];
        SPK_w set ["n", (SPK_w get "n") + 1];
    }];
};
SPK_fnc_watchStop = {
    params ["_label"];
    if (isNil "SPK_wEh") exitWith {};
    removeMissionEventHandler ["EachFrame", SPK_wEh]; SPK_wEh = nil;
    private _u = SPK_w get "u";
    [name player, _label, ["frames", SPK_w get "n", "z0", (SPK_w get "z0") call SPK_fnc_r, "z1", ((getPosASLVisual _u) # 2) call SPK_fnc_r,
        "backVisual", (SPK_w get "backV") call SPK_fnc_r, "backVisualAt", (SPK_w get "backAt") call SPK_fnc_r, "backSim", (SPK_w get "backS") call SPK_fnc_r]] remoteExecCall ["SPK_fnc_report", 2];
};

// Runs on each machine: reports where it has the climber's body.
SPK_fnc_bodyReport = {
    params ["_label", "_climber"];
    [if (isDedicated) then { "server" } else { name player }, _label, [_climber] call SPK_fnc_body] remoteExecCall ["SPK_fnc_report", 2];
};

// Runs on the server: keeps and logs every report.
SPK_fnc_report = {
    params ["_who", "_label", "_data"];
    if (!isServer) exitWith {};
    private _l = SPK_reports getOrDefault [_label, createHashMap];
    _l set [_who, _data];
    SPK_reports set [_label, _l];
    diag_log format ["AGHT_SPK|report|%1|%2|%3", _label, _who, _data];
};
