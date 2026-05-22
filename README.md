# my-agents-settings

个人 agent 配置仓库。

当前包含两部分内容：

- 根目录 `AGENTS.md`：作为通用的全局规则源文件。
- `ruler/`：项目级规则模板，适合复制到具体项目里，再用 `ruler` 分发到不同 agent 的项目配置文件。

## 目录结构

```text
.
├── AGENTS.md
├── README.md
├── ruler/
│   ├── AGENTS.md
│   └── ruler.toml
└── scripts/
    └── link-global-agent-configs.sh
```

## 全局 AGENTS.md 的使用方式

根目录 `AGENTS.md` 是这个仓库的单一维护入口。推荐配合脚本 `scripts/link-global-agent-configs.sh` 使用，把这份规则软链到各个 agent 的全局配置位置。

### 一次性初始化

```bash
bash scripts/link-global-agent-configs.sh
```

脚本会做这些事：

- 自动创建或复用对应 agent 的配置目录。
- 如果目标位置已经是正确的软链，则跳过。
- 如果目标位置已有普通文件或错误软链，则先备份，再重新创建软链。

### 重复执行

这个脚本可以重复执行，适合在你修改了 `AGENTS.md` 后重新校验链接状态：

```bash
bash scripts/link-global-agent-configs.sh
```

### 自定义路径

如果你的本机路径和默认值不同，可以用下面任一方式覆盖。

方式一：在同一行传环境变量：

```bash
CODEX_CONFIG_DIR="$HOME/.codex" \
CLAUDE_CONFIG_DIR="$HOME/.claude" \
CURSOR_CONFIG_DIR="$HOME/.cursor/rules" \
TRAE_CONFIG_DIR="$HOME/.trae" \
bash scripts/link-global-agent-configs.sh
```

方式二：先 `export` 再执行：

```bash
export TRAE_CONFIG_DIR="$HOME/.trae-cn"
bash scripts/link-global-agent-configs.sh
```

方式三：直接传命令行参数：

```bash
bash scripts/link-global-agent-configs.sh --trae-config-dir "$HOME/.trae-cn"
```

注意：

- 仅执行 `TRAE_CONFIG_DIR="$HOME/.trae-cn"` 只是在当前 shell 里设置了变量，不会自动传给后续的 `bash scripts/...` 子进程。
- 脚本运行前会先打印本次实际生效的目标路径，方便确认是否覆盖成功。

### 常用 agent 全局配置路径

| Agent | 全局配置路径 | 脚本软链来源 | 说明 |
| --- | --- | --- | --- |
| codex | `~/.codex/AGENTS.md` | `./AGENTS.md` | 原生 `AGENTS.md` 全局规则文件。 |
| trae | `~/.trae/user_rules.md` | `./AGENTS.md` | 本仓库采用的文件化全局规则落点，便于版本管理；如果你的 Trae 版本只读取界面里的 Global Rules，可手动粘贴这份内容。 |
| claude code | `~/.claude/CLAUDE.md` | `./AGENTS.md` | 用同一份 Markdown 规则复用到 Claude Code 全局配置。 |
| cursor | `~/.cursor/rules/global.mdc` | `./AGENTS.md` | 本仓库采用的文件化全局规则落点，便于本地统一维护；如果你主要使用 Cursor 云端 User Rules，可把同样内容同步进去。 |

## ruler 的使用方式

`ruler/` 目录里放的是一套全局模板。推荐把它安装到 `ruler` 官方全局配置路径 `~/.config/ruler`，这样项目目录里不需要再创建 `.ruler/`，只要在项目根目录直接执行 `ruler apply` 即可。

### 1. 全局安装 ruler

```bash
npm install -g @intellectronica/ruler
```

### 2. 将模板复制到全局配置目录

```bash
mkdir -p ~/.config/ruler
cp ruler/AGENTS.md ~/.config/ruler/AGENTS.md
cp ruler/ruler.toml ~/.config/ruler/ruler.toml
```

安装完成后，在任意项目根目录直接执行 `ruler`：

```bash
cd /path/to/your-project
```

### 3. 常用命令

| 场景 | 命令 | 说明 |
| --- | --- | --- |
| 测试调用 | `ruler apply --dry-run` | 只预览将要生成或修改的内容，不真正写文件。 |
| 看详细日志 | `ruler apply -v` | 输出详细处理日志，适合排查规则拼接和目标文件写入问题。 |
| 测试调用 + 日志 | `ruler apply --dry-run -v` | 最常用的预检查命令。 |
| 真实调用 | `ruler apply` | 读取 `~/.config/ruler` 中的全局规则，并分发到当前项目的目标 agent 配置文件。 |
| 指定 agent | `ruler apply --agents codex,claude,cursor` | 只对指定 agent 生效。 |
| 指定项目根目录 | `ruler apply --project-root /path/to/project` | 不在项目根目录时手动指定目标目录。 |
| 指定配置文件 | `ruler apply --config ~/.config/ruler/ruler.toml` | 显式指定全局 `ruler.toml`。 |
| 本地模式 | `ruler apply --local-only` | 只读取项目本地 `.ruler`，忽略 `~/.config/ruler`；在当前推荐工作流里通常不需要。 |
| 回滚 | `ruler revert` | 恢复 `ruler apply` 生成前的备份。 |
| 指定 agent 回滚 | `ruler revert --agents codex,claude,cursor` | 只回滚部分 agent 的生成结果。 |

