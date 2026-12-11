# 小芽 L0 启蒙 · Flutter 约定框架 v1

日期：2026-12-11（Asia/Shanghai）  
展示名：小芽 · 吉祥物：小鸡  
配套：`Docs/内容资源方案_v1.md`、`Docs/产品规划_v1.md`、`Docs/UI设计规范_v1.md`  
范围：**给下一任务写 Flutter 用的约定**；本文不写业务实现代码。

---

## 0. 本阶段已拍板默认（资源 / 工程）

| 项 | 默认 | 理由 |
|---|---|---|
| TTS 供应商 | **Azure Speech 付费档 S0**，音色 `en-US-JennyNeural`，语速约 `-15%` | 付费档明确允许预置神经音输出商用嵌入；工具链成熟 |
| TTS 工具链 | 离线批处理：读 `content/v1/scripts/tts_utterances.csv` → 导出 mp3 → 入 `assets/audio/` → 记 `assets_manifest.csv`；**Key 仅在本机/CI secret**，永不进 App | 保持 V1 主路径零网络 |
| 运行时兜底 | 仅开发缺音时用 `flutter_tts`；上架包必须齐本地 mp3 | 音质可控 |
| 本地视频 V1 | **0 条**；`videos.local=[]`；无片则隐藏「小动画」Tab | 无自有合规短片前不硬凑 |
| 外链视频 V1 | **功能可实现，出厂默认关**；`videos.external=[]` 先空；不预置 IA/PBS 等可疑 PDM 链 | 产品已定「外链默认关」；避免版权雷 |
| 插画主路径 | 自产 AI/手绘卡通；A1 临时可用 CC0 alphabet-flashcards | 画风统一、上架干净 |
| canPics | 仅家内/调试可选；**上架 build 默认不含** | 肖像与品牌边界 |
| 包名建议 | Android `com.xiaoya.l0learn`；iOS Bundle ID 同风格 `com.xiaoya.l0learn` | 展示名「小芽」；正式上架名未定前用此工程 id |
| 应用显示名 | 暂用「小芽」 | UI 规范已确认 |
| 状态管理 | **Riverpod** | 需求推荐 |
| 本地库 | **Drift（SQLite）** 确认；轻量开关可用 SharedPreferences | 需求已定 |
| 路由 | **go_router**（建议） | 命名路由清晰，适配家长深层页 |
| 默认节奏 | `paceTier=normal`；时长 10/15/20；日软上限 120 | 产品已定 |

---

## 1. 实施顺序（先骨架后内容）

```
M1 骨架（下一任务起步）
  ├─ Flutter 工程 + 包名/显示名
  ├─ 目录与 assets 声明（可用彩色占位图 + 静音/缺省）
  ├─ go_router 四 Tab + 课时五段壳 + 家长门禁壳
  └─ 硬编码或读 JSON 跑通 1 课点击链路（可不依赖真 TTS）

M2 数据驱动
  ├─ 解析 assets/curriculum/l0_base.json
  ├─ Drift：profiles / lesson_progress / daily_log / rewards / reminders / config_meta
  └─ 节奏档引擎按 lesson_order 取今日课

M3 闭环
  ├─ just_audio 播本地示范音 + record 振幅跟读
  ├─ 三游戏 + 花园贴纸 + 打卡
  └─ 本地通知提醒

M4 家长端完整设置页

M5 内容填充（可与 M3 并行由内容侧推进）
  ├─ Azure 批量 TTS 替换占位音
  ├─ 词图/小鸡/贴纸替换占位图
  └─ assets_manifest.csv 审完；视频仍可为 0
```

**铁律**：先能断网走完「今日 → 五段 → 发奖」壳；再换真资源。不为等插画而阻塞骨架。

---

## 2. 建议工程目录

