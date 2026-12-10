# multitasking

同时开好几个 Claude Code 窗口时用的两个命令，打包成一个 plugin（`multitasking`）。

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

## 目录结构

```
.claude-plugin/
  plugin.json        # 插件清单
  marketplace.json   # 单插件本地市场，指向 ./
skills/
  plain/SKILL.md
  catchup/SKILL.md
```

注意：插件提供的命令带插件名前缀，所以是 `/multitasking:plain`、`/multitasking:catchup`。想省前缀，把 `skills/` 下的两个目录直接放进 `~/.claude/skills/` 即可变成裸 `/plain`、`/catchup`。
