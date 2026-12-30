---
type: Specification
title: Story coverage
description: "Which user stories cover each requirement of arma-grappling-hook, the share of stories by kind, and the gaps."
status: stable
generated: { by: "claude-code/writer", at: 2026-11-01T21:45:00+01:00 }
verified: [{ by: "human:casvanluijtelaar", at: 2026-11-01T21:52:53+01:00 }]
---

# Story coverage

Every functional requirement in `spec/client-requirements.md` and every non-functional requirement in `spec/06-non-functional-requirements.md`, with the stories whose `requirements` list names it. A story covers a requirement when one of its acceptance criteria checks it.

## Stories by kind

| Kind | Stories | Share |
|---|---|---|
| feature | 35 | 44% |
| error | 11 | 14% |
| mistake | 10 | 13% |
| system fail | 16 | 20% |
| malicious intent | 7 | 9% |
| **all** | **79** | |

Deprecated stories, US-077 and US-079, are counted in none of these tables. 44 of 79 stories (56%) are errors, mistakes, system fails or malicious intent. Most of the system fails come from the failure modes players report for other rope mods (`research/03-player-complaints.md`): F1 falls (US-048), F2 movement-mod conflicts (US-051), F3 and F4 Linux servers (US-056), F5 missing actions (US-052, US-053), F6 remote-execution filters (US-054), F7 leaking helper objects (US-055), F9 desync (US-057), F10 broken ropes (US-050), F11 performance (US-065).

## Requirement to stories

| Requirement | Stories |
|---|---|
| GEN-01 | US-033, US-046, US-056, US-075 |
| GEN-02 | US-012 |
| GEN-03 | US-063, US-081 |
| GEN-04 | US-063, US-081 |
| ITM-01 | US-005, US-038 |
| ITM-02 | US-015 |
| ITM-03 | US-015, US-038 |
| ITM-04 | US-028, US-078 |
| THR-01 | US-001, US-042, US-044 |
| THR-02 | US-001, US-061 |
| THR-03 | US-016, US-058 |
| GL-01 | US-002, US-042 |
| GL-02 | US-002, US-016 |
| GUN-01 | US-003 |
| GUN-02 | US-003 |
| GUN-03 | US-078 |
| GUN-04 | US-017 |
| GUN-06 | US-003, US-018, US-042 |
| GUN-07 | US-003 |
| PLC-01 | US-005, US-027 |
| PLC-02 | US-005, US-011 |
| ROPE-01 | US-001, US-069, US-080 |
| ROPE-02 | US-015, US-018, US-061 |
| ROPE-03 | US-025 |
| ROPE-04 | US-011, US-019, US-034, US-036 |
| ROPE-05 | US-011, US-013, US-030 |
| ROPE-06 | US-032 |
| ROPE-07 | US-050 |
| ROPE-08 | US-055 |
| ROPE-09 | US-068 |
| ROPE-10 | US-016, US-069, US-083 |
| ROPE-11 | US-002, US-016, US-017, US-030, US-076 |
| CLB-01 | US-005, US-006 |
| CLB-02 | US-009, US-064, US-067, US-070 |
| CLB-03 | US-008 |
| CLB-04 | US-003, US-012, US-022, US-042, US-066, US-067 |
| CLB-05 | US-020, US-021 |
| CLB-06 | US-007, US-023, US-083 |
| CLB-07 | US-024, US-080 |
| CLB-08 | US-023, US-071, US-080 |
| CLB-09 | US-008 |
| CLB-10 | US-020, US-032, US-048, US-051, US-072, US-074 |
| CLB-11 | US-014, US-066, US-071 |
| CLB-12 | US-014, US-067, US-070, US-071 |
| CLB-13 | US-069, US-072, US-083 |
| CLB-14 | US-066, US-067, US-069, US-070, US-071, US-072, US-074, US-080 |
| CLB-15 | US-070, US-071, US-073, US-080 |
| CLB-16 | US-048, US-069, US-072, US-080 |
| RET-01 | US-010, US-016, US-078 |
| RET-02 | US-026, US-034 |
| SIG-01 | US-013 |
| FB-01 | US-001, US-016, US-025, US-076 |
| FB-02 | US-001, US-016, US-017 |
| FB-03 | US-019, US-022, US-023, US-026, US-027, US-060, US-071 |
| FB-04 | US-059, US-067 |
| CTL-01 | US-006, US-007, US-009, US-014, US-059 |
| CTL-02 | US-007, US-009, US-010, US-014, US-016, US-071 |
| CTL-03 | US-019, US-046, US-052, US-053 |
| MP-01 | US-030, US-068, US-069, US-083 |
| MP-02 | US-029 |
| MP-03 | US-011, US-031 |
| MP-04 | US-034, US-036, US-045 |
| MP-05 | US-048, US-054 |
| MP-06 | US-057, US-066, US-067, US-070, US-074 |
| MSN-01 | US-037, US-039 |
| MSN-02 | US-040, US-041, US-045, US-060 |
| MSN-03 | US-039 |
| CFG-01 | US-042 |
| CFG-02 | US-035, US-043 |
| CFG-03 | US-037, US-040, US-042, US-047 |
| CMP-01 | US-021, US-033, US-044, US-055, US-058 |
| CMP-02 | US-044, US-062 |
| CMP-03 | none: deferred to later versions (DEF-01) |
| CMP-04 | US-033 |
| CMP-05 | US-033 |
| CMP-06 | US-051 |
| DOC-01 | US-054, US-062 |
| DOC-02 | US-059, US-063 |
| DOC-03 | US-081 |
| DOC-04 | US-082 |
| AUTH-01 | US-034 |
| AUTH-02 | US-034 |
| AUTH-03 | US-034, US-061, US-073 |
| AUTH-04 | US-036 |
| AUTH-05 | US-045 |
| AUTH-06 | US-036, US-066, US-073 |
| AUTH-07 | US-054 |
| AUTH-08 | US-035 |
| AUTH-09 | US-034, US-047 |
| PERF-01 | US-065, US-068 |
| PERF-02 | US-065, US-068, US-076 |
| PERF-03 | US-057 |
| PERF-04 | US-065 |
| PERF-05 | US-065, US-068 |
| PERF-06 | US-065 |
| PERF-07 | US-047 |
| PERF-08 | US-027 |
| PLAT-01 | US-046, US-075 |
| PLAT-02 | US-056 |
| PLAT-03 | US-056 |
| PLAT-04 | US-056 |
| PLAT-05 | US-065 |
| PLAT-06 | US-033 |
| PLAT-07 | US-033 |
| PLAT-08 | US-030 |
| PLAT-09 | US-029, US-031 |

## Gaps

- **CMP-03** has no story. It is deferred to later versions as DEF-01, and its story returns when that work is planned.
- **GEN-02** is covered only through the values it chooses: US-012 checks the climbing cost; no story can check "milsim first" as such.
- **GEN-04** is covered by US-063, a release check of names and pictures, not a game check.
- **AUTH-06** is covered by one criterion of US-036 ("never moved onto the rope, not even for a moment"), one of US-066 (no machine draws the rope through hands beyond the granted range) and US-073, whose client moves its player beyond the reach of the rope and asks to step off where the server finds no top.
- **PLAT-05** (headless clients) is covered by one criterion of US-065.
