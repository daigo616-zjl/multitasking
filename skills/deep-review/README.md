# Deep review

A deep review of a change before it ships, built from two upstream skills in [`cursor/plugins`](https://github.com/cursor/plugins/tree/main/pstack/skills) (no license file in that repo — treat the upstream text as reference, not as vendored code):

- **`blast-radius`** — find the one fact the change is safe because of, and prove it by running code.
- **`interrogate`** — adversarial reviewers try to break the change; only findings proven by a run survive.

Merged because they answer two halves of one question and cross-check each other: if Stage 2 proves the safety fact and a reviewer's finding contradicts it, one of them is wrong, and that contradiction is the most useful output either skill produces alone.

The pipeline now also starts with `code-review-expert`'s checklist pass, so the fast pass feeds the deep pass instead of being an alternative to it.

## Usage

```
/multitasking:deep-review
/multitasking:deep-review --deep      # fan out to independent reviewers
/multitasking:deep-review <ref>..<ref>
```

Manual invocation only. Reviews the branch diff from its merge base through the working tree unless you scope it.

## Structure

| Stage | Does | From |
|---|---|---|
| 0 Frame | Scope and one-sentence intent | both |
| 1 Quick pass | Checklists produce an unverified candidate list | `code-review-expert` |
| 2 Safety fact | The single fact safety depends on, pushed down a 5-step evidence ladder | `blast-radius` |
| 3 Attack | Reviewers break it, starting from the candidates; every finding needs a command and its output | `interrogate` |
| 4 Verify | Rerun every finding, drop the unproven, reconcile with Stage 2 | `interrogate` |
| 5 Report | Quick-pass survival rate, safety fact, verified findings, cleared, dropped, merge gate | rewritten |

## Why quick pass first

- **Aiming.** The checklists say where to look; the safety fact says what to prove. A suspect list from the quick pass tells the deep pass which safety facts actually matter, so it does not guess.
- **Cheap coverage.** Applying three checklists to a diff costs minutes. Finding every failure by execution alone would either miss categories or cost hours.
- **Separation of proof from suspicion.** The quick pass is explicitly unverified and the report shows how many candidates died. That keeps a checklist hit from being read as a finding.

Skipping the quick pass is allowed when the user already ran `code-review-expert` this session — its findings become the candidate list. Running both separately is not: the checklists get applied twice and the same suspects get counted twice.

## What changed from upstream

- **No model selection.** Upstream picks runners from `~/.cursor/rules/pstack-models.mdc` across vendors. Here reviewers run on this session's model — `Agent` with no model override. Independence is from a fresh context and a different opening question, two reviewers minimum. Acknowledged cost: same model means correlated blind spots.
- **No `arena` dependency.** `interrogate` outsourced fan-out, worktree isolation and rerun-verification to `arena`'s Phase A/B/F. Those are inlined here; `arena`'s cross-judge and graft phases were never used and are absent.
- **No `principle-*` / `unslop` references.** The points that mattered are inline.
- **Severity unified.** Upstream had three incompatible schemes (P0–P3, violates-intent, likelihood × cost). This uses P0–P3 plus likelihood and cost per finding.
- **Blocked instead of degrading.** Without a runnable project the skill reports blocked and stops, rather than producing a plausible writeup — the exact failure both upstream skills warn about.

## Relationship to `code-review-expert`

`code-review-expert` is now this skill's Stage 1. Use it alone only when minutes matter and you will not act on unproven findings; otherwise `/deep-review` covers it and goes further.
