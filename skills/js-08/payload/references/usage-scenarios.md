# OfficeCLI 使用场景与选型指南

## 十二个高频场景（对号入座）

| # | 你说 | 推荐路径 |
|---|---|---|
| 1 | "帮我做一份 Q4 汇报 PPT" | pptx 子技能 → create → add → view screenshot 自检 |
| 2 | "把这份 30 页 Word 的格式问题检查一遍" | `view issues`（格式/内容/结构三类问题探测器）→ `set` 修复 → `validate` |
| 3 | "这堆 Excel 数据做个管理看板" | data-dashboard 子技能（CSV 进 → KPI 卡+图表+迷你图全出） |
| 4 | "给我搭一个 DCF 估值模型" | financial-model 子技能（三大报表联动、敏感性表） |
| 5 | "我们 CEO 要见 VC，需要路演 deck" | pitch-deck 子技能（按轮次叙事弧 + 10 张关键页配方） |
| 6 | "论文要投 IEEE，帮我排版" | academic-paper 子技能（引用体系 + 编号公式 + 双栏版式） |
| 7 | "做一份入职信息采集表，只让填指定字段" | word-form 子技能（SDT + 文档保护锁定） |
| 8 | "把模板里的 {{name}} 换成 100 个客户的数据" | `merge` × 100（一次设计 N 次填充） |
| 9 | "照着这份范本再生成 50 份变体" | `dump` 范本 → batch JSON → `batch` 重放 |
| 10 | "文档里所有旧公司名换成新公司名" | `set / --find 旧 --replace 新`（支持正则与 Word 修订） |
| 11 | "两页幻灯片之间做个平滑放大动画" | morph-ppt 子技能 |
| 12 | "给 PPT 插入 3D 模型并运镜" | morph-ppt-3d 子技能（GLB + 相机） |

## 选型：OfficeCLI vs Python 库 vs 人工

| 维度 | OfficeCLI | python-docx / openpyxl / python-pptx |
|---|---|---|
| 上手 | 一行命令，AI 零试错（help 自描述） | 需写脚本、查 API、调试 |
| 公式求值 | ✅ 350+ 函数写入即算 | ❌ openpyxl 不求值（Excel 打开才算） |
| 可视化反馈 | ✅ 内置 HTML/PNG 渲染 + watch 实时预览 | ❌ 无渲染，改完看不见 |
| 视觉质量守门 | ✅ 子技能强制视觉地板/交付门 | ❌ 全凭写代码的人 |
| 批处理 | ✅ batch 原子回滚 + dump 往返 | 每次跑脚本，无事务 |
| 生态 | 独立二进制（.NET 自包含） | 庞大生态、灵活组合 |
| 适合 | AI 会话内产出/修改文档、CI 文档流水线 | 复杂业务系统集成、已有大量 Python 代码 |

**决策一句话**：让 AI「现场做/改一份 Office 文档」→ OfficeCLI；把文档处理嵌进「长期运行的软件系统」→ Python 库；两者也可混用（Python 调 CLI）。

## 与「渲染→看→改」闭环相关的三个用法

1. **交付前自检**：`view issues` 抓格式问题（溢出、空占位符、不一致样式）→ `view screenshot` 按页截图 → 多模态模型读图核对 → `validate` 终检。子技能里的 Delivery Gate 就是把这个流程制度化。
2. **watch 交互式协作**：人点选元素（浏览器里蓝/绿框），AI `get <file> selected` 读回路径直接改——「你指哪里我改哪里」。
3. **mark 待审提案**：改动需要人审核时先 `mark`（颜色/备注/tofix 挂在预览上），人确认后走 set 管线落盘——避免 AI 直接改坏正式文件。

## 已知边界（搬运时点）

- `.xlsx` 的 watch 点击选择尚不支持 data-path（官方标注 v2 候选）。
- 组合形状（group）内的子元素在 watch 里只能整体选中。
- `refresh`（TOC/域重算）在 Windows 走 Word 后端，其他平台走 headless-HTML 近似。
- 高级格式（.doc 旧格式、.hwpx、PDF 导出）需 `plugins` 扩展。

## 安全与合规提示

- Apache-2.0：允许商用与再分发，附 LICENSE/NOTICE 即可；本包已附。
- 处理企业敏感文档时优先本地模型 + 本地二进制（数据不出机器）。
- 批量 `raw-set`（L3 层）是万能兜底但也绕过了校验，改完务必 `validate`。
