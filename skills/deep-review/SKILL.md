---
name: deep-review
description: Deep review of a change before it ships. Runs a fast checklist pass first, then proves the safety fact, then attacks it with independent reviewers where every finding must be shown by a run. Use for "deep review", "what could this break", "I don't trust this diff".
disable-model-invocation: true
---

# Deep review

Run only on explicit invocation. Report findings; do not apply fixes unless the user asks in this run.

This is one pipeline, not a choice: a quick pass finds suspects cheaply, then the deep pass proves or kills them. Skipping the quick pass aims the deep work at the wrong places. Stopping at the quick pass leaves every finding unproven. Run both, in this order.

This review exists because a writeup that sounds right is worthless: it reads as convincing whether or not it is true. So nothing here counts until it has been run. A finding without a command and its output is not a finding. A safety claim without evidence past "I read the code" is not a claim.

Scope: what the user names. Otherwise the branch diff from its merge base with the base branch, through the working tree — committed, staged and untracked.

## Stage 0 — Frame

- State the scope in one line: base revision, head revision, and whether uncommitted work is included.
- Restate the intent in one sentence, from the request, the commits and the PR description. If the intent is unclear, ask instead of guessing — every finding is judged against the intent.
- List what the change adds, modifies and deletes, including what the diff does not spell out (renamed behavior, changed defaults, dropped fallbacks).

## Stage 1 — Quick pass (minutes)

Read the diff and apply the checklists in `../code-review-expert/references/`:

- `solid-checklist.md` — responsibility, coupling, extension points
- `security-checklist.md` — injection, authz, secrets, races, TOCTOU
- `code-quality-checklist.md` — error handling, performance, boundaries

Do not run code in this stage. The goal is coverage, not proof.

Produce a candidate list. Each candidate gets:

- `path:line`
- the rule or smell it breaks
- a one-line trigger — the input or state that would expose it
- a provisional P0–P3

Mark the whole list **unverified**. These are suspects, not findings. Expect most of them to die in Stage 4; a checklist hit that survives is the exception, not the rule.

If the user already ran `code-review-expert` in this session, take its findings as the candidate list instead of redoing the pass, and say so.

## Stage 2 — Find the safety fact, then prove it

Most changes that look risky are safe because of a single fact, for example "this path only drops already-dead cache entries". Find that fact. If it holds, most of the alarming cases clear at once. Spend the time here, not on a long list of maybes.

Push each fact the change's safety depends on as far down this ladder as is cheap, and say where it stopped:

1. **Asserted.** You said so. Worth nothing on its own.
2. **Cited.** A real `file:line`, or the library's own source at its pinned version.
3. **Reasoned.** You walked the failure step by step and it does not reach.
4. **Ran.** A script or test that calls the real code and fails loudly if you are wrong.
5. **Reproduced.** Shown in the running app.

Step 4 is usually one small script importing the same dependency the app ships, calling the exact function you are worried about.

Look where search stops:

- Read the source of the library you call, at the version actually pinned, plus any local patch.
- Follow what a symbol search misses: the JSON an API returns, a DB column, a wire format, another language reading the same bytes, a feature flag, code three hops downstream.
- Work out when things run: event loop ordering, teardown and unmount, retries, cancellation.
- A search that finds nothing is an answer — cite it as one.

If you cannot get the fact to step 3 or better, write **unproven** and say what would prove it.

## Stage 3 — Attack it

Run this stage yourself in the default mode. Run it as a fan-out when the user passes `--deep`, or when the diff is large enough that one reader cannot hold it.

Fan-out rules:

- Spawn reviewers with `Agent`, `subagent_type: "general-purpose"`, and no model override — they run on this session's model. Do not select models; there is nothing to choose between here.
- Independence comes from a fresh context, not a different model. Give each reviewer the scope, the intent, the candidate list and a different opening question, so they do not all walk the same path. Two reviewers minimum.
- Reviewers that write repro scripts get `isolation: "worktree"`, so their scratch files never touch the working tree.
- Send them in one message so they run concurrently.

Reviewer brief:

> Break this change. The candidate list you were given is unproven — treat each entry as a lead, not a finding, and add angles it misses. Prove each finding with a run against the real code — a failing test, a repro script, or command output showing wrong behavior. Report each finding with a title, the exact command, the output it printed, and the output the intent requires. Leave out anything you did not run: style, naming, structure, and risks that need a future change to matter. No findings is a valid result.

A reviewer that cannot run code has nothing to report — stop that reviewer rather than let it substitute reading for running.

## Stage 4 — Verify, drop, reconcile

- Rerun every finding's command yourself, whether it came from the quick pass or a reviewer. Keep it only if the output shows the failure. Drop the rest and count them.
- Merge findings that share a root cause into one.
- **Reconcile against Stage 2.** If a verified finding contradicts the safety fact, one of them is wrong. Say which, and prove it. This contradiction is the most valuable thing the review can produce — do not paper over it by listing both.
- When the change cannot be run at all — no test runner, no build, no interpreter for the language — report **blocked** and stop. Do not degrade into a read-only writeup; that is the failure mode this skill exists to avoid.

## Stage 5 — Report

```markdown
## Deep review

**Scope**: <base> → <head>, plus N uncommitted files
**Intent**: <the one-sentence restatement>

### Quick pass
<N candidates (P0: _, P1: _, P2: _, P3: _), M survived verification>

### The safety fact
<the fact, where it stopped on the ladder (1–5), and its proof — command and output>
<"unproven" plus what would prove it, when it did not reach 3>

### Verified findings
1. **P1** — <what breaks, in one line>  [quick pass | reviewer]
   - Where: `path:line`
   - Trigger: <the inputs or state that cause it>
   - Proof: `<command>` → <the output that shows it>
   - Likelihood: <real chance> · Cost if it happens: <what the user loses>
   - Fix: <the smallest change that removes it>

### Reconciled with the safety fact
<conflicts and how they resolved, or "none">

### Cleared
<what was checked and is fine, with the reason — short bullets>

### Dropped
<count and why — e.g. "9 quick-pass candidates: reproduced nothing, 2 reviewer leads: needed a future change to matter">

### Before you merge
<the cheapest test or repro that catches the real bug — include the script>
```

Severity:

| Level | Meaning |
|---|---|
| **P0** | Breaks the intent or loses data. Must not merge. |
| **P1** | Real failure on a realistic input. Fix before merge. |
| **P2** | Fails on a narrow but reachable input. Fix or follow up. |
| **P3** | Worth knowing, not blocking. |

Use severity, likelihood and cost together. A P1 that needs an impossible input is not a P1 — say so or drop it.

After the report, ask whether to fix. If the user wants fixes verified in the same run, hand off to `/multitasking:verify-after-build` with the affected journeys as the scope. Never edit before the user confirms.

## Relationship to `code-review-expert`

Deep review runs that skill's checklist pass as Stage 1, then keeps going where the fast pass stops: proving, dropping, and attacking. Running both separately would apply the same checklists twice and then count the same suspects twice.

Use `code-review-expert` alone only when minutes matter and you will not act on unproven findings.
