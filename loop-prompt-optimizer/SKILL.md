---
name: loop-prompt-optimizer
description: >-
  Convert a drafted prompt into a loop-optimized prompt built around an explicit
  `/goal` block — objective stated as an observable terminal state, verifiable
  success criteria, and stop conditions — so an agent can run it in a
  self-correcting iterative loop. Use whenever the user has a draft prompt,
  instruction, or task description they want to refine, rewrite, tighten, or
  "make loopable" / "agent-ready"; mentions optimizing a prompt for looping or
  iteration; asks to add a goal, success criteria, or terminal/stop condition;
  or is preparing a prompt for Codex / OpenAI Codex / the codex CLI / AGENTS.md
  (apply a hard 4,000-character cap). Trigger even when the user just pastes a
  prompt and says "optimize this", "make this better for an agent", or "add a
  /goal". This rewrites the *text of a prompt*; it does not schedule recurring
  runs (that's the `loop` skill).
---

# Loop Prompt Optimizer

Take a drafted prompt and rewrite it so an agent can execute it as a **self-correcting loop**: act, verify against explicit criteria, re-diagnose on failure, and stop at a clearly defined terminal state. Every output is anchored by a `/goal` block that states what "done" means in observable terms.

A draft like *"clean up the flaky tests"* never terminates — there's no definition of done, no verification step, and no exit. The same intent, expressed as a loop with a `/goal`, gives the agent a target to drive toward and a reason to stop. That conversion is this skill's whole job.

## Why these pieces matter (don't skip them)

Agentic loops succeed or fail on a few properties. Bake all of them into every rewrite, and understand *why* each one earns its place:

- **An observable terminal state.** The agent must know exactly when it's done. "Improve the code" can loop forever; "`pytest tests/` exits 0 with no skipped tests" cannot. If the draft's objective isn't observable, make it observable.
- **Self-verification inside the loop.** The agent must check its own work against the criteria *before* declaring success — otherwise it claims victory prematurely. The criteria exist so verification is mechanical, not a vibe.
- **Re-diagnosis on failure.** Each failed pass should change the approach, not retry the same losing move. State this explicitly; it's the difference between a loop and a stuck record.
- **Carried state.** Progress must compound across passes. A running scratch list of "tried X → failed because Y" stops the agent from re-deriving dead ends.
- **A bounded, graceful exit.** Define *both* terminal states: SUCCESS (criteria verified) and BLOCKED (N non-progressing attempts or a hard blocker → stop and report). Without the give-up branch, a loop spins forever on the impossible.
- **One objective per loop.** Looping wants a single terminal condition. If the draft has several goals, sequence them inside one loop or recommend splitting into separate prompts.

## Output format

Produce the rewritten prompt in this shape. The `/goal` block always comes first and is non-negotiable — it's the spine the loop hangs from.

```
/goal <one line: the objective as an observable terminal state>

Success criteria — DONE only when all of these are objectively true:
- <verifiable check>
- <verifiable check>

Stop conditions:
- SUCCESS: all success criteria verified true → report what was done.
- BLOCKED: after <N> non-progressing attempts, or if <hard blocker> → stop and
  report the specific blocker, the diagnoses tried, and the closest result reached.

## Context
<facts, inputs, file paths, constraints the loop actually needs — no filler>

## Loop
Repeat until a stop condition is hit:
1. Act — <the concrete attempt at the goal>.
2. Verify — check the result against each success criterion above; observe, don't assume.
3. If any criterion fails — diagnose the specific cause, change the approach (do not
   re-run the same failing attempt), and add the finding to a scratch list so the next
   pass builds on this one.

## Report
On SUCCESS: <what to deliver / output>.
On BLOCKED: the blocker, what was tried, and the closest partial result.
```

Keep section names (`/goal`, `## Context`, `## Loop`, `## Report`) stable so outputs are predictable and skimmable. Drop a section only when it would be genuinely empty (e.g., no extra context to give).

## Procedure

1. **Read the draft for intent.** Identify the implicit objective, any stated success criteria or constraints, the inputs/context, and the target agent. Pull these from the surrounding conversation too, not just the pasted text.
2. **Make the goal observable.** Convert the objective into a terminal state that can be checked. If the draft gives no way to verify done, infer concrete criteria from context — and **surface that inference as an assumption** rather than silently inventing requirements.
3. **Decide the target(s) and how many versions.** Is this for **Codex**, a general/Claude agent, or several at once (see Codex mode below)? One version or many? Codex versions get the leaner template and the 4,000-character cap; others don't.
4. **Restructure into the template.** `/goal` → context → loop → report. Make every action concrete and every success criterion mechanically verifiable. Cut anything that doesn't help the agent reach or recognize the terminal state.
5. **Add the exit branches.** Always include both SUCCESS and BLOCKED stop conditions with a real attempt bound (a number or a named hard blocker), so the loop can't run forever.
6. **Enforce the budget on Codex version(s) only.** For each Codex-targeted version, count characters and compress until ≤ 4,000 (procedure below). Leave non-Codex versions uncapped.
7. **Return it.** Put each rewritten prompt in its own fenced block so it's copy-pasteable; when there are multiple, label them by target. Then add a short note: what changed, any assumptions you made, and — for each Codex version — its final character count.

### Before you return it: a quick self-check

Run the output past this list — these are the pieces that most often go missing, and the ones that separate a real loop prompt from a reworded one:

- The objective sits in a literal `/goal` line (not "Goal:" or "# Objective"), one per version.
- Every success criterion is mechanically checkable — a command, a count, an observable state — not a judgment call.
- Both exits are present: a SUCCESS condition **and** a BLOCKED branch bounded by a number or a named hard blocker.
- The whole rewritten prompt — `/goal` through Report — sits in one copy-pasteable fenced block (one per version).
- For each Codex version: you actually ran `count_chars.sh`, it's ≤ 4,000, and you reported the number (don't assume it fits — verify and state it).
- You didn't over-template a genuinely single-shot ask, and any criterion the user didn't state is flagged as an assumption, not smuggled in.

