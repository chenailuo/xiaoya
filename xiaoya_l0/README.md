# 小芽 L0 · Flutter App

包名：`com.xiaoya.l0learn` · 显示名：小芽  
栈：Riverpod + Drift + go_router · iPad 横屏优先，兼顾手机

## 本机运行

```bash
export PATH="/Users/mac/development/flutter/bin:$HOME/.gem/ruby/2.6.0/bin:$PATH"
cd /Users/mac/EnglishLearn/xiaoya_l0
flutter pub get
# iPad 模拟器（推荐）
flutter devices
flutter run -d <iPad-simulator-id>
# 或 macOS
flutter run -d macos
# 独立可运行（AOT）
flutter build macos --release && open build/macos/Build/Products/Release/l0learn.app
```

CocoaPods：本工程已去掉 `sqlite3_flutter_libs`，改用系统 SQLite（Apple）。若 `pod` 异常：`gem install --user-install cocoapods`。

## 检查

```bash
flutter analyze
flutter test
```

## 截图（AUTO_SHOT）

```bash
flutter build macos --release \
  --dart-define=AUTO_SHOT=true \
  --dart-define=SHOT_ROUTE=/today \
  --dart-define=SHOT_LABEL=flutter-mac-today
# 临时关闭 sandbox 后运行二进制，PNG 写入 /tmp/xiaoya_shots/
```
