// Test addon: requires ACE without skipWhenMissingDependencies.
// Loaded on a server without ACE, it shows what a missing required addon does at start.
class CfgPatches {
    class aght_t09_noskip {
        name = "AGHT test 09: optional ACE addon without skip";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.14;
        requiredAddons[] = {"A3_Data_F_Decade_Loadorder", "ace_main"};
    };
};
class CfgVehicles {
    class Land_HelipadEmpty_F;
    class AGHT_t09_noskip_marker: Land_HelipadEmpty_F {
        scope = 1;
        displayName = "AGHT t09 noskip marker";
    };
};
