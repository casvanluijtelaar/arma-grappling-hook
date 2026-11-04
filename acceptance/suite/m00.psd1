@{
    Milestone = 'M00'
    # Each mission, the checks it holds and the cases it can run alone (acceptance\README.md, "Cases").
    Missions  = @(
        @{ Mission = 'missions\m00-keys';   CeilingSec = 300; Cases = @('key')
           Checks = @('CTL-01-keys', 'CTL-01-defaults', 'CTL-01-hold', 'US-009-1', 'US-009-1-freed') }
        @{ Mission = 'missions\m00-let-go'; CeilingSec = 300; Cases = @('top', 'down', 'up')
           Checks = @('US-009-1', 'US-009-1-freed', 'CLB-02-velocity', 'MP-01-drawn') }
        @{ Mission = 'missions\m00-falls';  CeilingSec = 600; Cases = @('2', '3', '5', '8', '10', '15', '8x10')
           Checks = @('US-009-1', 'US-009-1-freed', 'US-009-2', 'US-064-1', 'US-064-2') }
    )
    # Each run and the checks its setup is needed for (acceptance\README.md, "Which setup each check needs"). A check
    # may name cases, "<check>#<case>". -Full runs every check of every mission in every run.
    Runs      = @(
        @{ Name = 'sp-cba'; Args = @('-Setup', 'sp', '-Mods', 'cba')
           Checks = @('CTL-01-keys', 'CTL-01-defaults', 'CTL-01-hold', 'US-009-1', 'US-009-1-freed', 'US-009-2', 'US-064-1', 'US-064-2', 'CLB-02-velocity') }
        @{ Name = 'sp-cba-ace'; Args = @('-Setup', 'sp', '-Mods', 'cba,ace')
           Checks = @('US-009-2', 'US-064-1', 'US-064-2') }
        @{ Name = 'dedicated-cba'; Args = @('-Setup', 'dedicated', '-Clients', '2', '-LateClients', '1', '-HeadlessClients', '1', '-Mods', 'cba')
           Checks = @('US-009-1-freed#top', 'US-009-1-freed#down', 'US-009-1-freed#up', 'MP-01-drawn') }
        @{ Name = 'dedicated-cba-ace'; Args = @('-Setup', 'dedicated', '-Clients', '2', '-LateClients', '1', '-HeadlessClients', '1', '-Mods', 'cba,ace')
           Checks = @() }
    )
    # On a dedicated server, the machines each of these checks must log a line from.
    MultiplayerMachines = @{ 'US-009-1-freed' = @('p1', 'p2', 'p3'); 'MP-01-drawn' = @('p1', 'p2', 'p3') }
    # -Quick: these runs, with their checks.
    Quick     = @('sp-cba')
}