```
xiaoya_l0/   # 或 EnglishLearn/app 下新建 Flutter 工程
├── lib/
│   ├── main.dart
│   ├── app.dart                 # MaterialApp.router
│   ├── core/
│   │   ├── theme/               # 对齐 design/css/tokens.css
│   │   ├── constants.dart
│   │   ├── audio/               # VoicePromptPlayer 封装
│   │   └── logging.dart
│   ├── data/
│   │   ├── db/                  # Drift database.dart + tables
│   │   ├── models/              # CoursePack / Lesson / Step
│   │   ├── repositories/
│   │   └── curriculum_loader.dart
│   ├── features/
│   │   ├── home/                # 今日学习（UI 屏①）
│   │   ├── lesson/              # 五段播放器（UI 屏②）
│   │   ├── game/                # 找一找 / 翻翻卡 / 配对
│   │   ├── garden/              # 我的花园
│   │   ├── play/                # 玩玩学入口
│   │   ├── video/               # 小动画（无资源则不注册 Tab）
│   │   └── parent/              # 门禁 + 仪表盘 + 节奏/提醒（UI 屏③）
│   ├── router/
│   │   └── app_router.dart
│   └── widgets/                 # BigCTA, KidHeroCard, StageDots...
├── assets/
│   ├── curriculum/l0_base.json
│   ├── audio/...
│   ├── images/...
│   └── video/local/             # 可空
├── pubspec.yaml
└── ...
```

工作区当前内容源（复制进 Flutter 工程 `assets/`）：

| 源（本机） | 工程内 |
|---|---|
| `/Users/mac/EnglishLearn/assets/curriculum/l0_base.json` | `assets/curriculum/l0_base.json` |
| `/Users/mac/EnglishLearn/content/v1/lesson_order.json` | 可合并进 loader，或一并放入 `assets/curriculum/` |
| `/Users/mac/EnglishLearn/assets/audio|images|video` | 同相对结构 |
| `/Users/mac/EnglishLearn/assets_manifest.csv` | 留仓库根，**不必**打进 App 包 |

`pubspec.yaml` 示例声明：

```yaml
flutter:
  assets:
    - assets/curriculum/
    - assets/audio/words/
    - assets/audio/prompts/
    - assets/audio/rewards/
    - assets/images/words/
    - assets/images/scenes/
    - assets/images/units/
    - assets/images/stickers/
    - assets/images/mascot/
    # - assets/video/local/   # 有文件再开
```

JSON 内路径为相对 `assets/`（如 `audio/words/eye.mp3`）；代码拼接 `assets/` 前缀加载。

---

## 3. 与 UI 三屏的模块边界

| UI 原型屏 | 路由 / Feature | 职责边界 |
|---|---|---|
| ① 今日学习 | `/today` → `features/home` | 只展示「今日课卡 + 进度点 + 学完后可玩入口」；不内嵌五段细节 |
| ② 课时五段 | `/lesson/:lessonId` → `features/lesson` | 唯一课时状态机；游戏可 `push` 到 `/lesson/:id/game` 或同页切 step |
| ③ 家长节奏+提醒 | `/parent/plan`、`/parent/reminders` → `features/parent` | 中文文案；改档次日生效；不改课序 |

其它：

| 模块 | 路由建议 | 说明 |
|---|---|---|
| 玩玩学 | `/play` | 已解锁游戏墙 |
| 花园 | `/garden` | 贴纸摆放 |
| 小动画 | `/video` | **仅当** local 或（家长开外链且 external 非空）时加入 Tab |
| 家长门禁 | `/parent/gate` | 两位数加法；错 3 次冷却 60s |
| 家长总览 | `/parent` | 进度入口 |
| 家长日历 | `/parent/calendar` | |
| 家长设置 | `/parent/settings` | 跟读、视频开关、文字标签、重置 |

儿童底栏 Tab（默认无字）：`today | play | garden | (video?)`。

---

## 4. 路由名约定（go_router）

| name | path | 备注 |
|---|---|---|
| `today` | `/today` | 启动默认 |
| `play` | `/play` | |
| `garden` | `/garden` | |
| `video` | `/video` | 条件注册 |
| `lesson` | `/lesson/:lessonId` | |
| `lessonGame` | `/lesson/:lessonId/game` | 可选 |
| `parentGate` | `/parent/gate` | |
| `parentHome` | `/parent` | |
| `parentCalendar` | `/parent/calendar` | |
| `parentPlan` | `/parent/plan` | 节奏档 |
| `parentReminders` | `/parent/reminders` | |
| `parentSettings` | `/parent/settings` | |

