# VoiceFlow

简体中文 · [English](README.en.md)

**开口前，先看一眼屏幕边缘。** 当指定的听写应用开始使用麦克风，VoiceFlow 会点亮屏幕边框，在输入位置附近显示计时灵动岛。指定应用停止拾音后，提示自动消失。

![彩虹边框与光标上方的拾音计时灵动岛示意图](preview.svg)

## 下载 v1.1

适用于 macOS 14.4 及以上，支持 Apple Silicon 和 Intel。

[下载 DMG](https://github.com/GongYouchai/VoiceFlow/releases/download/v1.1/VoiceFlow-v1.1.dmg) · [下载 ZIP](https://github.com/GongYouchai/VoiceFlow/releases/download/v1.1/VoiceFlow-v1.1.zip) · [校验值](https://github.com/GongYouchai/VoiceFlow/releases/download/v1.1/SHA256SUMS)

1. 打开 DMG 或解压 ZIP，将 VoiceFlow 拖入「应用程序」。升级前请先退出旧版 VoiceFlow 或 Typeless Glow，再替换应用。
2. 打开 VoiceFlow。此版本仅有本地签名，未经 Apple 公证。如果 macOS 阻止打开，请先核对来源和校验值，确认信任后在「系统设置 → 隐私与安全性」中选择「仍要打开」。也可从源码构建。
3. 点击菜单栏的波形图标，选择「预览 10 秒」。橙点代表预览，绿点代表检测到音频输入。关闭设置窗口后，程序继续在菜单栏运行。

## 使用方式

- **边框**提供流星、极光、彩虹等十种光效，可选仅主屏幕或所有屏幕。
- **灵动岛**显示本次连续拾音时长。默认三级定位优先跟随文字光标（字），其次是输入框（框），最后回到屏幕顶部（顶）。也可以跟随鼠标、固定在顶部或关闭。
- **自动启动**可在光效设置中开启。

## 只在听写时亮灯

点菜单栏波形图标 → 光效设置 → 指定输入法。默认勾选 **Typeless** 和 **微信输入法**。仅微信通话、Zoom 会议、浏览器开会或 OBS 录制时，默认不会触发。会议中同时启动指定听写工具仍会亮灯，结束听写后即使通话继续也会熄灭。

- 使用 Whisper 的独立客户端？点「添加听写应用…」选择对应的 .app。点击「移除」可删除自选应用。取消全部选择会关闭自动提示，手动预览仍可使用。
- VoiceFlow 每约 120 毫秒检查 Core Audio 报告的输入进程，匹配所选应用的标识和 .helper 子进程。未知来源默认忽略。独立录音服务或浏览器内的听写可能无法识别。
- 判断依据是哪个应用正在拾音。若选中的应用一直占用麦克风，提示也会持续。避免添加微信聊天、浏览器、录屏及会议应用。计时仅表示拾音时长，无法判断转写是否成功。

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

运行 `build/VoiceFlow.app/Contents/MacOS/VoiceFlow --test-rules` 可测试应用匹配规则。

## 作者与许可

龚有柴 · v1.1 采用 [MIT + NO CLAUDE (MITNC-1.0)](LICENSE)，排除 Anthropic 及条款所列相关方。源码公开，不属于 OSI 定义的开源软件。[v1.0](https://github.com/GongYouchai/VoiceFlow/tree/v1.0) 仍适用原 MIT 许可。
