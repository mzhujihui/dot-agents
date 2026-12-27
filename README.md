# Personal AI Agents Assets (`dot-agents`)

跨设备、多 AI 终端共享的个人全局工程规则与多 Agent 协作资产库（适用于 Claude Code、Codex、Gemini CLI / Antigravity、Orca 等工具）。

## 目录说明

- [`AGENTS.md`](./AGENTS.md)：统一全局工程规则唯一真源（含大白话汇报、警惕“高频税”、规则与 Skill 职责分层、UI 必看原稿并实拍过审、先独立评审再问人、外部审查有限收敛、版本号门控红线等），通过软链映射到 `~/.claude/CLAUDE.md`、`~/.codex/AGENTS.md`、`~/.gemini/GEMINI.md`。
- [`PLAYBOOK.md`](./PLAYBOOK.md)：沉淀自真实商业迭代的通用 AI 工程实战避坑心法（严禁 AI 自造配色、派单极简防污染、方案拍板必配真实界面 2x 对比图、游标防吞消息、后台自治与高危停机边界、发包区间真源对账、机制与内容资产解耦等）。
- [`AGENT-ARCHITECTURE.md`](./AGENT-ARCHITECTURE.md)：独立架构参考卡（不注入常驻规则），提炼通用 Agent 运行时架构 6 条可机检原则与白盒观测/回归 Diff 最小闭环。
- [`templates/coordinator-soul.md`](./templates/coordinator-soul.md)：脱敏后的 Multi-Agent 研发协调者（Coordinator Bot）角色灵魂模板，换项目或协作平台 5 分钟可复用。
- `skills/`：默认通过 `.gitignore` 忽略本地安装的第三方 Skills 和 `.skill-lock.json`，仓库保持极简；自研可复用工程 Skills 统一维护在配套公开仓 [**zjh-skills**](https://github.com/mzhujihui/zjh-skills)。
- [`install.sh`](./install.sh)：跨 macOS / Linux 幂等装配脚本。

## 新设备一键启用

```bash
git clone https://github.com/mzhujihui/dot-agents.git ~/.agents
~/.agents/install.sh
```

## 日常同步

```bash
# 拉取最新配置并刷新软链（含自动清理已删除技能的断链）
cd ~/.agents && git pull --rebase && ./install.sh
```

- 仅预览不改动：`~/.agents/install.sh --dry-run`
- 将历史硬拷贝的同名 skill 目录替换为软链：`~/.agents/install.sh --replace-copies`
