// @check AUTH-07 The mod's whitelist lists each server function for the server alone and each client function for clients alone, and the mod remote-executes nothing it does not list
// @tags backend backend-m06 backend-rope AUTH-07 MP-05 US-054
// @setups sp-cba
// @timeout 60

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// AUTH-07 and MP-05 (docs/multiplayer.md, "Remote execution, whitelists and BattlEye"). Read from the game's config
// and from the mod's own script files as the game loaded them: every server function of spec/07-tech-stack.md,
// section 6.5, that the mod builds is in CfgRemoteExec's Functions with allowedTargets 2 and jip 0, and the
// server-to-client functions with allowedTargets 1; the whitelist lists no other function of the mod; and every
// remoteExec and remoteExecCall in the mod's functions and its pre- and post-init scripts names one of the
// listed functions, or "" (the server's removal of a join-in-progress entry), so it remote-executes no command
// of the game, which a mission's whitelist or a BattlEye filter would block.

private _server = ["agh_fnc_srvGetOn", "agh_fnc_srvHeight", "agh_fnc_srvLeave", "agh_fnc_srvClimbOver", "agh_fnc_srvRetrieve", "agh_fnc_srvPlace", "agh_fnc_srvLanding", "agh_fnc_srvAnim", "agh_fnc_srvTaken"];
private _client = ["agh_fnc_clAnswer", "agh_fnc_clRelease", "agh_fnc_clRopeAppeared", "agh_fnc_clAnim"];

private _listed = [];
["the whitelist lists the server functions for the server and the client functions for clients", {
    _listed = ["p1", {
        ("toLower configName _x find 'agh_' == 0" configClasses (configFile >> "CfgRemoteExec" >> "Functions")) apply {
            [configName _x, getNumber (_x >> "allowedTargets"), getNumber (_x >> "jip")]
        }
    }] call skd_fnc_on;
    ["the mod's whitelist entries: name, allowedTargets, jip", _listed] call skd_fnc_evidence;
    private _names = _listed apply { toLower (_x select 0) };
    {
        private _n = toLower _x;
        private _i = _names find _n;
        [_i, ">=", 0, format ["%1 is whitelisted", _x]] call skd_fnc_expect;
        if (_i >= 0) then {
            [(_listed select _i) select [1, 2], "==", [2, 0], format ["%1 reaches the server alone, with no join entry", _x]] call skd_fnc_expect;
        };
    } forEach _server;
    {
        private _i = _names find (toLower _x);
        [_i, ">=", 0, format ["%1 is whitelisted", _x]] call skd_fnc_expect;
        if (_i >= 0) then {
            [(_listed select _i) select 1, "==", 1, format ["%1 reaches clients alone", _x]] call skd_fnc_expect;
        };
    } forEach _client;
    private _all = (_server + _client) apply { toLower _x };
    [_names select { !(_x in _all) }, "==", [], "the whitelist lists no other function of the mod"] call skd_fnc_expect;
}] call skd_fnc_step;

["every remote call in the mod's scripts names a whitelisted function", {
    private _r = ["p1", {
        params ["_wl"];
        private _files = [];
        {
            {
                { _files pushBackUnique getText (_x >> "file") } forEach ("true" configClasses _x);
            } forEach ("true" configClasses _x);
        } forEach ("true" configClasses (configFile >> "CfgFunctions" >> "agh"));
        {
            private _root = configFile >> _x;
            {
                private _init = getText (_x >> "init");
                { _files pushBackUnique ((_x select 0) select 0) } forEach (_init regexFind ["/\\z\\agh\\addons\\[a-z0-9_\\]+\.sqf/i", 0]);
            } forEach ("toLower configName _x find 'agh_' == 0" configClasses _root);
        } forEach ["Extended_PreInit_EventHandlers", "Extended_PostInit_EventHandlers"];
        private _calls = [];
        private _empty = [];
        {
            private _text = loadFile _x;
            if (_text isEqualTo "") then { _empty pushBack _x };
            private _file = _x;
            {
                _calls pushBack [(_x select 1) select 0, _file];
            } forEach (_text regexFind ["remoteExec(?:Call)?\s*\[\s*""([^""]*)""", 0]);
        } forEach _files;
        private _bad = _calls select { (_x select 0) isNotEqualTo "" && { !(toLower (_x select 0) in _wl) } };
        [count _files, _empty, count _calls, _bad]
    }, [_listed apply { toLower (_x select 0) }], 30] call skd_fnc_on;
    _r params ["_files", "_empty", "_calls", "_bad"];
    ["script files read, files read empty, remote calls found, calls of a function the whitelist does not list", _r] call skd_fnc_evidence;
    [_files, ">", 50, "the mod's functions and init scripts were read"] call skd_fnc_expect;
    [_empty, "==", [], "every file read has its text"] call skd_fnc_expect;
    [_calls, ">=", 15, "the mod's remote calls were found"] call skd_fnc_expect;
    [_bad, "==", [], "every remote call names a whitelisted function of the mod, or none for a join entry's removal"] call skd_fnc_expect;
}] call skd_fnc_step;