深度链进入 `/parent/*` 必须先过 `parentGate`（除冷却中返回儿童端）。

---

## 5. Content JSON Schema（Flutter 解析约定）

权威文件：`assets/curriculum/l0_base.json`（与 `/Users/mac/EnglishLearn/content/v1/l0_base.json` 同步）。

### 5.1 根对象

```
CoursePack {
  packId: string              // "l0_base"
  version: number             // 1
  displayName: string
  localeDefault: string       // "en-US"
  parentLocale: string        // "zh-CN"
  mascot: string              // "chick"
  defaults: {
    paceTier: "easy"|"normal"|"hard"
    dailyMinuteHints: { easy:10, normal:15, hard:20 }
    dailySoftCapMinutes: number
    externalVideoEnabled: bool   // 出厂 false
    localVideoEnabled: bool
    childTextLabels: bool        // 出厂 false
  }
  videos: { local: VideoItem[], external: VideoItem[] }
  stickers: Sticker[]
  units: Unit[]
}
```

课序另见 `content/v1/lesson_order.json`（建议同步拷到 `assets/curriculum/lesson_order.json`）：

```
LessonOrder {
  packId, version,
  strategy: "fixed_sequence_alphabet_interleaved",
  sequence: [{ index, lessonId, unitId }]
}
```

### 5.2 Unit / Lesson / Step

```
Unit {
  unitId: string           // u_body | u_a1 | u_colors | u_farm
  type: "vocabulary"|"alphabet"
  title: string            // 英文，装饰/家长
  titleZh?: string
  icon: string             // assets-relative
  lessons: Lesson[]
}

Lesson {
  lessonId: string         // 禁止中文；如 u_body_l1
  order: number            // 单元内序
  kind: "new_word"|"review"|"alphabet"
  titleEn?: string
  steps: Step[]            // 固定 5：intro → word → read_aloud → game → reward
}

Step =
  | { type:"intro", audio, image, voiceText? }
  | { type:"word", words?: Word[], mode?: "alphabet", letters?: LetterCard[] }
  | { type:"read_aloud", targets: [{ en, image, audio }] }
  | { type:"game", gameType: "find_object"|"flip_cards"|"match_pairs", config: object }
  | { type:"reward", stars: number, sticker?: string|null,
      encourageAudio?, encourageVoiceText?, encourageCanPic?: bool }
```

`Word`：`{ id, en, zh?, image, audio }`  
缺文件：占位图 + 可选 `flutter_tts(voiceText||en)`；**禁止崩溃与错误弹窗**。

### 5.3 V1 课量

4 单元 · **18 课**（body5 + a1×3 + colors5 + farm5）；字母在 body 之后穿插。

---

## 6. Drift 选型确认与表名

**确认：主库用 Drift（SQLite）。** SharedPreferences 仅存极轻标记（如「首次启动引导已看」）。

建议 database 名：`xiaoya_l0.sqlite`；schema version 从 `1` 起。

| 表名 | 用途 | 关键列（建议） |
|---|---|---|
| `profiles` | 档案（V1 单档案即可） | `id`, `display_name?`, `pace_tier`（默认 `normal`）, `daily_minute_limit`, `daily_soft_cap_minutes`（默认 120）, `read_aloud_enabled`, `read_aloud_sensitivity`, `local_video_enabled`, `external_video_enabled`（默认 false）, `child_text_labels`（默认 false） |
| `lesson_progress` | 课时进度 | `lesson_id` PK, `unit_id`, `status`（`not_started`/`completed`）, `stars_earned`, `completed_at` |
| `daily_log` | 打卡按日 | `date` PK (`YYYY-MM-DD`), `lessons_done`, `minutes_spent`, `target_met` |
| `rewards` | 星星贴纸花园摘要 | 单行或 `id=1`：`stars_total`, `stickers_json`, `garden_items_json`, `streak_current`, `streak_best`, `last_study_date` |
| `reminders` | 按星期提醒 | `weekday`（1–7）, `enabled`, `hour`, `minute` |
| `config_meta` | 包与门禁元数据 | `curriculum_pack_id`, `pack_version`, `parent_gate_enabled`, `updated_at` |

