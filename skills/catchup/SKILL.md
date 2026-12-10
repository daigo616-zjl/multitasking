---
name: catchup
description: Catch the user up on everything in this window since their last message, with an exec summary for any action items so they can make a call.
disable-model-invocation: true
---

# Catchup

The user runs several Claude Code windows in parallel and has just switched back to this one. They need, fast and in plain words: what happened, where things stand, and anything waiting on them — with enough context to decide.

## Gather

- Re-read this window's conversation: everything the assistant did since the user's previous message (not counting this command).
- If the current directory is a git repo, run `git status --short` and `git log --oneline -10` to confirm what actually changed on disk.
- Do not invent progress. If something is unclear, say "不确定" and what you would check.
- If nothing happened since the user's previous message, say so in one line instead of padding.

## Output

**结论**：<one line — where things stand right now>

**发生了什么**
- <3–5 bullets, plain language, most important first>

**现在状态**
<1–2 lines: done / in progress / blocked, and on what>

**需要你拍板**
<For each item (1–3 max):>
1. <the decision, one line>
   - 背景：<why it matters, one line>
   - 选项：A …（代价 …）/ B …（代价 …）
   - 我建议：<option>，因为 <reason>

<If nothing needs the user: "没有——目前不需要你做什么，我继续推进就行。">

**下一步**
<the default action if the user says "继续">

## Rules

- Plain words; no jargon dumps. Keep code, paths and command names verbatim.
- Cap prose at ~200 words (~350 Chinese characters). One line per bullet.
- Every action item gets a real exec summary: what it is, why it matters, options with costs, and your recommendation with a reason.
- This window only. Do not summarize other windows or sessions.
- Match the user's language; translate the labels if the user is not writing in Chinese.
