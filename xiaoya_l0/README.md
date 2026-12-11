# 小芽 L0 · Flutter App

包名：`com.xiaoya.l0learn` · 显示名：小芽  
栈：Riverpod + Drift + go_router · iPad 横屏优先，兼顾手机

## 本机运行

```bash
export PATH="/Users/mac/development/flutter/bin:$PATH"
cd /Users/mac/EnglishLearn/xiaoya_l0
flutter pub get
flutter run -d macos
# 或：flutter devices 后 flutter run -d <id>
```

若 `pod` 报错：`gem install --user-install cocoapods`，并把 `~/.gem/ruby/*/bin` 加入 PATH。

## 已实现

- 今日学习首页（平板双栏 / 手机单列）
- 课时五段：开场 / 听词 / 跟读（点击模拟）/ 小游戏 / 发奖（星星+彩纸）
- 家长门禁 + 轻松/适中/勤奋 + 10/15/20 分钟 + 按星期本地通知
- 课包 JSON；进度/奖励/提醒 Drift；计划引擎默认「适中」
- 日软上限约 120 分钟温和提示；学完可进玩玩/花园

## 检查

```bash
flutter analyze   # No issues
flutter test      # 闭环 + 课包 + 三屏挂载
```
