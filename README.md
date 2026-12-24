# VoiceFlow

**开口前，先看一眼屏幕边缘。** 当其他应用开始使用麦克风，VoiceFlow 会点亮屏幕边框，在输入位置附近显示计时灵动岛。麦克风释放后，提示自动消失。

![彩虹边框与光标上方的拾音计时灵动岛示意图](preview.svg)

## 下载 v1.0

适用于 macOS 14.4 及以上，支持 Apple Silicon 和 Intel。

[下载 DMG](https://github.com/GongYouchai/VoiceFlow/releases/download/v1.0/VoiceFlow-v1.0.dmg) · [下载 ZIP](https://github.com/GongYouchai/VoiceFlow/releases/download/v1.0/VoiceFlow-v1.0.zip) · [校验值](https://github.com/GongYouchai/VoiceFlow/releases/download/v1.0/SHA256SUMS)

1. 打开 DMG 或解压 ZIP，将 VoiceFlow 拖入「应用程序」。如果还在运行旧版 Typeless Glow，请先退出旧版。
2. 打开 VoiceFlow。此版本仅有本地签名，未经 Apple 公证。如果 macOS 阻止打开，请先核对来源和校验值，确认信任后在「系统设置 → 隐私与安全性」中选择「仍要打开」。也可从源码构建。
3. 点击菜单栏的波形图标，选择「预览 10 秒」。橙点代表预览，绿点代表检测到音频输入。关闭设置窗口后，程序继续在菜单栏运行。

## 使用方式

- **边框**提供流星、极光、彩虹等十种光效，可选仅主屏幕或所有屏幕。
- **灵动岛**显示本次连续拾音时长。默认三级定位优先跟随文字光标（字），其次是输入框（框），最后回到屏幕顶部（顶）。也可以跟随鼠标、固定在顶部或关闭。
- **自动启动**可在光效设置中开启。

VoiceFlow 每隔约 120 毫秒通过 Core Audio 检查其他进程是否在使用音频输入，无需逐个配置输入法。可以搭配 Typeless、微信输入法或使用 Whisper 的听写客户端尝试。只有实际打开音频输入才会触发，单纯转写已有文件不会触发。会议、通话和持续占用麦克风的应用也会亮灯。计时表示输入设备的使用时长，无法判断语音识别是否成功。

## 权限与隐私

基础光效无需麦克风或辅助功能权限。光标和输入框定位需要为 VoiceFlow 单独开启「辅助功能」。部分应用无法提供光标坐标，可改用鼠标模式。设置中的「测试定位」可在两分钟内查看微信和 Chrome 的定位结果。

仅「声波律动」会请求麦克风权限，实时测量音量，音频写入 /dev/null，不保存录音。灵动岛内的波形为装饰动画。VoiceFlow 不联网、不上传内容，也不负责语音转文字。

## 从源码构建

安装 Xcode Command Line Tools 后，在仓库根目录运行以下命令。

```sh
./build.sh
open build/VoiceFlow.app
```

运行 `./package.sh` 可在 `build/` 中生成 ZIP、DMG 和 SHA256SUMS。运行 `build/VoiceFlow.app/Contents/MacOS/VoiceFlow --check` 可检查当前音频输入活动。

## 作者

龚有柴 · [MIT License](LICENSE)
