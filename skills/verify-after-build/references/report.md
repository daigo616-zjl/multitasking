# Verification evidence and verdict

Use `D:\verification-artifacts\<project>\<run-id>` by default, or another local D-drive directory supplied by the user. Use a filesystem-safe project name and a unique run ID beginning with the local date and time, such as `2026-12-11_153042-a3e91b`. Choose a fresh directory on collision. Put `report.md`, screenshots, relevant browser logs and command output there. Omit or redact credentials, session tokens and sensitive fixture data from the saved evidence.

Include the following in the report.

- Scope, revision or working-tree state, intended target and how its build and test data were identified.
- Static checks and automated tests with command, working directory, outcome, exit status when available, and linked output where useful.
- Browser cases with entry point, precondition, action, expected and observed results, and links to screenshots, traces or logs as available. Record any simulated dependency and gaps in evidence.
- Findings with reproduction steps and impact. Note baseline failures only when evidence supports the distinction. Record any authorized fixes and their reruns.
- Required cases that were blocked or inconclusive, including the specific missing prerequisite or unresolved assertion. Record what was cleaned up and whether cleanup completed.

| Outcome | Meaning |
| --- | --- |
| `FAIL` | A required check or scenario produced a confirmed failure. |
| `BLOCKED` | A missing prerequisite prevented a required check or scenario from running. |
| `INCONCLUSIVE` | A required check was attempted without enough evidence, or scope review could not identify an applicable check. |
| `PASS` | Evidence supports the result for every applicable check required by the stated scope, and at least one applicable check ran. |

Choose the first matching overall outcome in table order and still list every individual result. If the project has no web surface or a check does not apply, label it N/A with the reason. If no applicable check yielded a result, report the missing prerequisite or evidence. Link the saved report from the chat response.