推荐执行顺序：

```bash
ruler apply --dry-run -v
ruler apply
```

需要撤销时：

```bash
ruler revert
```

## 模板里分别写什么

`ruler/AGENTS.md` 是项目规则模板。它本质上是一个给项目使用的规则骨架，适合按下面方式填写。

### `Project Overview`

推荐写：

- 项目名称。
- 技术栈。
- 项目目标和业务背景。
- monorepo 或多应用结构。
- 目录职责，例如 `apps/web`、`apps/api`、`packages/ui` 分别做什么。

适合回答的问题是：这个项目是什么、有哪些模块、AI 在开始工作前应该先知道什么。

### `Architecture`

推荐写：

- 关键分层规则。
- 不允许跨层访问的边界。
- 共享类型、公共组件、基础设施代码的放置位置。
- 重要的设计约束，比如“控制器必须保持轻量”“业务逻辑必须放在 domain 层”。

这一段最好写成强约束，而不是泛泛而谈。

### `Build, Test & Verify`

推荐写：

- 安装命令。
- 本地开发命令。
- 构建命令。
- 单测命令。
- lint 命令。
- typecheck 命令。
- 交付前必须执行的验证命令。

这是最实用的一段，建议尽量具体，直接给可复制执行的命令。

### `Critical Constraints`

推荐写：

- 明确禁止做的事。
- 不允许引入的框架、库或模式。
- 不允许碰的目录或模块。
- 不允许绕开的抽象层。

这部分越明确，AI 越不容易“自作主张”。

### `Additional docs`

推荐写：

- 项目里更详细的设计文档路径。
- API 约定文档。
- 前端或后端专项规范文档。
- 数据库、部署、测试说明等补充文档。

如果项目已有成熟文档，尽量在这里引用，而不是把所有内容都塞进一个规则文件。

## `ruler.toml` 模板说明

当前模板里的 `ruler.toml` 主要有这些部分：

### `default_agents`

```toml
default_agents = ["codex", "trae"]
```

作用：

- 当你执行 `ruler apply` 但没有手动传 `--agents` 时，默认只处理这里列出的 agent。

建议：

- 只保留你日常常用的 agent，避免每次都生成一大堆你不用的配置文件。

### `nested`

```toml
# nested = false
```

作用：

- 控制是否支持从项目层级里继续加载嵌套 `.ruler` 目录。

建议：

- 单体项目先保持默认。
- monorepo 或大型仓库再按需开启。

### `[gitignore]`

```toml
[gitignore]
enabled = false
```

作用：

- 控制是否自动处理生成文件的忽略规则。

建议：

- 如果你希望生成文件不要入库，可以再打开这个能力。
- 如果你想显式提交生成后的 agent 配置文件，维持关闭即可。

### `agents.*`

示例：

```toml
# [agents.copilot]
# enabled = true
# output_path = ".github/copilot-instructions.md"
```

作用：

- 单独控制某个 agent 是否启用。
- 覆盖默认输出路径。

建议：

- 当团队目录结构比较固定，或者你希望输出到非默认位置时再配置。

### `mcp_servers.*`

作用：

- 在 `ruler` 里统一维护 MCP server 配置，再分发到支持的 agent。

建议：

- 只有你真的在多个 agent 间复用 MCP 配置时再开启。
- 令牌、密钥优先走环境变量，不要明文写死。

## 推荐工作流

### 维护全局规则

```bash
vim AGENTS.md
bash scripts/link-global-agent-configs.sh
```

### 安装全局 ruler 模板

```bash
mkdir -p ~/.config/ruler
cp ruler/AGENTS.md ~/.config/ruler/AGENTS.md
cp ruler/ruler.toml ~/.config/ruler/ruler.toml
```

### 在项目里直接应用

```bash
cd /path/to/project
ruler apply --dry-run -v
ruler apply
```

## 参考文档

- [Ruler 文档](https://ai.intellectronica.net/ruler)
- [Ruler NPM 包](https://www.npmjs.com/package/@intellectronica/ruler)
- [TRAE Rules 文档](https://docs.trae.ai/ide/rules)
- [Cursor Rules 文档](https://cursor.com/docs/rules)
