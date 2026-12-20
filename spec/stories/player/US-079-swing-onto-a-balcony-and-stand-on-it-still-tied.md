---
type: User Story
id: US-079
role: player
title: Swing onto a balcony and stand on it, still tied
kind: feature
requirements: [CLB-16, CLB-08, CLB-14, CLB-15, CLB-07, GUN-02, ROPE-01, AUTH-06]
status: deprecated
description: "As a player on a rope, I want to stand up on a balcony or a ledge my swing or climb puts my feet on, still tied to the rope, so that I am on my feet at once and can walk, climb on again or let go."
generated: { by: "claude-code/backend", at: 2026-12-18T21:00:00+01:00 }
---

# US-079 Swing onto a balcony and stand on it, still tied

This story is deprecated. A climber whose feet come down on solid ground is off the rope, as at the rope's foot, and the rope stays where it was, free (CLB-16, US-080). This is the user's decision of 2026-12-20 (`human:casvanluijtelaar`), after standing on a balcony still tied behaved sketchily in M17's G7 check: "when landing on a flat surface, even when not at the bottom of the rope, I should get off the rope just like the normal bottom of the rope behavior. the rope should of course stay where it was. there should be no ore code for staying attached to a rkpe when not climbing." The criteria below are kept as the story was written and are tested by nothing.

As a player on a rope, I want to stand up on a balcony or a ledge my swing or climb puts my feet on, still tied to the rope, so that I am on my feet at once and can walk, climb on again or let go.

## Acceptance criteria

1. Given I hang on a rope beside a balcony, when I walk the wall toward it and push off so that my swing puts my feet down on its floor, then I stand up on it, on my feet, with the rope still tied at my hip, and I do not slide, jitter or hang half through the floor.
2. The same holds when I climb down or slide onto a ledge or a lower roof the rope passes, and when I swing in through an opening onto the floor beyond it; where there is room for a crouch but not for standing, such as under a low overhang, I end crouched.
3. On my feet there, I walk, crouch, switch weapons and shoot as without a rope, and every player sees the rope run from the edge above to my hip and the rest of it hang on below.
4. When I walk away from the edge, the rope holds me back at the length I had above my hip, and when I step off the balcony, it catches me there, unhurt, and I hang on it and can climb up or down.
5. At the edge, climb up or climb down puts me back on the rope and takes me up or down; "Get on rope" puts me back on it too; let go leaves me standing and the rope free.
6. Climb over, chosen while my feet are within the reach of the balcony's edge, still steps me off the rope onto it, free of the rope (CLB-15).
7. Where there is no room for a crouch above a surface, such as a sill under a window, I stay on the rope and swing and climb past it as before.
8. Reaching the ground at the foot of the rope ends my climb as always, and the rope is free.
9. The same holds on every rope, thrown, fired, placed, put up in the editor or by Zeus, and on a dedicated server, which holds me to the length I am tied at within its tolerance.
