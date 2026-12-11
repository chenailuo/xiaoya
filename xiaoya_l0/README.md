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

## 跟读 / 音频 / 插画 / 字体

- 跟读：更大麦克风按钮 + 录音/夸奖动效；预录提示（`say_with_me` / `nice_try` / `great_job`）；无打分羞辱，小声可再试，第二次温柔放行；拒权可用跳过图标。
- 示范音：课包路径仍写 `.mp3`；`VoicePromptPlayer` 自动回退同名临时 `.wav`（`scripts/gen_interim_tts_say.sh`）。**无 Azure key**，正式 TTS 后置。
- 花园：点托盘摆放；点已摆贴纸/拖到回收条/双击收回；空状态以吉祥物+表情为主。
- 玩玩学：已解锁大图入口；空状态点小鸡回「今天」；默认无字（家长开「儿童文字」才显示标题）。
- 插画：扁平自产 WebP（`../scripts/gen_xiaoya_illustrations.py`）；`canPics` 仅结算彩蛋。
- 字体：**未自托管**（外网拉取 OFL Fredoka/Nunito 失败）。见 `assets/fonts/README.md`；运行回退系统圆体 / PingFang，不引入 CDN。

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
