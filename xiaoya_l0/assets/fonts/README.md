# Fonts（自托管）

目标：Fredoka（展示）+ Nunito（儿童正文）。OFL 文件放入本目录后，在 `pubspec.yaml` 的 `flutter.fonts` 声明即可。

**当前状态（2026-12-12）**：外网拉取失败（GitHub / jsDelivr 超时或重置），**未打包字体**。
运行时走 `lib/core/theme/app_fonts.dart` 的系统回退：

- 展示 / 儿童：`SF Pro Rounded` → `PingFang SC` → `sans-serif`
- 家长中文：`PingFang SC` / `Hiragino Sans GB`

有稳定网络后可本机放入 `Fredoka-SemiBold.ttf`、`Nunito-Bold.ttf`（勿提交超大 CJK 全量包；中文继续系统字体以省磁盘）。