索引：`lesson_progress.unit_id`；`daily_log.date`。  
**不**把课程 JSON 拆进 SQLite；课程只读 assets。

枚举字符串与 JSON/`paceTier` 对齐：`easy|normal|hard`（对应轻松/适中/勤奋）。

---

## 7. 关键路径约定

| 类别 | 目录 | 命名 |
|---|---|---|
| 课包 | `assets/curriculum/` | `l0_base.json`, `lesson_order.json` |
| 词音 | `assets/audio/words/` | `{word_id}.mp3`, `letter_a.mp3`… |
| 提示音 | `assets/audio/prompts/` | `{lessonId}_intro.mp3`, `find_{id}.mp3` |
| 奖励音 | `assets/audio/rewards/` | `great_job.mp3`… |
| 词图 | `assets/images/words/` | `{word_id}.webp` |
| 场景 | `assets/images/scenes/` | `scene_body.webp`… |
| 单元图标 | `assets/images/units/` | `u_body.webp`… |
| 贴纸 | `assets/images/stickers/` | `stk_body.webp`… |
| 吉祥物 | `assets/images/mascot/` | `chick_wave.webp`… |
| 本地视频 | `assets/video/local/` | 可选；V1 默认空 |
| 台账 | 仓库根 `assets_manifest.csv` | 不上架进包 |

旧文档 `assets/img` → 一律 **`assets/images`**。

---

## 8. 推荐依赖（骨架阶段）

| 用途 | 包 |
|---|---|
| 状态 | `flutter_riverpod` |
| 路由 | `go_router` |
| DB | `drift`, `drift_flutter`, `sqlite3_flutter_libs` |
| 音频 | `just_audio` |
| 录音振幅 | `record` |
| 本地通知 | `flutter_local_notifications` |
| TTS 兜底 | `flutter_tts`（可选） |
| 视频 | `video_player`（有本地片再加） |

---

## 9. 主题 Token 映射（对齐 UI）

从 `design/css/tokens.css` 迁到 `lib/core/theme/`：`--color-sky-*`、`--color-coral-*`、`--color-teal-*`、`--color-sun-*`、Fredoka / Nunito / Noto Sans SC。  
儿童主 CTA ≥80dp（平板 ≥96dp）；圆角 ≥16。

---

## 10. 验收挂钩（骨架完成即可测）

1. 断网能打开今日页并进入一课五段（占位资源可）。  
2. 关文字标签仍可靠大按钮走完（语音可暂缺则波纹示意）。  
3. 家长门禁可进节奏档页；外链视频开关默认关。  
4. Drift 能写入并读回一节 `lesson_progress`。  
5. 加课只改 JSON，不改 Widget 树结构。

---

## 11. 文件索引

| 文件 | 绝对路径 |
|---|---|
| 本文（工作区） | `/Users/mac/EnglishLearn/Docs/Flutter约定框架_v1.md` |
| 本文（store） | Project store `docs/Flutter约定框架_v1.md` |
| 内容方案 | `/Users/mac/EnglishLearn/Docs/内容资源方案_v1.md` |
| 课包 | `/Users/mac/EnglishLearn/content/v1/l0_base.json` |
| 课序 | `/Users/mac/EnglishLearn/content/v1/lesson_order.json` |
| TTS 清单 | `/Users/mac/EnglishLearn/content/v1/scripts/tts_utterances.csv` |
| Manifest | `/Users/mac/EnglishLearn/assets_manifest.csv` |

---

## 修订记录

| 版本 | 日期 | 说明 |
|---|---|---|
| v1 | 2026-12-11 | 首版：目录、路由、Drift、JSON schema、拍板默认、先骨架后内容 |
