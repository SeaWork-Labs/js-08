# officecli-suite skill · 配套说明

> GitHub 办公类 skill 排名第一的 **iOfficeAI/OfficeCLI**（30,489★，Apache-2.0）蒸馏搬运版，
> 封装为可一键导入 SeaWork（及任何支持 SKILL.md 的 AI 客户端）的技能包。

## 这是什么

OfficeCLI 是**专为 AI 智能体打造的 Office 套件**：单一二进制、免装 Office、零依赖，让 AI 用一行命令创建 / 读取 / 分析 / 修改 Word、Excel、PowerPoint。核心亮点：

- **内置高保真渲染引擎**——把文档渲染成 HTML/PNG 给 AI「看」，闭合「渲染 → 看 → 改」循环（这是它区别于 python-docx 等库的关键）；
- **350+ Excel 函数写入即求值**（不需要打开 Excel 重算）；
- **一条命令生成原生数据透视表**、模板合并（`{{key}}` → JSON）、dump/batch 结构级克隆重放；
- **11 个子技能军团**：三件套基础层 + 学术论文 / 财务模型 / 数据看板 / 融资路演 / 可填表单 / Morph 动画 / 3D 场景层。

本包结构是「**官方层逐字保真 + 蒸馏层快速上手**」双轨：`official/` 与上游 commit `1f0fd19` 完全一致（根 SKILL.md blob SHA `6c299f33` 已校验）；`SKILL.md` 和 `references/` 是原创蒸馏，含润色版子技能介绍与中文路由。

## 包内容

```
officecli-suite/
├── SKILL.md                       # 入口：安装、三层心智模型、子技能地图（润色版介绍）、工作流、陷阱
├── SOURCE.json                    # 搬运元数据（排位核验 / SHA / 实测记录）
├── official/                      # ★ 官方文件逐字保真层
│   ├── SKILL.md                   #   根技能：L1-L3 全量命令、驻留/batch/watch、完整陷阱表
│   ├── LICENSE / NOTICE           #   Apache-2.0 合规文件
│   └── subskills/  (11 份)        #   docx/pptx/xlsx 基础层 + 7 场景层 + 主技能
├── references/
│   ├── cheatsheet.md              #   命令速查 + 四大内置引擎说明
│   └── usage-scenarios.md         #   12 个高频场景对号入座 + 与 Python 库选型
└── scripts/
    ├── check_updates.sh           #   上游更新检测（commit + blob SHA + release）
    └── smoke_test.sh              #   本机 30 秒冒烟验证
```

## 一键导入 SeaWork

SeaWork「技能面板 → 添加技能 → 上传技能」支持拖拽本地技能包自动导入。两种方式任选：

- **方式 A · 推荐**：解压 `officecli-suite.zip`，把 `officecli-suite` 文件夹（或其中 SKILL.md）拖入上传技能入口，导入即用；
- **方式 B · 兼容路径**：把 `officecli-suite/` 放到 `~/.agents/skills/` 下（SeaWork 兼容 `.agents` 目录技能；ZCode / Claude Code 同样识别）。

## 导入后第一件事：装二进制

skill 只是「驾驶手册」，**引擎是 34MB 的 officecli 二进制**（不入包，装一次即可）：

```bash
curl -fsSL https://d.officecli.ai/install.sh | bash   # 或 brew install officecli
officecli --version                                    # 验证
```

Windows：`irm https://d.officecli.ai/install.ps1 | iex`。装好后可用 `bash scripts/smoke_test.sh` 30 秒自检（本封装已在 macOS arm64 + v1.0.149 实测全过）。

## 使用场景（示例对话）

| 你对 AI 说 | 会走哪条路 |
|---|---|
| 「做一份产品发布 PPT」 | pptx 基础层 → 视觉地板规范 → screenshot 自检交付 |
| 「给这批销售数据做个高管看板」 | data-dashboard 场景层 → KPI 卡 + 图表 + 迷你图 |
| 「搭一个 SaaS 单位经济模型」 | financial-model 场景层 → 公式驱动联动表 |
| 「下周见 VC，要 A 轮 deck」 | pitch-deck 场景层 → 轮次叙事 + 10 页配方 + VC 检查 |
| 「论文按 IEEE 双栏排一下」 | academic-paper 场景层 → 引用 + 编号公式 + 双栏 |
| 「做份合同模板，只让填空」 | word-form 场景层 → SDT + 文档保护 |
| 「检查这份 docx 的格式问题」 | `view issues` → 定位 → 修复 → `validate` |
| 「模板生成 100 份客户报告」 | `merge` / `dump`+`batch` 流水线 |

## 可信度与合规

- 星数 30,489 / fork 2,080（2026-09-13 快照），fork/watcher/issue 比例健康，非刷星；上游周更活跃（v1.0.149，2026-09-10）。
- Apache-2.0 允许商用与再分发；官方 LICENSE + NOTICE 已随包附带，子技能文件为原文逐字搬运、未做任何改写。
- 二进制自动检查更新（可用 `officecli config autoUpdate false` 关闭），配置在 `~/.officecli/config.json`。
- 处理企业敏感文档建议配合本地模型使用（文档数据不出本机）。

## 更新维护

```bash
bash officecli-suite/scripts/check_updates.sh
```

三重检测：上游 commit、根 SKILL.md blob SHA、最新 release。有变化时优先重新同步 `official/` 层（保持逐字保真），`references/` 蒸馏层按差异修订。
