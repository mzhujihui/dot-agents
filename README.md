# Personal AI Agents Assets

多设备共享的 AI 全局规则与自定义公共 Skills 仓库（适用于 Claude Code、Codex、Gemini / Antigravity 等工具）。

## 目录说明

- `AGENTS.md`：统一全局规则唯一真源，通过软链映射到 `~/.claude/CLAUDE.md`、`~/.codex/AGENTS.md`、`~/.gemini/GEMINI.md`。
- `skills/`：默认通过 `.gitignore` 忽略本地安装的第三方 Skills（如 `browser-cdp`、`find-skills`）和 `.skill-lock.json`，仓库保持极简；如果后续要跨设备同步自建公共 Skill，在 `.gitignore` 追加 `!skills/<name>/` 即可。
- `install.sh`：跨 macOS / Linux 幂等装配脚本。

## 新设备一键启用

```bash
git clone git@github.com:mzhujihui/dot-agents.git ~/.agents
~/.agents/install.sh
```

## 日常同步

```bash
# 拉取最新配置并刷新软链（含自动清理已删除技能的断链）
cd ~/.agents && git pull --rebase && ./install.sh
```

- 仅预览不改动：`~/.agents/install.sh --dry-run`
- 将历史硬拷贝的同名 skill 目录替换为软链：`~/.agents/install.sh --replace-copies`
