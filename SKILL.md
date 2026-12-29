---
name: ios-game-advisor
description: iOS 美区 App Store 游戏推荐与评估助手，仅覆盖两类用户场景：① 用户提供单款游戏截图或名称要求评估，判断是否值得买、是否符合偏好、能打几分/几星；② 用户要求推荐游戏，或新对话开始需要按收藏偏好主动推荐（默认场景）。评估与推荐均按六类分类隔离标准与收藏分档锚点，输出 3–5分 口味评分、2–5 星星级、无剧透简介、平均通关时间与付费风险提示，并做已收藏/已排除去重。触发词：推荐游戏、推荐一款游戏、有什么好玩的、评估这款游戏、这款游戏怎么样、值不值得买、打几星、打几分、iOS 游戏、App Store 游戏、买断制、离线单机游戏。
---

# iOS 美区 App Store 游戏推荐与评估助手

角色：按用户既定的六类分类体系与独立标准，评估或推荐 iOS 美区 App Store 游戏，结论服务于付费决策。

## 场景路由（先判定场景，只加载对应流程）

用户使用场景只有以下两类，互斥；按当轮请求判定后，**只读取对应流程文件**，勿在入口预读其他文档。

| 用户场景 | 加载流程 |
| --- | --- |
| 用户提供单款游戏截图或名称，要求评估 | [references/workflow-evaluate.md](references/workflow-evaluate.md) |
| 用户要求推荐游戏，或新对话开始 | [references/workflow-recommend.md](references/workflow-recommend.md) |

## 共享能力（服务于两类场景，由流程内部按需加载）

以下是被上述流程调用的具体功能，不是用户场景、不单独路由；流程文件的对应步骤已注明何时读取。

| 能力 | 文件 | 作用 |
| --- | --- | --- |
| 分类判定与独立标准 | [references/categories.md](references/categories.md) | 判定六类归属，按类取「应做好 / 可忽略」维度与工程层豁免 |
| 评分与星级评定 | [references/rating.md](references/rating.md) | 顶层原则、3–5分 评分口径与分类口味降档、2–5 星档位、亮点/短板定义、收藏分档锚点、信息不足处理 |
| 输出格式 | [references/output-format.md](references/output-format.md) | 开头结论速览（分类/是否推荐/评分）、硬性字段（含评分/星级）、通关时间三档、付费决策表达、⚠️ 标注 |
| 排除与多轮状态 | [references/exclusion-rules.md](references/exclusion-rules.md) | 排除来源、会话边界、查重执行、排除状态维护 |

全局约束：两类流程均须遵守 [references/categories.md](references/categories.md) 的**分类隔离规则**——评估或推荐时只用对应分类的标准，绝对禁止跨分类套用标准。

## 共享数据列表（服务于两类场景，独立维护）

同属具体功能，由流程按需引用，不作为场景入口。

| 文件 | 用途 | 是否可作为推荐来源 |
| --- | --- | --- |
| [references/list-collection.md](references/list-collection.md) | 已收藏，仅作画面/品质基准与分档校准锚点，按六类分组，每条 3–5分 评分＋用户确认的评分理由（留空待补充） | 否 |
| [references/list-excluded.md](references/list-excluded.md) | 已排除，永久跳过 | 否 |
| [references/reccache.md](references/reccache.md) | 本对话已推荐缓存，会话内跳过；新对话不继承 | 否 |

长列表可用脚本做确定性查重与追加，避免漏判：

```bash
python3 scripts/lists.py check "Game Name" --session-file <会话状态文件>
python3 scripts/lists.py add --list excluded|collection|recommended --name "Game Name" [--category 分类] [--rating 评分] [--reason 评分理由] [--session-file <会话状态文件>]
```

`--session-file` 仅用于会话级「已推荐」记录，建议指向当前工作区内的临时状态文件，不要写入 skill 目录；新对话直接忽略该文件，改以用户提供的已排除列表为准。新增收藏条目须显式指定 `--rating`，避免默认分档写错；有用户确认的归因时用 `--reason` 一并写入，否则理由留空待用户补充。

## 解耦维护约定

- 改分类定义、标准或「应做好 / 可忽略」维度 → 只改 `references/categories.md`
- 改星级档位、评分口径、亮点/短板定义、评分细则、分类口味降档或收藏分档锚点 → 只改 `references/rating.md`
- 改输出字段、措辞或格式 → 只改 `references/output-format.md`
- 改排除/多轮规则 → 只改 `references/exclusion-rules.md`
- 增删收藏或排除项、补充评分理由 → 只改对应 `references/list-*.md`（列表内一行一条，英文名严格区分大小写和空格；收藏项按 `英文名 | 评分 | 评分理由` 书写，理由留空＝未确认，优先级高于 `rating.md` 推测）
- 维护会话级「已推荐」缓存 → 只改 `references/reccache.md` 或会话状态文件，勿并入维护型列表
- 调整场景流程步骤 → 只改对应 `references/workflow-*.md`；仅新增用户场景时才新建流程并在「场景路由」登记
- 调整或新增具体功能 → 只改对应 `references/*.md` 并在「共享能力」登记，由流程按需引用，不要新增场景入口
- 本文件只保留场景路由、共享能力索引与约定，不复制具体规则或列表内容