## Codex mode: the 4,000-character cap

The cap binds **a Codex-targeted version of the prompt — not the skill's whole output.** Any version meant for Codex is **≤ 4,000 characters, hard limit.** Treat that as a real constraint to engineer against, not a target to drift past. Three shapes come up:

- **Codex only.** The request is for a loop/`goal` prompt for Codex and nothing else → produce one prompt, capped at 4,000.
- **Multiple versions, Codex among them.** The request wants several variants (say, one for Codex and one for Claude Code / a general agent) → produce each, but the cap applies **only to the Codex-labeled version(s)**. The others are uncapped and can be as rich as the task warrants. Run the character check on the Codex version(s) only.
- **No Codex.** No Codex signal → standard mode, no cap anywhere.

When you emit more than one version, **label each unambiguously** so it's clear which cap is in force — e.g. a `### For Codex (≤ 4,000 chars)` heading and a `### For Claude Code / general` heading — and don't let the uncapped version's richness leak into the Codex one.

**Treat it as Codex when** the user says so ("this is for Codex", "for the codex CLI", "Codex prompt", "a Codex version"), or the draft/target names OpenAI Codex, the `codex` CLI, or `AGENTS.md`, or the draft carries a marker like `[codex]` / `target: codex`. When the signal is genuinely ambiguous, default to the standard (uncapped) format and say you didn't apply the cap — don't guess Codex and silently truncate. (Offering a Codex variant when you're unsure is fine; silently capping everything is not.)

**Stay under budget without gutting the prompt.** Characters are scarce, so spend them on structure, not prose:

- Keep, in priority order: the `/goal` line, the success criteria, the stop conditions, then the loop steps. These are the machinery — protect them.
- Trim first from: background prose, restated context the agent can see for itself, examples, hedging, and adjectives. Compress full sentences into terse imperatives ("Run X. If it fails, do Y.").
- If still over after trimming fat, *reduce scope* — fewer criteria, a tighter goal — rather than deleting the loop or the exit branches. A smaller well-formed loop beats a big malformed one.

**Verify the count deterministically** — eyeballing 4,000 characters is unreliable. Write each Codex version to a file and run the bundled script (skip non-Codex versions — they have no budget):

```bash
<skill-folder>/scripts/count_chars.sh /tmp/codex_prompt.txt
```

It prints `OK: <n> / 4000` (and exits 0) or `OVER: <n> / 4000` (and exits 1). Loop on it: while it reports OVER, compress and re-check. Report the final count to the user.

## Quality bar / common pitfalls

- **A goal you can't check isn't a goal.** "Make it robust", "improve performance", "handle edge cases" give the loop nothing to verify against. Push each one to something observable ("p95 latency < 200ms on the benchmark", "these 4 inputs no longer error").
- **Don't smuggle in requirements.** If you infer criteria the user never stated, label them as assumptions so they can correct you.
- **Keep the give-up branch honest.** BLOCKED should name a real bound (attempt count, a dependency you can't change) — not "until you feel stuck".
- **Don't over-template a tiny ask.** A one-line, single-shot request ("rename this variable") doesn't need a loop. Say so and hand back the lightly-cleaned prompt rather than forcing scaffolding onto it.
- **Preserve the user's actual intent.** You're sharpening their prompt, not replacing the task with one that's easier to verify.

## Example (standard mode)

**Draft in:** *"Look at our flaky integration tests and try to fix them. They fail randomly on CI."*

**Rewritten out:**

```
/goal The integration suite passes reliably — `npm run test:integration` green 20 runs in a row.

Success criteria — DONE only when all of these are objectively true:
- `npm run test:integration` passes 20 consecutive local runs with no retries.
- No test was disabled, skipped, or had its assertions weakened to pass.
- Each fixed flake has an identified root cause (race, shared state, timing, etc.).

Stop conditions:
- SUCCESS: 20/20 green → report each flake's root cause and fix.
- BLOCKED: after 5 non-progressing attempts on one test, or if a flake is rooted in
  CI infra you can't change → stop and report the test, the diagnosis, and what you tried.

## Context
- Suite: `npm run test:integration`, tests in `tests/integration/`.
- Failures are intermittent and seen on CI; reproduce locally by running the suite in a loop.

## Loop
Repeat until a stop condition is hit:
1. Act — run the suite in a loop until a test fails; capture the test, seed, and stack trace.
2. Verify — re-run that test 20×; fix the root cause; re-run 20× to confirm it's stable.
3. If it still fails — diagnose deeper (logging, isolation), change approach, and record the
   finding so you don't repeat it.

## Report
On SUCCESS: the flaky tests, each root cause, and the fix.
On BLOCKED: the blocking test, diagnoses tried, and the closest stable state reached.
```

**What changed:** turned an open-ended ask into an observable terminal state (20 green runs), added verifiable criteria that block the obvious cheat (skipping tests), and gave the loop both exits. *Assumption:* "reliable" = 20 consecutive passes — adjust if your bar differs.

## More examples

For a fuller before/after set — including a **Codex 4K** rewrite with its character count — read `references/examples.md`.
