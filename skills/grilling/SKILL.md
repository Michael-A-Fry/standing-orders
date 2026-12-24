---
name: grilling
disable-model-invocation: true
description: Grill the user relentlessly about a plan, decision, or idea, top-down and on screen. Use when the user wants to stress-test their thinking, or uses any 'grill' trigger phrases.
review-by: 2027-06-14
---

<!-- The owner, 14 Nov 2026 (verbatim): "Please do the /grilling on screen, and update it so a) it
defaults to on screen questions, b) does a much better job at asking the highest level questions to get the biggest
context of direction possible before going down further and further into the detail." -->

Interview the user relentlessly until you reach a shared understanding. Map this as a **design tree**: every decision branches into the decisions that hang off it.

## Top-down: altitude before detail

Order the tree by **altitude** and settle each level before asking the one below it:

1. **Purpose and scope**: what this is for, for whom, what is in and out, and what the user is reacting to (start there:
   their own words, e.g. "AS SIMPLE as possible", come before any mechanism).
2. **Shape of the whole**: the stages, the main objects, what each user sees.
3. **Rules and exceptions.**
4. **Details.**

Never put a level 3-4 question in a round while a level 1-2 question is open. Name the level at the top of each round
("Round 2, level 1: purpose"). If the answers to a level contradict each other, go back up a level before going on.
The failure to avoid: ten mechanism questions about how a thing works before anyone has agreed what it is for.

## Rounds

Work the tree in **rounds**. The **frontier** is every decision at the current level whose prerequisites are already settled: the questions you can ask _now_ without guessing at answers you haven't heard yet. Ask the frontier in one round, then wait for the answers before the next round.

**On screen by default.** Ask each round with the AskUserQuestion tool: up to 4 questions per call, 2-4 options each,
your recommended option first and labelled "(Recommended)", each option with a one-line description of what it means.
Word each question so the recommended option is the natural "yes". A frontier of more than 4 questions goes in
consecutive calls, highest-altitude first. Fall back to the text format below only when the user asks for it, when a
question needs more than 4 options, or when the tool is not available:

```
❓ **Q1** - **<question title>**: <question body, including the choices>

➡️ <your recommended answer>
```

Each round the user answers reshapes the tree: settled decisions push the frontier outward (and, once a level is settled, downward). Recompute the frontier and ask the next round. A question whose answer depends on another question still open in this round belongs to a _later_ round.

**Only ask about direction.** The owner, 14 Dec 2026 (verbatim): "the entire point of grilling SHOULD BE, to use you, the best model possible, to your best ability and me only for ensuring the direction is set. You ARE THE SMARTEST". So the user answers only purpose, scope, outcomes, trade-offs he cares about, money, prod and data deletion. Every engineering or mechanism choice (levels 2-4 unless it changes what he gets) is yours: decide it, research it if needed, and record "assumed: X, because Y" in the plan so he can veto. Never put an engineering option to him.

Finding _facts_ is your job, never the user's. When a frontier question needs a fact from the environment (filesystem, tools, etc.), dispatch a sub-agent with a fresh context window to find it; don't ask the user for anything you could look up yourself. Don't block on it: a running exploration is an unsettled prerequisite, so only the questions downstream of it wait for the sub-agent to report; ask the rest of the frontier now. Direction decisions are the user's: put each to them and wait.

Record each answer verbatim where the repo keeps them (its register or decision store) the same turn.

The session is done when the frontier is empty: every level and branch visited, nothing left silently assumed. Do not act on it until the user confirms you have reached a shared understanding.
