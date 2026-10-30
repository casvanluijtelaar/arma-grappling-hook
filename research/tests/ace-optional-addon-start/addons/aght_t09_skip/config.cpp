// Test addon: requires ACE with skipWhenMissingDependencies = 1.
// Without ACE the whole config should be ignored with only an RPT line.
class CfgPatches {
    class aght_t09_skip {
        name = "AGHT test 09: optional ACE addon with skip";
        units[] = {};
        weapons[] = {};
        requiredVersion = 2.14;
        requiredAddons[] = {"A3_Data_F_Decade_Loadorder", "ace_main"};
        skipWhenMissingDependencies = 1;
    };
};
class CfgVehicles {
    class Land_HelipadEmpty_F;
    class AGHT_t09_skip_marker: Land_HelipadEmpty_F {
        scope = 1;
        displayName = "AGHT t09 skip marker";
    };
};
