// Engine test eden-edge-warning: a placeable rope helper that snaps to an edge in Eden and
// in Zeus, warns when there is none, and removes itself at mission start when there is none.
class CfgPatches
{
    class aght_eden
    {
        units[] = { "AGHT_RopeHelper" };   // listed so Zeus can unlock it
        weapons[] = {};
        requiredVersion = 2.18;
        requiredAddons[] = { "A3_Modules_F", "A3_3DEN" };
    };
};

class CfgFunctions
{
    class AGHT
    {
        class Eden
        {
            file = "\aght_eden\fn";
            class snapEdge {};
            class edenCheck {};
            class missionStart {};
            class curatorPlaced {};
        };
    };
};

class CfgVehicles
{
    class Sign_Arrow_Large_F;
    class AGHT_RopeHelper : Sign_Arrow_Large_F
    {
        scope = 2;
        scopeCurator = 2;
        displayName = "AGHT test: rope on edge";
        // The editor category and subcategory come from Sign_Arrow_Large_F: Zeus cannot list a class
        // whose editorCategory names a class missing from CfgEditorCategories.
        class EventHandlers
        {
            // Object init EH: fires in Eden when placed and at mission start on every machine.
            init = "params ['_o']; if (is3DEN) then { [_o] call AGHT_fnc_edenCheck; } else { [_o] call AGHT_fnc_missionStart; };";
            Dragged3DEN = "params ['_o']; [_o] call AGHT_fnc_edenCheck;";
            AttributesChanged3DEN = "params ['_o']; [_o] call AGHT_fnc_edenCheck;";
        };
    };
};

class Cfg3DEN
{
    class EventHandlers
    {
        class aght_eden
        {
            OnMissionSave = "{ if (typeOf _x == 'AGHT_RopeHelper') then { [_x] call AGHT_fnc_edenCheck; }; } forEach (all3DENEntities select 0);";
        };
    };
};
