@{
    Milestone = 'M00'
    Missions  = @(
        @{
            Mission    = 'missions\m00-let-go'
            CeilingSec = 900
            Checks     = @('CTL-01-keys', 'CTL-01-defaults', 'CTL-01-hold', 'US-009-1', 'US-009-1-freed', 'US-009-2', 'US-064-1', 'US-064-2', 'CLB-02-velocity')
            # Checks that run only with other players watching.
            MultiplayerOnly = @()
            # On a dedicated server, the machines each of these checks must log a line from.
            MultiplayerMachines = @{ 'US-009-1-freed' = @('p1', 'p2', 'p3') }
            Runs       = @(
                @{ Name = 'sp-cba';            Args = @('-Setup', 'sp', '-Mods', 'cba') }
                @{ Name = 'sp-cba-ace';        Args = @('-Setup', 'sp', '-Mods', 'cba,ace') }
                @{ Name = 'dedicated-cba';     Args = @('-Setup', 'dedicated', '-Clients', '2', '-LateClients', '1', '-HeadlessClients', '1', '-Mods', 'cba') }
                @{ Name = 'dedicated-cba-ace'; Args = @('-Setup', 'dedicated', '-Clients', '2', '-LateClients', '1', '-HeadlessClients', '1', '-Mods', 'cba,ace') }
            )
        }
    )
}
