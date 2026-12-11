# multitasking

同时开好几个 Claude Code 窗口时用的几个命令，打包成一个 plugin（`multitasking`）。

## 安装

```bash
git clone https://github.com/daigo616-zjl/multitasking.git
cd multitasking
claude plugin marketplace add "$(pwd)" --scope user
claude plugin install multitasking@multitasking --scope user
```

装完后开新会话，或者在已有会话里 `/reload-plugins`。仓库就是插件本体，改完文件后重开会话或 `/reload-plugins` 即可生效，不用重装。

## 命令

### `/multitasking:plain` — 说人话

把上一条回答压缩成一眼能拍板的人话：一句话结论 + 最多 3 条短句，120 词以内，不堆术语。

也可以直接说：`说人话`、`简单说`、`别整术语`、`太绕了`。

### `/multitasking:catchup` — 我切回来了，现在啥情况

总结这个窗口自你上条消息以来的全部进展（含 `git status` / 最近提交），并给每个待拍板事项一份能直接决定的执行摘要：背景、选项及代价、建议和理由。只能手动触发，避免误用。

输出结构：

```markdown
**结论**：一句话说清现在到哪一步了

**发生了什么**
- 3–5 条，人话，重要的在前

**现在状态**
已完成 / 进行中 / 卡在哪

**需要你拍板**
1. 要决定的事
   - 背景：为什么重要
   - 选项：A …（代价 …）/ B …（代价 …）
   - 我建议：选 X，因为 …

**下一步**
你说"继续"时我会做的事
```

### `/multitasking:code-review-expert` — 提交前或开 PR 前，让资深工程师过一遍

只能手动调用，不会自动触发。审当前 git 改动（含暂存和未跟踪文件），按 P0–P3 分级汇报：架构 / SOLID 违规、死代码和删除计划、安全与并发风险（注入、越权、密钥泄漏、竞态、TOCTOU）、错误处理和性能、边界条件。每条问题都落到 `path:line` 并给出具体触发场景；默认只审不改，问过你之后才动手。

厂商自上游 [`sanyuan0704/sanyuan-skills`](https://github.com/sanyuan0704/sanyuan-skills)，源码在本仓库 `skills/code-review-expert/` 下，可直接改。改动汇总见 [该 skill 的 README](skills/code-review-expert/README.md)。

它的 checklist 和 `deep-review` 有部分重叠，但两者是独立的命令，各自手动调用，互不触发：`code-review-expert` 不跑代码，只按 checklist 快速出结论；`deep-review` 不套 checklist，只证明安全事实并验证每条发现。想先快扫再深审就依次跑两个，想省事就只跑一个。

> 注意：Claude Code 已内置 `/code-review`，两者都审同一个 diff 时会给出重叠结论，同一次改动跑一个就行。

### `/multitasking:deep-review` — 不敢信这个改动，深审一遍

只能手动调用。和 `code-review-expert` 是两个独立命令，互不调用：想先快扫就先快扫，想直接深审就直接深审，两个都跑也随你。适合发版前、或你自己都觉得有坑的小 diff——那种 grep 看着没问题、但你心里没底的改动。

它不问「代码写得好不好」，只问两件事：这个改动**为什么是安全的**，以及**它会在哪里坏掉**。

1. 先找出「安全只因为这一个事实」，按证据阶梯往上推：只是声称 → 引到 `file:line` → 推演走不通 → 写脚本调真实代码跑通 → 在跑起来的应用里复现。推不到第 3 级就标 `unproven`，并说清什么能证明它。
2. 再派审查者去攻破。每条问题必须附命令和真实输出，跑不出来的直接丢掉。加 `--deep` 才并发多派（用当前会话的模型，新上下文 + 不同切入问题保证独立，最少 2 个），默认单线程更快。
3. 复审时每条命令重跑一遍，只留跑得出的，合并同根因。如果某条发现和「安全事实」冲突，必须说清是谁错了——这个冲突通常是整份审查里最值钱的产出。
4. 项目根本跑不起来（没测试、没构建、没解释器）时直接报 `blocked` 停下，不会退化成「读一遍然后写份像模像样的报告」。

来源是 [`cursor/plugins`](https://github.com/cursor/plugins/tree/main/pstack/skills) 里的 `blast-radius` 和 `interrogate` 合并改写（该仓库无 LICENSE 文件，上游原文只作参考）。改动汇总见 [该 skill 的 README](skills/deep-review/README.md)。

### `/multitasking:verify-after-build` — 开发完，验收一下

开发完成后手动调用，不会自动触发。它会运行项目已有的代码检查和相关测试，用 Playwright 浏览器操作真实页面走受影响的流程，再从改动推导人容易漏测的边界场景，最后给一个 `PASS` / `FAIL` / `BLOCKED` / `INCONCLUSIVE` 的结论。证据默认存到 `D:\verification-artifacts\<项目>\<时间戳>`。加上「发现问题就修并复测」可让这次运行包含修复。

需要 Playwright MCP 才能点页面；没有时退回项目自带的预览入口，并在报告里说明。

> 同一个 skill 也能给 Codex 用：安装或更新时，从仓库根目录运行以下 PowerShell 命令。
>
> ```powershell
> $skillPath = Join-Path $env:USERPROFILE '.codex\skills\verify-after-build'
> New-Item -ItemType Directory -Path $skillPath -Force | Out-Null
> Copy-Item -Path '.\skills\verify-after-build\*' -Destination $skillPath -Recurse -Force
> ```

## 目录结构

```
.claude-plugin/
  plugin.json        # 插件清单
  marketplace.json   # 单插件本地市场，指向 ./
skills/
  plain/SKILL.md
  catchup/SKILL.md
  verify-after-build/SKILL.md
  code-review-expert/
    SKILL.md
    README.md
    agents/agent.yaml
    references/*.md
  deep-review/
    SKILL.md
    README.md
```

注意：插件提供的命令带插件名前缀，所以是 `/multitasking:plain`、`/multitasking:catchup`、`/multitasking:verify-after-build`、`/multitasking:code-review-expert`、`/multitasking:deep-review`。想省前缀，把 `skills/` 下的目录直接放进 `~/.claude/skills/` 即可变成裸 `/plain`、`/catchup`、`/verify-after-build`、`/code-review-expert`、`/deep-review`。
