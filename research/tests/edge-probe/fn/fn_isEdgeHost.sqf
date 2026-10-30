// Proposed object filter: can this object (or terrain, objNull) hold a hook?
// Returns [allowed, reason].
params ["_obj"];
if (isNull _obj) exitWith { [true, "terrain"] };
if (_obj isKindOf "AllVehicles") exitWith { [false, "vehicle or unit"] };   // CAManBase, LandVehicle, Air, Ship, ...

// Terrain objects: nearestTerrainObjects types come from the model's "map" named property,
// so this works for map-placed trees and bushes, not for ones spawned with createVehicle.
private _treeOrBush = nearestTerrainObjects [getPosATL _obj, ["TREE", "SMALL TREE", "BUSH"], 1, false, true];
if (_obj in _treeOrBush) exitWith { [false, "tree or bush (terrain map type)"] };

// Editor- or script-placed vegetation: heuristic on the model path. The test records
// whether this catches the tree and bush classes in classes.sqf and in each mod.
private _path = toLowerANSI ((getModelInfo _obj) select 1);
if ((["plants", "vegetation", "\tree\", "\bush\"] findIf { (_path find _x) > -1 }) > -1) exitWith {
    [false, "tree or bush (model path " + _path + ")"]
};

private _sim = toLowerANSI getText (configOf _obj >> "simulation");
[true, format ["static sim=%1 path=%2", _sim, _path]]
