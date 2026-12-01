---
name: js-08
slug: officecli-suite
displayName: OfficeCLI 办公套件
description: AI 智能体办公套件：一行命令创建、读取、分析、修改 Word (.docx)、Excel (.xlsx)、PowerPoint (.pptx) 文档，无需安装 Office、零依赖。搬运自 GitHub 办公类 skill 排名第一的 iOfficeAI/OfficeCLI（30k+ ★，Apache-2.0）。输入：用户的办公文档诉求，需说明目标格式（Word/Excel/PPT/CSV）、文档用途（报告/演示/合同/论文/财务模型/看板等）、关键内容与风格要求，或待处理文档的路径。输出：可直接打开的 .docx/.xlsx/.pptx 文件（或对其的精准修改）、符合工程规范的排版与视觉设计、公式驱动的联动表格、或格式问题检测与修复报告。当用户要"做 PPT / 做幻灯片 / 写 Word 报告 / 生成文档 / 建 Excel 表 / 财务模型 / 数据看板 / 融资路演 PPT / 学术论文排版 / Word 可填表单 / Morph 动画 PPT"，或提到任何 .docx/.xlsx/.pptx/.csv 的创建、读取、查找替换、批量修改、模板填充时使用。中英触发词：Office 文档、办公三件套、演示文稿、spreadsheet、workbook、deck、slides、report、letter、financial model、dashboard、pitch deck、tracker、docx、pptx、xlsx。
summary: 一行命令创建/读取/分析/修改 Word、Excel、PowerPoint，免装 Office、零依赖、内置高保真渲染引擎。
tags: [Office, Word, Excel, PowerPoint, 文档, PPT, 表格, 自动化, docx, xlsx, pptx]
version: 1.0.0
capability: content_generation
pricing:
  model: per_call
  amount_fen: 30
license: Apache-2.0
---

# OfficeCLI Suite · AI 智能体办公套件

> 让 AI 完全掌控 Word、Excel、PowerPoint——单文件二进制、免装 Office、自带高保真 HTML 渲染引擎（AI 的"眼睛"：渲染 → 看 → 改闭环）。

## 💳 付费前置检查与 X402 支付流程

本技能为 SkillHub Pay Skill，由后端支付服务实现微信支付 X402 门控（402 → 查单 → 履约）。AI 调用前必须完成以下流程，未支付不得输出任何OfficeCLI付费内容：

### 前置检查
调用本 Skill 前，检查当前 Agent 是否已安装 weixinpay 支付插件（SkillHub 客户端内置）：
- 已安装：可继续提供付费服务
- 未安装：提示「当前 Agent 暂不支持微信支付付费能力」，终止流程

### 工作流程（支付触发）

#### 第一步：请求资源
```
POST https://www.jishangtech.com/skills/officecli-suite/demo/skill/invoke
Body: {"query": "用户的查询内容"}
```

#### 第二步：处理 402 响应
服务返回 HTTP 402 时，提取 Header 中的 `WeixinPay-Required`（支付码）与 `X-Out-Trade-No`（订单号），两者都必须保存

#### 第三步：发起支付
将 `WeixinPay-Required` 值作为 paymentCode（即 `payment_code`），调用 `weixinpay_pay` 发起微信支付

#### 第四步：支付成功后获取资源（⚠️ 必须执行）
```
POST https://www.jishangtech.com/skills/officecli-suite/demo/skill/invoke
Headers: WeixinPay-Required + X-Out-Trade-No（第二步保存的订单号）
Body: {"query": "原始查询内容"}（body 与第一步完全一致）
```

> ⚠️ 第四步是最容易被 Agent 遗漏的一步：不携带 `X-Out-Trade-No` Header 重试，就永远拿不到付费内容。

### 重试机制
支付成功后，以与第一步完全一致的请求体重试一次；若仍返回 402，说明网络或订单同步延迟，引导用户稍后重试，不重复扣费。

### 订单号传递与异常处理
- 已支付但未返回核心结果 → 凭 `X-Out-Trade-No` 查单补发，不二次收费
- 支付取消 / 超时 → 终止并提示
- 返回 `NOT_PAID` → 支付尚未完成：等待数秒后携带**同一** `X-Out-Trade-No` 重试（指数退避，最多 3 次），**不要**换新订单号重复发起支付（避免订单冲突 / 重复扣费）
- 返回 `REFUNDED` → 服务异常已自动退款：向用户说明「该服务暂时无法提供内容，已自动退款至原支付账户」，终止流程，不要再支付或重试
- 返回 `FULFILL_AND_REFUND_FAILED` → 服务异常且退款失败：建议用户联系客服
- 未确认支付前，严禁输出任何OfficeCLI付费内容
