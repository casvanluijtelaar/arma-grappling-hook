---
type: Research
title: "Mod test: an optional ACE addon on a server without ACE"
description: "Starts a dedicated server and a client without ACE, once with an addon that requires ace_main without skipWhenMissingDependencies and once with it set, and records whether the server starts, what it logs and what the client sees."
status: draft
generated: { by: "claude-code/research", at: 2026-10-30T23:55:00+01:00 }
sources:
  - { id: r09, resource: "research/09-cba-and-ace.md", read: 2026-10-30 }
---

# Mod test: an optional ACE addon on a server without ACE

Settles the `(unconfirmed)` claim in section 10 of `research/09-cba-and-ace.md`[^r09] (CMP-01, CMP-05, US-033):

1. An addon whose `requiredAddons[]` names `ace_main`, without `skipWhenMissingDependencies`, raises a missing-addon error when ACE is absent. Whether that error stops a dedicated server from starting, or only warns, is unknown.
2. With `skipWhenMissingDependencies = 1` the same addon is skipped with only an RPT line, and the server starts cleanly (wiki, since 2.14).

## Record

- Game version of server and client (`productVersion`), date.
- Mods: CBA_A3 (v3.19.0 at the time of writing) and the test mod below. ACE3 is **not** loaded, except in step 5.
- Setup: dedicated server (`arma3server_x64.exe`) and one client, as in `research/tests/hook-projectile/README.md`.

## The test mod

Pack each folder under `addons/` to its own PBO (HEMTT, Addon Builder or any PBO packer; record which):

- `@aght_t09_noskip/addons/aght_t09_noskip.pbo`: requires `ace_main`, no skip.
- `@aght_t09_skip/addons/aght_t09_skip.pbo`: requires `ace_main`, `skipWhenMissingDependencies = 1`.

Each defines one hidden marker class (`AGHT_t09_noskip_marker`, `AGHT_t09_skip_marker`) so its presence can be checked.

## Steps

1. Run N: start the dedicated server with `-mod=@CBA_A3;@aght_t09_noskip` and a mission on VR. Note whether the process keeps running, whether the mission loads, and copy the server RPT.
2. Join with a client loaded the same way. Note any pop-up on the client's start and on join. In the debug console: `isClass (configFile >> "CfgPatches" >> "aght_t09_noskip")` and `isClass (configFile >> "CfgVehicles" >> "AGHT_t09_noskip_marker")`.
3. Run S: same with `@aght_t09_skip` instead. Same checks with the `skip` names.
4. Run SN: both test mods together, to see that one bad addon is enough to cause the run N result.
5. Run SA: `@aght_t09_skip` with ACE3 (v3.21.2) loaded; the addon and its marker should load.

## Expected

- Run N: the RPT logs that `aght_t09_noskip` requires `ace_main`, which is missing. The open point is whether the server stops or carries on; either is a result.
- Run S: the server starts, the RPT has one line about skipping `aght_t09_skip`, and both `isClass` checks return `false` on server and client. No pop-up.
- Run SA: both `isClass` checks return `true`.

## Result

(blank until run)

| Field | Value |
|---|---|
| Date | |
| Game version | |
| Mods and versions | |
| Packer used | |
| Run N: server starts? RPT lines | |
| Run N: client pop-up? | |
| Run S | |
| Run SN | |
| Run SA | |

[^r09]: research/09-cba-and-ace.md
