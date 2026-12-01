# OfficeCLI 命令速查表（蒸馏自官方 SKILL.md / README_zh，v1.0.149）

> 用法：不确定的属性名先 `officecli help <format> <element>`。格式别名 word→docx、excel→xlsx、ppt/powerpoint→pptx。

## 全局命令一览

| 命令 | 用途 |
|---|---|
| `create <file>` | 建空白 docx/xlsx/pptx（按扩展名识别） |
| `view <file> <mode>` | outline / stats / issues / text / annotated / html / screenshot / svg / pdf / forms |
| `get <file> <path> --depth N` | 读节点及子树，`--json` 结构化 |
| `query <file> <selector>` | CSS 选择器：`[attr=val]`、`:contains("t")`、`:has(formula)`，支持 and/or |
| `set <file> <path> --prop k=v` | 改属性；顶层 `--find X --replace Y` 批量替换 |
| `add <file> <parent> --type T` | 加元素（`--after/--before/--index` 定位，`--from` 克隆） |
| `remove / move / swap` | 删除 / 移动 / 交换（move 支持 `--to` + `--index/--after/--before`） |
| `batch <file>` | 多命令原子执行（stdin / `--commands` / `--input`），任一失败整批回滚；`--best-effort` 放宽 |
| `dump <file> [path]` | 序列化为可重放 batch JSON（可限定子树如 `/body/tbl[1]`、`/Sheet1`） |
| `merge <tpl> <out> --data` | 模板占位符填充（docx/xlsx/pptx 的 `{{key}}` → JSON 数据） |
| `validate <file>` | OpenXML 模式校验 |
| `open / save / close` | 驻留模式（长会话推荐：open → 连续 set → close） |
| `watch / unwatch / goto` | 浏览器实时预览（默认 26315 端口），点击可选元素、`get <file> selected` 回读 |
| `raw / raw-set / add-part` | L3 原生 XML 兜底 |
| `load_skill <name>` | 输出某个子技能的完整 SKILL.md |
| `install` | 复制到 PATH 并把技能装进检测到的 AI 编程助手 |
| `mcp claude/cursor/vscode/lmstudio` | 一键注册 MCP 服务器 |
| `help [fmt] [element]` | 全量 schema（`--json` 机读） |

## 四大内置引擎（二进制自带，无需 Office）

1. **渲染引擎**：高保真 HTML/PNG 渲染（形状、图表、OMML 公式→LaTeX、Three.js 3D、morph 过渡）——`view html`（快照）/ `view screenshot`（按页 PNG）/ `watch`（实时+交互选择）。这是「AI 看得见自己排的版」的关键。
2. **公式引擎**：350+ Excel 函数写入即求值（`=SUM`、`XLOOKUP`、动态数组、XIRR/PRICE 等财务函数、NORM.DIST/LINEST 等统计），`get` 即读结果。
3. **透视引擎**：一条 `add --type pivottable` 从源区域生成原生 OOXML 透视表（多字段行列筛选、10 种聚合、showDataAs、日期分组、计算字段）。
4. **模板引擎**：`merge` 把 `{{key}}` 替换为 JSON 数据——设计一次、填充 N 次、零 token 成本。

## 三格式路径语法

| 格式 | 路径示例 |
|---|---|
| docx | `/body/p[3]`、`/body/tbl[1]/tr[2]/tc[1]`、`/comments/comment[@commentId=1]`、`/header[1]` |
| pptx | `/slide[1]/shape[2]`、`/slide[1]/table[@id=...]/tr[1]/tc[2]`、`shape[@name=Title 1]` |
| xlsx | `/Sheet1/B2`、`Sheet1!row[Salary>5000]`（按列名选行）、`query 'cell[value>5000]'` |

- 路径 1-based；`--index` 0-based（Excel 的 row/col add 例外为 1-based）。
- 多步工作流优先稳定 ID：`@id=` / `@paraId=` / `@name=`（PPT），位置索引会漂移。

## 高频值格式

- 颜色：`FF0000` / `#FF0000` / `red` / `rgb(255,0,0)` / `accent1..6`
- 间距：`12pt` `0.5cm` `1.5x` `150%`；尺寸：`914400`(EMU) `2.54cm` `1in` `72pt` `96px`
- 点缀属性别名：`font.color=red`、`font.bold=true`、`font.size=14pt`

## 查找替换（全格式）

```bash
officecli set doc.docx / --find draft --replace final          # 全文档
officecli set doc.docx '/body/p[1]' --find weather --prop bold=true --prop color=red   # 命中即格式化（自动跨 run）
officecli set doc.docx '/body/p[1]' --find '\d+%' --prop regex=true --prop color=red   # 正则
officecli set doc.docx / --find draft --replace final --prop revision.author=Alice     # Word 修订模式
```
大小写敏感默认；不敏感用 `'(?i)error'` + regex。Excel 仅支持 find+replace（不支持 find+格式化）。

## 驻留模式注意（重要）

- `get/query/view` 永远看到最新改动，officecli 内部闭环**无需**中途保存。
- **交给非 officecli 程序（python-docx、Word、上传）前必须落盘**：`officecli save <file>`（保留驻留）或 `close`（落盘+释放）。
- 自动驻留 60s 空闲超时；显式 `open` 12 分钟；`OFFICECLI_NO_AUTO_RESIDENT=1` 关闭自动驻留。

## MCP 集成

`officecli mcp claude` 等一键注册；MCP 单参数 `{"command":"help docx paragraph"}` 原样透传 CLI。
