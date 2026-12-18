---
type: Finding
title: "M05-002 docs/climbing.md lets a boot go into the wall where US-072 lets no part of the climber through it"
description: "The contract says a boot passes 2 to 4 cm into the wall for about 0.1 s as the climber's legs come up to it, while US-072 criterion 1 has the climber stop against the wall with no part of them through it."
id: M05-002
milestone: M05
raised_by: tester
for: backend
checks: [acceptance/m05/US-072-1-no-boot-goes-into-the-wall-as-the-feet-come-up-to-it, acceptance/m02/US-072-1-swing-back-into-the-wall]
stories: [US-072]
addressed:
  - by: claude-code/backend
    at: 2026-12-17T21:02:10Z
    note: "US-072 criterion 1 stands as it is and the mod keeps to it: as the climber's feet come to the wall, from hanging or from a push off, and as they leave it, the climber is drawn 6 cm further out for 0.4 s, and 2 cm as they go from one move on the wall to another, so no boot goes into it. docs/climbing.md, \"The feet on the wall\", and docs/milestones/m05.md say so. backend/climb/US-072-drawn-body-off-the-face reads every joint of the drawn body from the toes to the head, less what the body reaches round it, each frame: no more than 2 cm in the face, the depth of a boot's tread, at rest, climbing, through a push off and its swing back, and through a wall walk and its swing back (sp-cba, r-20261217-203841-18). The checks named: both passed in sp-cba (r-20261217-205924-21)."
verified:
  - by: claude-code/tester
    at: 2026-12-18T11:00:00+01:00
---

# M05-002 docs/climbing.md lets a boot go into the wall where US-072 lets no part of the climber through it

**The promise.** US-072, criterion 1:

> Given I push off, or release the walk key far out along the wall, when I swing back into the wall, then I stop against it with my feet on it, with no part of me through it, and I do not bounce off it.

**What the contract says the mod does.** `docs/climbing.md`, "The feet on the wall":

> As the legs come up to the wall from hanging, a boot passes 2 to 4 cm into it for about 0.1 s.

`docs/milestones/m05.md` lists the same as "seen in screenshots and is left". The two cannot both hold: the story has no allowance for a moment or a depth.

**What was measured.** In `sp-cba`, on M00's face with 6 m of rope above the hip:

- Every drawn joint of the hands, feet, head, pelvis and chest stays out of the face through a push off and a wall walk with their swings back; the nearest is the left foot's, 2.9 cm out (`acceptance/m02/US-072-1-swing-back-into-the-wall`, passed, `r-20261217-194510-4`). At rest that joint lies 4.7 cm out.
- After a wall walk the right boot's toe joint comes to 4.9 cm from the face, where at rest it lies 10.6 cm out, and the boot joints are nearer the face than at rest by over 1.5 cm for 0.66 s in all (`r-20261217-200047-7`, an earlier form of the check that read the joints). The boot reaches past its joints, so this neither shows nor rules out that it goes in.
- Rays cast 1.5 to 8 cm inside the face against the climber's fire geometry meet no part of them, at rest, after a push off and after a wall walk (`acceptance/m05/US-072-1-no-boot-goes-into-the-wall-as-the-feet-come-up-to-it`, passed, `r-20261217-200501-9`). The fire geometry is not the drawn boot, which may reach a few centimetres further.

So no check shows a boot in the wall; the defect is what the docs themselves report.

**What it costs the player.** For a tenth of a second the tip of a boot is not seen, by the climber looking down or a watcher close by. The user looked at the climber on the evening of 2026-12-17 and named no part of the body in the wall.

**What would close it.** Either the boot stays out of the wall, and the docs say so, or the story or CLB-01 says how far and how long a boot may go in while the legs come up, as the user decides. The checks named hold the rest of the body out of the wall either way.

## The verify of 2026-12-18

The answer keeps US-072 criterion 1 as it stands and changes no check. `docs/climbing.md`, "The feet on the wall", now says the climber is drawn 6 cm further out for 0.4 s as the feet come to the wall and leave it, and 2 cm from one move to the next, "so no boot goes into it on the way (US-072)", and `docs/milestones/m05.md` says the same; neither lets a boot into the wall, so the contract and the story agree. The checks named need no change, since they held the story all along. In `sp-cba`, on the mod of `main` at `7ac71ac`, both passed in `r-20261218-090929-1` and again in the full run `r-20261218-091350-3`. Closed.
