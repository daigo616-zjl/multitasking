# Deep review

A deep review of a change before it ships, built from two upstream skills in [`cursor/plugins`](https://github.com/cursor/plugins/tree/main/pstack/skills) (no license file in that repo — treat the upstream text as reference, not as vendored code):

- **`blast-radius`** — find the one fact the change is safe because of, and prove it by running code.
- **`interrogate`** — adversarial reviewers try to break the change; only findings proven by a run survive.

Merged because they answer two halves of one question and cross-check each other: if Stage 1 proves the safety fact and a reviewer's finding contradicts it, one of them is wrong, and that contradiction is the most useful output either skill produces alone.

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
| 1 Safety fact | The single fact safety depends on, pushed down a 5-step evidence ladder | `blast-radius` |
| 2 Attack | Reviewers break it; every finding needs a command and its output | `interrogate` |
| 3 Verify | Rerun every finding, drop the unproven, reconcile with Stage 1 | `interrogate` |
| 4 Report | Safety fact, verified findings, cleared, dropped, merge gate | rewritten |

## What changed from upstream

- **No model selection.** Upstream picks runners from `~/.cursor/rules/pstack-models.mdc` across vendors. Here reviewers run on this session's model — `Agent` with no model override. Independence is from a fresh context and a different opening question, two reviewers minimum. Acknowledged cost: same model means correlated blind spots.
- **No `arena` dependency.** `interrogate` outsourced fan-out, worktree isolation and rerun-verification to `arena`'s Phase A/B/F. Those are inlined here; `arena`'s cross-judge and graft phases were never used and are absent.
- **No `principle-*` / `unslop` references.** The points that mattered are inline.
- **Severity unified.** Upstream had three incompatible schemes (P0–P3, violates-intent, likelihood × cost). This uses P0–P3 plus likelihood and cost per finding.
- **Blocked instead of degrading.** Without a runnable project the skill reports blocked and stops, rather than producing a plausible writeup — the exact failure both upstream skills warn about.

## Relationship to `code-review-expert`

Two separate skills, each invoked by the user when they want it; neither calls the other.

- `code-review-expert` — minutes, reads the diff, applies checklists, no execution. Cheap and broad.
- `deep-review` — tens of minutes, proves the safety fact and every finding by running code, can come back blocked. Narrow and proven.

Pick by what you need: a quick sweep or a proof you can act on. If you run both, they overlap — each reports things the other also finds, and the quick pass's unproven hits are not findings until deep review reproduces them.
