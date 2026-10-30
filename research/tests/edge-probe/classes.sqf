// Classes the probe spawns. Each entry: [className, kind, expectEdge].
// Classes not present in the loaded mods are skipped and logged.
// Fill the RHS / CUP / 3CB lists from the config viewer for the versions under test,
// choosing: one multi-storey house with balconies, one flat-roof house, one wall,
// one tower or bunker, one container if the mod has one.
[
    // Vanilla
    ["Land_i_House_Small_01_V1_F",   "house, pitched roof",      true],
    ["Land_i_House_Big_02_V1_F",     "house, balconies",         true],
    ["Land_i_Shop_01_V1_F",          "shop, flat roof",          true],
    ["Land_Cargo_HQ_V1_F",           "military HQ, flat roof",   true],
    ["Land_Cargo_Tower_V1_F",        "tower",                    true],
    ["Land_Cargo_Patrol_V1_F",       "patrol tower",             true],
    ["Land_CncWall4_F",              "concrete wall",            true],
    ["Land_Mil_WallBig_4m_F",        "military wall",            true],
    ["Land_Cargo20_military_green_F","container",                true],
    ["Land_BagBunker_Small_F",       "bunker",                   true],
    ["Land_Wall_Tin_4",              "tin wall",                 true],
    ["Land_New_WiredFence_5m_F",     "wire fence",               false],
    ["Land_W_sharpRock_spike",       "rock object",              true],
    ["Land_BluntRock_wallH",         "rock wall object",         true],
    ["Land_t_FicusB2s_F",            "tree",                     false],
    ["Land_b_ficusC2d_F",            "bush",                     false],
    ["B_MRAP_01_F",                  "vehicle",                  false],
    ["Land_Pier_F",                  "pier (out of scope target, logged only)", false]
    // RHS: add here, e.g. ["<class>", "RHS house", true],
    // CUP: add here
    // 3CB: add here
]
