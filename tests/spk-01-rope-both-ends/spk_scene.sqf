// SPDX-License-Identifier: GPL-2.0-or-later
// SPK-01, the scene, made on the server. See README.md.
// Two shops (Land_i_Shop_02_V1_F, flat roof 8.2 m up) face the players (south). From each roof lip, 4 m
// west of the shop's middle, a rope (15 m and 30 m) runs to a foot on the ground 3 m toward the players,
// the thrower's side.
// _move false: one engine rope from anchor to foot (run A).
// _move true: the rope runs through a drawn point, a helper the server moves up and down the face as a
// climber's hands would go: a top rope from the anchor to the helper and a bottom rope from the helper
// to the foot, their lengths adding up to the rope's length (run B).
params ["_move"];

private _hide = !SPK_markHelpers;
private _helper = {
    params ["_posASL"];
    private _h = createVehicle ["C_Quadbike_01_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
    _h allowDamage false;
    _h setPosASL _posASL;
    if (_hide) then { _h hideObjectGlobal true };
    _h
};

SPK_ropes = [];
SPK_movers = [];
SPK_attached = [];
{
    _x params ["_name", "_x0", "_length", ["_anchorMode", "attach"], ["_footMode", "attach"]];
    private _b = createVehicle ["Land_i_Shop_02_V1_F", [_x0 + 4, 1040, 0], [], 0, "CAN_COLLIDE"];
    _b setDir 0;
    _b allowDamage false;
    private _g = getTerrainHeightASL [_x0, 1020];
    // The face: the first surface hit going north at 3 m. The lip: the roof hit going down 0.3 m inside it.
    private _face = (lineIntersectsSurfaces [[_x0, 1020, _g + 3], [_x0, 1045, _g + 3], objNull, objNull, true, 1, "GEOM", "NONE"]) param [0, []];
    if (_face isEqualTo []) exitWith { diag_log format ["AGHT_SPK|error|%1|no face", _name] };
    private _faceY = _face # 0 # 1;
    private _roof = (lineIntersectsSurfaces [[_x0, _faceY + 0.3, _g + 30], [_x0, _faceY + 0.3, _g], objNull, objNull, true, 1, "GEOM", "NONE"]) param [0, []];
    private _lip = [_x0, _faceY - 0.3, (_roof # 0 # 2) + 0.05];
    private _footPos = [_x0, _faceY - 3, _g + 0.05];

    // "attach": the helper is attached to the building (anchor) or to an empty helipad (foot).
    // "rest": the helper stands free and simulated, on the roof 1.5 m in from the lip or on the ground.
    private _anchor = if (_anchorMode == "attach") then { [_lip vectorAdd [0, 0, -1.5]] call _helper } else { [[_x0, _faceY + 1.5, _roof # 0 # 2]] call _helper };
    if (_anchorMode == "attach") then { _anchor attachTo [_b]; SPK_attached pushBack [_anchor, _b] };
    private _foot = [_footPos vectorAdd [0, 0, 0.1]] call _helper;
    private _pad = createVehicle ["Land_HelipadEmpty_F", _footPos, [], 0, "CAN_COLLIDE"];
    sleep 2;
    if (_footMode == "attach") then { _foot attachTo [_pad]; SPK_attached pushBack [_foot, _pad] };
    private _from = _anchor worldToModel (ASLToAGL _lip);
    private _to = _foot worldToModel (ASLToAGL _footPos);

    if (!_move) then {
        private _r = ropeCreate [_anchor, _from, _foot, _to, _length];
        SPK_ropes pushBack [_name, _r];
        diag_log format ["AGHT_SPK|scene|%1|length=%2|segs=%3|lip=%4|foot=%5|span=%6|anchorLocal=%7|ropeLocal=%8|anchor=%9",
            _name, ropeLength _r, count ropeSegments _r, _lip, _footPos, _lip distance _footPos, local _anchor, local _r, [_anchorMode, _footMode]];
    } else {
        // The drawn point starts 2 m under the lip, 0.3 m out from the face.
        private _top = 2;
        private _hands = [_lip vectorAdd [0, 0, -2 - 1.5]] call _helper;
        _hands attachTo [_b];
        // attachTo with an offset may place another point of the helper than attachTo without one; the
        // offset is corrected until the helper sits where it was.
        private _hp0 = _hands modelToWorldWorld [0, 0, 0];
        private _off0 = _b worldToModel (ASLToAGL _hp0);
        _hands attachTo [_b, _off0];
        _off0 = _off0 vectorAdd (_hp0 vectorDiff (_hands modelToWorldWorld [0, 0, 0]));
        _hands attachTo [_b, _off0];
        private _hp = _hands modelToWorldWorld [0, 0, 0];
        private _topLen = _lip distance _hp;
        private _rTop = ropeCreate [_anchor, _from, _hands, [0, 0, 0], _topLen, nil, nil, nil, 30];
        private _rBot = ropeCreate [_hands, [0, 0, 0], _foot, _to, _length - _topLen, nil, nil, nil, 33];
        SPK_ropes pushBack [_name + "-top", _rTop];
        SPK_ropes pushBack [_name + "-bottom", _rBot];
        SPK_movers pushBack [_name, _b, _hands, _off0, _lip, _rTop, _rBot, _length, _g];
        diag_log format ["AGHT_SPK|scene|%1|length=%2|top=%3/%4|bottom=%5/%6|lip=%7|foot=%8|hands=%9",
            _name, _length, ropeLength _rTop, count ropeSegments _rTop, ropeLength _rBot, count ropeSegments _rBot, _lip, _footPos, _hp];
    };
} forEach (if (getMissionConfigValue ["spkVariants", 0] == 1) then {
    [["AA15", 960, 15, "attach", "attach"], ["AR15", 985, 15, "attach", "rest"], ["RA15", 1010, 15, "rest", "attach"], ["RR15", 1035, 15, "rest", "rest"], ["RR30", 1060, 30, "rest", "rest"]]
} else {
    [["R15", 995, 15], ["R30", 1030, 30]]
});
publicVariable "SPK_ropes";
diag_log format ["AGHT_SPK|version|%1", productVersion];
