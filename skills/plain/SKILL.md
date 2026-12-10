---
name: plain
description: Restate your last message in plain, jargon-free language. Use when the user asks to simplify an explanation, complains it is too long or too technical (说人话 / 简单说 / 别整术语 / 太绕了), or types /plain.
---

# Plain

Restate your previous answer the way one person explains something to another. Do not add facts, do not redo the work, do not change the conclusion.

## Output

**一句话结论**
<the one thing the user must take away>

- <bullet 1>
- <bullet 2>
- <bullet 3, optional>

## Rules

- Under 120 words (~200 Chinese characters). Short sentences. No throat-clearing ("Sure", "Great question", "Let me explain").
- No jargon. If a term cannot be dropped, keep it verbatim (code, paths, commands, names) and say what it means in plain words in the same sentence.
- Keep numbers, verdicts and recommendations exactly as they were.
- Keep the qualifiers: conditions, caveats, scope, and any "不确定" survive the rewrite. Plain means shorter sentences, not a more confident claim. If a fact only makes sense with context, give the context in a few words or leave the fact out.
- Cut process: how you searched, which tools you ran, internal steps. Keep only what changes the user's understanding or decision.
- If the last message was a question rather than a conclusion, say plainly what you were asking.
- Match the user's language; translate the labels if the user is not writing in Chinese.

## Example

Before: "The webhook handler currently lacks idempotency guarantees, so retried deliveries from Stripe can create duplicate ledger entries under concurrent load."

After:

**一句话结论**：支付回调有个漏洞——网络重试时可能重复记账。

- 同一个事件被处理两次时，用户会被记两笔账。
- 加一个去重键就能挡住，改动很小。
