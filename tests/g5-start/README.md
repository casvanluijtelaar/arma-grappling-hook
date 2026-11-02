# G5 start

The mission of gate G5 (`spec/07-tech-stack.md`, section 5). A dedicated server loads it with the mod and CBA, with and without ACE, and one game client joins it, started as a player starts the game, so a warning box would show. Each game client reports to the server that it is in with the mod loaded; the server logs `AGH_CHECK|g5-server-loaded` and `AGH_CHECK|g5-clients-in`.

`harness/gates.ps1 -Gate G5` runs it and then reads every machine's log: the gate fails on a `Warning Message` line (the text of a warning box) or on any warning or error line that names the mod.
