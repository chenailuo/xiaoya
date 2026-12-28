# 小芽放映厅的本地制作流程

运行应用只需要已有素材。下面的制作命令用于修改故事、重画游戏零件或更新开发配音，工作目录为仓库根目录。使用 macOS、Xcode 命令行工具、Swift 和 Python 3。短片渲染使用 CoreGraphics 和 AVFoundation，不依赖网络播放器或在线转码。

## 修改短片

1. 在 [episodes.json](../../xiaoya_l0/assets/movies/episodes.json) 设置时长、场景、海报秒数、台词时间及对应小游戏。每个练习序号指向一条从 0 开始计数的台词。三处练习都要在下一句前留出停顿。
2. 在 Scenes、ScenesExtra 或 EverydayScenes 中补充动作。角色与道具由 Swift 矢量绘制，底图在应用的 assets/images/scenes 中。Movie ID、小游戏 ID 和首轮词表要能在 Flutter 中对应起来。
3. speech.py 生成开发版合成语音、轻量拟音和片内混音，检查台词没有重叠。脚本同时更新互动提示。若使用其他音源，先确认授权，留意时长和缓存键。
4. 确认海报、字幕、跟读停顿、片尾游戏和完整返回路径。preview.py 里的亲子玩法也要同步。

```sh
mkdir -p xiaoya_l0/build/theater
python3 scripts/theater/speech.py
swiftc -swift-version 5 -O scripts/theater/*.swift -o xiaoya_l0/build/theater/film
xiaoya_l0/build/theater/film sample train
xiaoya_l0/build/theater/film update train
python3 scripts/theater/preview.py
```

- `sample train` 在构建目录输出 12 帧预览图。换成其他短片 ID 即可单独预览。
- `all` 只生成缺少的 MP4，`update all` 重建全部影片和海报。输出为 H.264、1280 × 720、每秒 24 帧。每集检查时长及音视频轨道。
- `pieces` 根据短片模型导出 Flutter 使用的透明图件。
- `brand-preview` 生成预览，`brand` 更新项目里的 iOS 应用图标、启动图和 Android 启动器图标。
- [本地预览页](../../design/theater.html) 相对引用应用内的影片和海报。保留目录结构即可离线播放。

## 验证

以下命令使用 Flutter 工程目录。模拟器测试创建独立内存数据库，不会把闯关记录写到应用正式数据库。请使用测试模拟器，避免安装测试入口覆盖日常试玩版本。将 DEVICE_ID 设为该模拟器的设备 ID。

```sh
cd xiaoya_l0
flutter pub get
flutter test --no-pub -r expanded
flutter test --no-pub -d "$DEVICE_ID" -r expanded integration_test/lesson_test.dart
flutter test --no-pub -d "$DEVICE_ID" -r expanded integration_test/playground_test.dart
flutter test --no-pub -d "$DEVICE_ID" -r expanded integration_test/shortcuts_test.dart
flutter test --no-pub -d "$DEVICE_ID" --dart-define=PLAY_AFTER_MOVIE=true -r expanded integration_test/cinema_test.dart
flutter build ios --simulator --debug --no-pub --target lib/main.dart
```

- course_walk_test 加速时钟并跳过音频，按屏幕上的小手走完整个课表，检查奖励和进度。
- lesson_test 按实际时长走前两课，覆盖自动进课、跳过录音、翻牌、课程目录、家长引导和五题小测。
- playground_test 覆盖乐园每一项、贴纸与家长页。传入 `--dart-define=CAPTURE_DEMO=true` 可在模拟器临时目录生成测试画面。集成测试退出时测试应用可能被移除。
- shortcuts_test 检查首页直达、切后台、快速点读、退出后返回及中途离开不发奖励。
- cinema_test 默认按真实时间播放、验证进入关联游戏、退出、检查三句停顿。开启 PLAY_AFTER_MOVIE 后还会玩完每集的三轮游戏。调试可用 `--dart-define=ALL_FILMS=false` 只测一集，`--dart-define=START_FILM=3` 从第 4 集开始。
- 麦克风权限、录音回放、蓝牙耳机、系统通知和弱设备性能需要用真机确认。模拟器通过不代表已完成商店发行验收。

## 本轮验收记录

2026 年 12 月 27 日，iPad Pro 13 英寸模拟器。下表记录本次开发验证，计时包含提示停顿和测试操作。测试使用独立数据，正常版通过原应用标识覆盖安装，保留现有进度。

| 项目 | 结果 |
| --- | --- |
| Flutter 自动化测试 | 51 项通过，含 100 节课的加速流程、22 主题擦图、5 个布局尺寸、旧库 v1 和 v2 升级及临时文件清理 |
| 前两课与家长引导 | 2 分 16 秒，自动换课、无录音继续、翻牌、从目录重开、五题小测通过 |
| 原生短片连续验收 | 20 分 58 秒，16 集逐一完成播放、片尾三轮互动、返回和三句停顿，共核对 48 个停顿 |
| 互动乐园 | 9 分 15 秒，18 项全部完成，核对奖励、家长页及达到上限后保留家长入口 |
| 首页与快捷操作 | 21 秒，连续三轮进出、模拟播放中断与返回、快速点读后擦云和听音选图通过。提前退出没有写入完成记录 |
| iOS 编译 | 正常模拟器版本与未签名 Release 构建均成功。两版核对 883 个打包资源文件，内容一致，含 16 个 MP4 和 676 个 WAV |

仍需在实机验证授权、真实录音回放、来电或音频设备切换、长时运行及提醒送达，Android 尚未实测。当前 Flutter SDK 的分析输出有 53 条 Material 导入弃用提示，无错误或警告。iOS 依赖仍使用 CocoaPods，Flutter 提示通知插件还不支持 Swift Package Manager。制作工具中的部分 AVFoundation 同步接口也有弃用提示。发行前请复核依赖兼容性、媒体使用许可和签名配置。
