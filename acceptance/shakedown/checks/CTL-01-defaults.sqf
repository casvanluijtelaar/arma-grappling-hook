// @check CTL-01 Climb up and climb down default to the move keys, and let go to a free key that is not a forbidden one
// @tags CTL-01 CTL-01-defaults m00
// @setups sp-cba
// @timeout 30

// Ported from the M00 suite's CTL-01-defaults (acceptance/README.md): climb up defaults to a move-forward key and climb
// down to a move-back key; let go is not V, Shift+V, Alt+V or Shift+X and has no binding in the game's default key
// mapping, CfgDefaultKeysPresets >> Arma3 >> Mappings. A key with one modifier is coded as actionKeys codes it: the
// modifier's DIK code times 2^24 plus the key's DIK code.
private _r = ["read the defaults and the game's mapping on p1", {
    ["p1", {
        private _kb = { private _r = ["Grappling hooks", _this] call CBA_fnc_getKeybind; if (isNil "_r") then { [] } else { _r } };
        private _kUp = "agh_climbUp" call _kb;
        private _kDown = "agh_climbDown" call _kb;
        private _kLet = "agh_letGo" call _kb;
        private _enc = {
            params ["_dik", "_mods"];
            _mods params ["_shift", "_ctrl", "_alt"];
            private _m = [];
            if (_shift) then { _m pushBack 42 };
            if (_ctrl) then { _m pushBack 29 };
            if (_alt) then { _m pushBack 56 };
            if (_m isEqualTo []) exitWith { _dik };
            if (count _m > 1) exitWith { -1 };
            (_m select 0) * 16777216 + _dik
        };
        private _defUp = _kUp param [5, [-1, [false, false, false]]];
        private _defDown = _kDown param [5, [-1, [false, false, false]]];
        private _defLet = _kLet param [5, [-1, [false, false, false]]];
        private _upOk = (_defUp select 0) in (actionKeys "MoveForward") && { (_defUp select 1) isEqualTo [false, false, false] };
        private _downOk = (_defDown select 0) in (actionKeys "MoveBack") && { (_defDown select 1) isEqualTo [false, false, false] };
        // Not Shift+V, Alt+V, V or Shift+X (DIK V = 47, X = 45).
        private _forbidden = [[47, [true, false, false]], [47, [false, false, true]], [47, [false, false, false]], [45, [true, false, false]]];
        private _letNotForbidden = !(_defLet in _forbidden) && { (_defLet select 0) > 0 };
        private _code = _defLet call _enc;
        private _clash = [];
        {
            private _a = configName _x;
            if (_code in (actionKeys _a)) then { _clash pushBack _a };
        } forEach configProperties [configFile >> "CfgDefaultKeysPresets" >> "Arma3" >> "Mappings"];
        [_upOk, _downOk, _letNotForbidden && { _code >= 0 }, _clash,
            format ["climbUp=%1 moveForward=%2 climbDown=%3 moveBack=%4 letGo=%5 letGoCode=%6 boundTo=%7", _defUp, actionKeys "MoveForward", _defDown, actionKeys "MoveBack", _defLet, _code, _clash]]
    }] call skd_fnc_on
}] call skd_fnc_step;
_r params ["_upOk", "_downOk", "_letOk", "_clash", "_detail"];
["defaults", _detail] call skd_fnc_evidence;

["the defaults hold", {
    [_upOk, "==", true, "climb up defaults to a move-forward key with no modifier: " + _detail] call skd_fnc_expect;
    [_downOk, "==", true, "climb down defaults to a move-back key with no modifier: " + _detail] call skd_fnc_expect;
    [_letOk, "==", true, "let go defaults to a key that is not V, Shift+V, Alt+V or Shift+X: " + _detail] call skd_fnc_expect;
    [_clash, "==", [], "let go's default has no binding in the game's default key mapping: " + _detail] call skd_fnc_expect;
}] call skd_fnc_step;
