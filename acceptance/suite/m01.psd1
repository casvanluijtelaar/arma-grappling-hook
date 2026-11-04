@{
    Milestone = 'M01'
    # Each mission, the checks it holds and the cases it can run alone (acceptance\README.md, "Cases").
    Missions  = @(
        @{ Mission = 'missions\m01-throws'; CeilingSec = 900
           Cases = @('ground', 'container20', 'container40', 'cncwall', 'milwall', 'house02', 'house01', 'stonehouse', 'shop', 'hq', 'patrol', 'cargotower', 'rockwall', 'monolith',
                     'face', 'slope', 'pitched', 'mrap', 'truck', 'person', 'ficus', 'pine', 'bushficus', 'nerium', 'wiredfence', 'wirefence')
           Checks = @('THR-01', 'US-001-1', 'US-001-2', 'US-001-3', 'US-001-4', 'US-025-1', 'US-025-2', 'US-025-3', 'US-025-3-spk03', 'FB-01', 'FB-02', 'ROPE-02') }
        @{ Mission = 'missions\m01-reach'; CeilingSec = 300; Cases = @()
           Checks = @('THR-01', 'ROPE-02') }
        @{ Mission = 'missions\m01-forged'; CeilingSec = 400; Cases = @()
           Checks = @('US-061-1', 'US-061-2', 'US-061-3', 'US-061-4', 'AUTH-03-malformed', 'AUTH-03-logged') }
    )
    # Each run and the checks its setup is needed for (acceptance\README.md, "Which setup each check needs").
    Runs      = @(
        @{ Name = 'sp-cba'; Args = @('-Setup', 'sp', '-Mods', 'cba')
           Checks = @('THR-01', 'US-001-1', 'US-001-2', 'US-001-3', 'US-001-4', 'US-025-1', 'US-025-2', 'US-025-3', 'US-025-3-spk03', 'FB-01', 'FB-02', 'ROPE-02') }
        @{ Name = 'sp-cba-ace'; Args = @('-Setup', 'sp', '-Mods', 'cba,ace')
           Checks = @() }
        @{ Name = 'dedicated-cba'; Args = @('-Setup', 'dedicated', '-Clients', '2', '-LateClients', '1', '-HeadlessClients', '1', '-Mods', 'cba')
           Checks = @('US-001-2', 'US-025-3', 'US-025-3-spk03', 'US-061-1', 'US-061-2', 'US-061-3', 'US-061-4', 'AUTH-03-malformed', 'AUTH-03-logged') }
        @{ Name = 'dedicated-cba-ace'; Args = @('-Setup', 'dedicated', '-Clients', '2', '-LateClients', '1', '-HeadlessClients', '1', '-Mods', 'cba,ace')
           Checks = @() }
    )
    # On a dedicated server, the machines each of these checks must log a line from.
    MultiplayerMachines = @{ 'US-001-2' = @('p1', 'p2', 'p3') }
    # Checks the runner judges from the log: the lines matching Pattern in a mission's result.txt number exactly what
    # the mission's first line matching Expected gives.
    LogChecks = @{ 'AUTH-03-logged' = @{ Pattern = 'AGH\|refused\|agh_fnc_srvLanding\|'; Expected = 'AGH_INFO\|AUTH-03-expected\|(\d+)' } }
    # -Quick: these runs, with their checks.
    Quick     = @('sp-cba')
}
