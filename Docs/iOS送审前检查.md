# 小芽 iOS 送审前检查

当前版本仅供内部验收。未签名构建不等同于 App Store 验证通过。

## 已核对的代码和打包行为

- 主应用已打包 PrivacyInfo.xcprivacy，声明没有跟踪、跟踪域或收集的数据类型。C617.1 限于应用容器内文件元数据访问。归档后仍需从 Xcode 导出合并隐私报告，逐项核对第三方 SDK。
- 当前离线版本未发现自带非豁免加密实现，ITSAppUsesNonExemptEncryption 为 NO。新增网络、加密或分析 SDK 时重新评估。[Apple 加密字段](https://developer.apple.com/documentation/bundleresources/information-property-list/itsappusesnonexemptencryption)
- 学习记录保存在本地 SQLite。麦克风首次授权和通知申请在家长区。新安装默认关闭录音，已有安装保留历史偏好。系统权限尚未授予的旧安装可以在家长区关闭后重新开启录音。临时录音在缓存中，退出、切后台或下次启动会尝试清理。
- 验证页和家长设置页可离线阅读隐私政策。修改 xiaoya_l0/assets/privacy.txt 后执行 `python3 scripts/privacy_page.py` 同步网页版。
- 在 xiaoya_l0 下执行 `flutter test --no-pub` 和 `flutter build ios --release --no-codesign --no-pub`。回到仓库根目录执行 `python3 scripts/ios_preflight.py` 检查产物并生成本地媒体清单。清单不能证明授权。

## 上架前仍需完成

1. 确认运营主体、公开支持联系方式、政策生效日期、发行地区及当地儿童隐私要求。发布 [隐私政策](privacy.html) 和支持页，验证无需登录即可访问。填写 App Store Connect 隐私政策 URL 和支持 URL。核对签名归档后再回答隐私问卷。当前仅在设备上处理的数据按 [Apple 收集定义](https://developer.apple.com/app-store/app-privacy-details/) 评估。
2. 按 [审核指南 1.3 和 5.1](https://developer.apple.com/app-store/review/guidelines/) 核对儿童类别、年龄段、家长门、权限说明、无广告与无第三方追踪。用真机测试全新安装、旧版升级、拒绝和撤销权限、录音中断及清理、通知、离线流程。审核备注说明齿轮入口及动态加法验证。
3. 替换开发配音，按实际包中的媒体清单补齐图片、商标、配音、音乐及视频的来源和商用授权凭证。根目录 assets_manifest.csv 是早期示例，不能作为整包授权证明。不得加入私人照片或录音。
4. 复核版本与构建号、签名、截图、分级、审核联系方式及出口合规问卷。完成签名归档和验证后由负责人决定何时提交。当前没有上传或提交审核。

## 正式配音制作

项目已指定 Azure Speech S0、en-US-JennyNeural、语速 -15%。使用 [Azure Speech REST 接口](https://learn.microsoft.com/en-us/azure/cognitive-services/speech-service/rest-text-to-speech)。不向服务传递孩子的录音或学习记录。

- 仓库根目录执行 `python3 scripts/release_voice.py`，默认离线生成台词清单。只在确认付费 S0 资源和费用后，使用本地安全环境变量 SPEECH_KEY 和 SPEECH_REGION，执行 `python3 scripts/release_voice.py --render-s0`。不要把凭据写进项目或客户端。
- 生成内容暂存于 xiaoya_l0/build/release_voice/xiaoya_l0/assets。影片和儿歌需要 macOS 系统 Python、Swift 编译器及本机 build/music 中的原始伴奏。保留这些源文件的私有备份，避免清理构建目录时丢失。遇到台词重叠应修订节奏后重新制作。
- 人工试听字母、孤立词、句尾、鼓励语和所有跟读停顿，对照字幕，确认短片和儿歌无重叠。通过后只替换对应的 WAV、MP4 与海报，保留原有独立音效，重新跑整包测试和授权核查。禁止把缓存、密钥、原始伴奏或续作文件打包。
