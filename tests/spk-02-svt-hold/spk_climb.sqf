// SPDX-License-Identifier: GPL-2.0-or-later
// SPK-02, the steps the server asks the climber's machine to take. See README.md.
// [label, step, args] remoteExec ["SPK_fnc_step", climber]: runs the step on the climber's machine and
// reports its result to the server under the label.

SPK_fnc_step = {
    _this spawn {
        params ["_label", "_step", ["_args", []]];
        private _res = switch (_step) do {
            case "place": {
                _args params ["_pos", "_dir"];
                [""] call SPK_fnc_release;
                player switchMove [""];
                player setDamage 0;
                player setPosASL _pos; player setDir _dir; player setVelocity [0, 0, 0];
                sleep 1;
                [(getPosASL player) call SPK_fnc_rv, getDir player]
            };
            case "move": {
                _args params ["_pos", "_speed", "_kind", ["_ceiling", 60]];
                if (isNil "SPK_mvEh") then { [getPosASL player] call SPK_fnc_grab };
                [_kind] call SPK_fnc_anim;
                [_pos, _speed, _ceiling] call SPK_fnc_moveTo
            };
            case "hold": {
                _args params ["_secs"];
                ["hold"] call SPK_fnc_anim;
                private _z = (SPK_mv get "tgt") # 2;
                private _max = 0; private _n = 0; private _t = diag_tickTime;
                SPK_mv set ["dev", 0];
                while { diag_tickTime - _t < _secs } do {
                    _max = _max max abs (((getPosASL player) # 2) - _z);
                    _n = _n + 1;
                    sleep 0.25;
                };
                ["maxHeightOff", _max call SPK_fnc_r, "samples", _n, "maxEngineDev", (SPK_mv get "dev") call SPK_fnc_r, "held", !isNil "SPK_mvEh"]
            };
            case "hit": {
                // A 9 mm round from 3 m behind the climber, away from the wall, at the legs, then the hips, then the back;
                // one try at each height until one hits.
                SPK_hits = [];
                private _eh = player addEventHandler ["HandleDamage", { SPK_hits pushBack [_this # 1, (_this # 2) call SPK_fnc_r]; nil }];
                private _tries = 0;
                while { SPK_hits isEqualTo [] && { _tries < 6 } } do {
                    private _h = [0.6, 0.9, 1.3] select (_tries mod 3);
                    _tries = _tries + 1;
                    private _back = (vectorDir player) vectorMultiply -1;
                    private _aim = (getPosASL player) vectorAdd [0, 0, _h];
                    private _from = _aim vectorAdd (_back vectorMultiply 3);
                    private _b = createVehicle ["B_9x21_Ball", [0, 0, 1000], [], 0, "CAN_COLLIDE"];
                    _b setPosASL _from;
                    _b setVelocity ((vectorNormalized (_aim vectorDiff _from)) vectorMultiply 380);
                    sleep 3;
                };
                player removeEventHandler ["HandleDamage", _eh];
                private _cmd = SPK_mv get "cmd";
                ["tries", _tries, "hits", count SPK_hits, "legs", (player getHitPointDamage "HitLegs") call SPK_fnc_r, "damage", (damage player) call SPK_fnc_r,
                    "alive", alive player, "lifeState", lifeState player, "held", !isNil "SPK_mvEh", "offCmd", ((getPosASL player) distance _cmd) call SPK_fnc_r, "parts", SPK_hits]
            };
            case "heal": { player setDamage 0; [damage player] };
            case "letgo": {
                private _z0 = ((getPosATL player) # 2) call SPK_fnc_r;
                ["letgo"] call SPK_fnc_release;
                private _t = diag_tickTime;
                waitUntil { sleep 0.05; (isTouchingGround player && { vectorMagnitude velocity player < 0.2 }) || { diag_tickTime - _t > 15 } };
                private _secs = (diag_tickTime - _t) call SPK_fnc_r;
                sleep 2;
                ["fromATL", _z0, "landedIn", _secs, "legs", (player getHitPointDamage "HitLegs") call SPK_fnc_r, "damage", (damage player) call SPK_fnc_r, "alive", alive player,
                    "lifeState", lifeState player, "atATL", ((getPosATL player) # 2) call SPK_fnc_r]
            };
            case "down": {
                private _f0 = diag_frameNo;
                player setUnconscious true;
                private _t = diag_tickTime;
                waitUntil { isNil "SPK_mvEh" || { diag_tickTime - _t > 3 } };
                ["released", isNil "SPK_mvEh", "after", (diag_tickTime - _t) call SPK_fnc_r, "frames", diag_frameNo - _f0, "why", SPK_mv get "released", "lifeState", lifeState player]
            };
            case "wake": {
                player setUnconscious false;
                private _t = diag_tickTime;
                waitUntil { sleep 0.2; lifeState player in ["HEALTHY", "INJURED"] || { diag_tickTime - _t > 30 } };
                sleep 5;
                ["lifeState", lifeState player, "anim", animationState player, "atATL", ((getPosATL player) # 2) call SPK_fnc_r, "attachedTo", str attachedTo player,
                    "held", !isNil "SPK_mvEh"]
            };
            default { ["unknown step", _step] };
        };
        ["step", [_label, _res]] call SPK_fnc_log;
        [name player, _label, _res] remoteExecCall ["SPK_fnc_report", 2];
    };
};
