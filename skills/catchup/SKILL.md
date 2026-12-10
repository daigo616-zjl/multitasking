---
name: catchup
description: Catch the user up on everything in this window since their last message, with an exec summary for any action items so they can make a call.
disable-model-invocation: true
---

# Catchup

The user runs several Claude Code windows in parallel and has just switched back to this one. They need, fast and in plain words: what happened, where things stand, and anything waiting on them — with enough context to decide.

## Gather

- Re-read this window's conversation: everything the assistant did since the user's previous message (not counting this command). System notifications and subagent reports are not the user's messages; count them as material, not as things they have seen.
- Keep this turn read-only: do not change code, start an app or job, or post anything just to fill the reply.
- If the current directory is a git repo, run `git status --short` and `git log --oneline -10` to confirm what actually changed on disk.
- Check each number you will show against the facts it comes from, and say so when you correct one.
- Do not invent progress. If something is unclear, say "不确定" and what you would check.
- If nothing happened since the user's previous message, say so in one line instead of padding.
- An action item is a call only the user can make: a product choice, an approval, an irreversible action, or access you lack. Report every one you find — old ones still waiting, and new ones — never cap the list and never invent one to fill it. Work you can still do yourself is not an action item.

## Output

**结论**：<one short line — the reply's very first sentence. Say where things stand and name what is waiting on the user, or say nothing is. If nothing happened and nothing waits on the user, say so here and stop.>

**发生了什么**
- <3–5 bullets, plain language, most important first. Say what changed for the user, not how you did it ("测试过了", not "CI 绿了"). Each bullet must read true on its own; name any bug found and fixed. Never mark something done that still waits on the user.>

**现在状态**
<1–2 lines: done / in progress / blocked, and on what>

**需要你拍板**
<One bullet per call; when several items share one call (say, three PRs awaiting merge), write the call and your pick once and then one bullet per item, riskiest first. For each item:>
1. <the decision, one line — what you want the user to do (approve / pick / merge), plus the PR, issue or agent name or number it is about>
   - 背景：<what it changes for the user, one line>
   - 选项：A …（代价 …）/ B …（代价 …）
   - 我建议：<option>，因为 <reason>
   - 风险：<always give it, even "低——只是换了颜色"; say what waiting costs only if it is more than a delay>

<If nothing needs the user: "没有——目前不需要你做什么，我继续推进就行。">

**下一步**
<the default action if the user says "继续"; work you can still do yourself goes here, never in 需要你拍板>

## Rules

- Plain words; no jargon dumps. Keep code, paths and command names verbatim.
- Use `/plain`'s voice: plain words, short sentences, no jargon, one human catching up another. Say "测试过了", not "CI 绿了". Leave out hashes, file paths, commands and test counts unless the user needs one to act. Call a PR, branch, or agent by a name the user would know.
- Spend words on the calls, not the story. 结论 and 发生了什么 together stay under ~200 words (~350 Chinese characters); shorter when less happened. Give each action item ~40 words. Never cut an item or shrink it below what the user needs to decide just to hit a count — no "3 items" in place of the list.
- Every action item gets a real exec summary: what it is, what it changes for the user, options with costs, risk, and your recommendation with a reason.
- This window only. Do not summarize other windows or sessions.
- Match the user's language; translate the labels if the user is not writing in Chinese.
