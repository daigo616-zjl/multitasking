# Derive cases from the change

Start with what the feature promises at each transition. Consider the state immediately before the trigger, the in-flight state, and what must hold after success, failure, cancellation or retry. Follow affected callers, queries, and shared or persisted data. For ordinary changes, choose about two to four relevant edge cases beyond the happy path. Follow the risk further when failures could lose data, duplicate a write, show stale state or leave a task stuck.

| Change signal | Candidate to derive and verify |
| --- | --- |
| Form, validation or parsing | Test at the actual length or range limit and just beyond it. If normalization matters, try a value that becomes empty or equivalent after trimming. Check the feedback and what gets stored. |
| Save, delete or retry | Double-click while pending, or retry after a response is lost in the test harness. Reopen or reload and check that the final state is correct and the write appears once. |
| Search, autosave or dependent requests | Change selection from A to B while A is in flight. If the harness can delay A until after B completes, check that A cannot replace the current result. |
| Loading, error or recovery UI | Start with empty data or use a controlled failure. Check the message, what happened to edits or unsaved input, and whether the offered recovery can succeed. |
| Routing, dialog, or keyboard support | Exercise the relevant entry point, such as a deep link, keyboard action, back button or refresh. Check focus, restored state and whether an incomplete action took effect. |
| Role or integration-dependent behavior | Use the project's seeded role or simulated service response. Verify the documented UI state or recovery and whether the app recorded any unintended action. |

For each selected case, record the precondition, trigger, observable expectation and evidence. Prefer cases where the likely failure would survive a superficial click-through. Use deterministic delays, seeds or existing fixtures where the project supports them. If a necessary state cannot be reached, record which prerequisite is missing. If the expected behavior is unspecified, record the observation and the unresolved decision.
