---
type: Documentation
title: Research prompts
description: "The three prompts of Step 1 for this mod: plan the research, carry it out, and find the holes."
status: stable
generated: { by: "claude-code/writer", at: 2026-10-30T23:45:00+01:00 }
---

# Research prompts

Step 1 of the method, adapted to arma-grappling-hook. Run the three prompts in order, in one fresh session started in the repository root, on the strongest model. Send one, read what comes back, then send the next.

- After prompt 1, answer what the session asks before it starts.
- After prompt 3, answer the open questions in `research/02-gaps.md`. The spec in Step 2 is written from `spec/client-requirements.md`, the gaps file and those answers.
- Writing the spec, `spec/07-tech-stack.md` included, is Step 2 and runs in its own session.
- Once the spec is written, every research file gets `status: stable`. New research goes into a new dated file.

## Prompt 1: plan the research

> You are doing research for this repository. Read CLAUDE.md first. We are going to build arma-grappling-hook, an Arma 3 multiplayer mod that adds grappling hooks and climbable ropes for milsim units. The requirements are in @spec/client-requirements.md and the user stories in `spec/stories/`. Read them first. The spec we write later has to fill the holes in them.
>
> Do not research yet. Write a research plan to `research/00-plan.md`. It lists the topics, the questions each topic has to answer, and the output file for each topic. Cover at least these:
>
> - The predecessor, Advanced Grappling (Steam Workshop 3123207499): what it did, and every complaint in its comments. Steam removed the item for a content guidelines violation; find out what can cause that.
> - Every Arma 3 mod and system that competes with or overlaps this one: rappelling, fast-roping, rope and climbing mods, ACE3's rope features, and movement mods. For each one: what it does, how it behaves in multiplayer, its dependencies and its license.
> - What players complain about in those mods: Workshop comments, Bohemia forums, Reddit, GitHub issues. I want the failure modes, especially in multiplayer and on dedicated servers.
> - The Arma 3 engine: rope simulation, the rope and physics commands, attaching players to objects, animations for climbing and hanging, locality and synchronisation in multiplayer, join in progress, how a mod detects an edge a hook can catch, and the limits on how many ropes a server handles.
> - The mod ecosystem: CBA settings and keybinds, ACE3 interaction, unconscious state and aimed throwing, animated throw mods, and how RHS, CUP and 3CB 40mm launchers and buildings are configured.
> - Real equipment: grappling hooks, rope lengths and weights, 40mm and pneumatic grapple launchers, and powered rope ascenders. These give us milsim defaults for ranges, lengths, weights and speeds.
> - The rules: the APL-SA license, Bohemia's terms for Arma 3 mods, the Steam Workshop content guidelines, and the license of any work we might reuse.
>
> For each topic, name the verification gate: what source a claim has to trace back to before it counts. For engine behaviour that is the Bohemia Interactive wiki page for the command, or a test. For a mod it is its own repository or documentation. For a license or a rule it is the text itself, not a summary.
>
> Write every file in `research/` as an OKF v0.2 concept of type `Research`, with a `title`, a one-sentence `description` and `generated`. Keep `research/index.md` with one line per file.
>
> Then list what you need from me before you start. Ask rather than guess.

## Prompt 2: carry it out

> Carry out the research plan, one topic at a time. Write each topic to its own markdown file in `research/`, as the plan says.
>
> Rules for every file:
>
> - Every claim carries a footnote whose label is the `id` of an entry in the file's `sources` list. Each entry gives that `id`, the source's URL as `resource` and the date you read it as `read`. Mark anything you could not verify at the source as unverified.
> - Look facts up. Do not answer from memory. Mods, engine commands and their multiplayer behaviour change.
> - Read for consequences, not for background. For every finding, say what it forces into the mod: a requirement, a rule, a setting, a limit, an error case or a multiplayer constraint.
> - For the engine, say what each limit means for our requirements, by ID. Name every requirement the engine makes hard or impossible.
> - For the overlapping mods, say what each one does better than the others, what it does badly, and what players say about it in their own words.
> - Collect the mistakes players make with these mods and the ways the mods fail them. We will check our user stories against that list.
> - For real equipment, propose a default value with its source for every range, length, weight and speed that CFG-01 names.
>
> After each topic, check the file against its gate in the plan before you move on. Mark each topic done in the plan as you go.
>
> Finish with `research/01-best-of-breed.md`: a table of features where each row says which mod we borrow from, which we reject, and why.

## Prompt 3: find the holes

> Compare `spec/client-requirements.md` and the user stories with the research. Do not write the spec yet. Write `research/02-gaps.md` with three sections:
>
> 1. **Holes.** Every place where the requirements leave a decision open that the research shows matters. For each one, what other mods do, what the engine allows, and what you recommend.
> 2. **Conflicts.** Every place where a requirement conflicts with the engine, with a license or platform rule, with what players expect, or with another requirement. Name the requirement IDs.
> 3. **Open questions for me.** Each one with a recommendation and a reason, so I can answer yes or change it.
>
> Also list the proposed defaults for every value CFG-01 names, each with its source.
