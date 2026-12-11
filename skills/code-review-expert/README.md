# Code Review Expert

Structured code review with a senior engineer lens: SOLID and architecture, dead code and removal planning, security and reliability, code quality.

Vendored from [`sanyuan0704/sanyuan-skills`](https://github.com/sanyuan0704/sanyuan-skills) (`skills/code-review-expert`) and adapted to this plugin: Claude Code resource links, `path:line` anchors, failure scenarios required per finding, and a handoff to `verify-after-build`.

## Usage

```
/multitasking:code-review-expert
```

Manual invocation only (`disable-model-invocation: true`) — the model will not load it on its own from phrases like "review my changes"; type the command.

Reviews the current git changes by default. Give it a commit range, branch, PR number or path to scope it.

## Flow

1. **Preflight** — scope via `git status` / `git diff`, plus staged and untracked files
2. **SOLID + architecture** — SRP / OCP / LSP / ISP / DIP, commons smells
3. **Removal candidates** — safe-delete-now vs defer-with-plan
4. **Security scan** — injection, auth gaps, secrets, race conditions, crypto
5. **Code quality** — error handling, performance, boundary conditions
6. **Output** — findings by severity P0–P3, each with a concrete failure scenario
7. **Confirmation** — ask before implementing any fix

## Severity

| Level | Name | Action |
|-------|------|--------|
| P0 | Critical | Must block merge |
| P1 | High | Should fix before merge |
| P2 | Medium | Fix or create follow-up |
| P3 | Low | Optional improvement |

## Structure

```
code-review-expert/
├── SKILL.md                     # Main skill definition
├── agents/
│   └── agent.yaml               # Upstream agent interface (provenance)
└── references/
    ├── solid-checklist.md       # SOLID smell prompts
    ├── security-checklist.md    # Security & reliability
    ├── code-quality-checklist.md # Error, perf, boundaries
    └── removal-plan.md          # Deletion planning template
```

## Relationship to the built-in review commands and `deep-review`

Claude Code already ships `/code-review` (diff/PR review, effort levels, `--comment` / `--fix`). This skill is the older, checklist-driven version and keeps its own severity vocabulary (P0–P3) and removal-plan template. Use one at a time; they will produce overlapping findings if run back to back.

`/deep-review` runs this skill's checklists as its Stage 1, then proves or kills every finding by running code. Use this one alone when minutes matter and you will not act on unproven findings; when you will act, start here and hand off to `/deep-review` with these findings as its candidate list.

## License

MIT (upstream).
