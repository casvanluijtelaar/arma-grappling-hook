---
okf_version: "0.2"
title: Specification
description: "What the mod must do: requirements, roles, user stories and the contract the code is held to."
---

# Specification

* [Client requirements](client-requirements.md) - The product requirements for arma-grappling-hook: what the mod does, for whom, and the behaviour it must show, with an ID per requirement.
* [Overview and scope](01-overview-and-scope.md) - What arma-grappling-hook is, who it serves, what the first version includes and leaves out, how the spec is laid out and which words it uses with a fixed meaning.
* [Domain model](02-domain-model.md) - The things arma-grappling-hook is made of, which machine owns each, the state machines of the rope, the hook and the player on a rope, and the grapple gun.
* [Processes](03-processes.md) - Every process of arma-grappling-hook end to end, throw, fire, where a hook holds and how its rope is laid, place, get on, climb, climb over, let go, retrieve, pick up, join in progress, disconnect, respawn, editor and Zeus, naming the machine for each step, what the server checks and what each player sees.
* [Functional requirements](04-functional-requirements.md) - Every functional requirement of arma-grappling-hook stated precisely, with the values, defaults, refusals and hints it fixes, keyed by the IDs in client-requirements.md.
* [Integrations](05-integrations.md) - How arma-grappling-hook uses CBA, which it requires, how it uses ACE3 when present without failing when absent, how it works with Animated Grenade Throwing, and how it stays out of Enhanced Movement Rework's way.
* [Non-functional requirements](06-non-functional-requirements.md) - The non-functional requirements of arma-grappling-hook: server authority and anti-cheat, multiplayer performance and the cost of a rope, and the platforms it runs on, Linux dedicated servers included.
* [Tech stack](07-tech-stack.md) - The engineering principles of arma-grappling-hook, the stack with looked-up versions and the machine it runs on, the build and the gates, the source code folders, the contract the code and the acceptance suite are held to, how checks run on Shakedown, how each choice serves each principle, and the alternatives rejected.
* [Open questions](08-open-questions.md) - The decisions the spec of arma-grappling-hook leaves open, each with what waits on it, the options, a recommendation and the reason for it.
* [Roles](roles/) - one Role concept per kind of player or admin the mod serves/
* [User stories](stories/) - one User Story concept per file, in a folder per role, and the story coverage/
