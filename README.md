<img src="VoiceGlow.png" width="112" alt="VoiceGlow">

# VoiceGlow

简体中文 · [English](README.en.md)

**听写时，动态边框标出你正在输入的屏幕，光标旁的灵动岛显示拾音时长。** 指定的听写应用停止拾音后，边框和灵动岛会自动消失。

## 多屏办公，只有光标所在的屏幕动起来

![双屏动图示意：光标从左屏文档切到右屏聊天框，再回到文档。流星光效和计时灵动岛跟随光标，另一屏保留静态边框。](dual-display.zh.gif)

在左屏写文档、右屏查资料时，左屏边缘播放你选的动态光效，右屏只保留柔和的静态边框。把文字光标移到右屏的聊天输入框，动态光效也会切到右屏。即使一个窗口横跨两块屏幕，只要能定位文字光标，光效就跟着光标走。

## 灵动岛跟着文字光标走

听写计时就显示在落字的位置附近。换行、回到上一段补一句，或切到另一块屏幕继续写，灵动岛都会跟过去。光标靠近屏幕上沿时，灵动岛会移到下方，方便你一边看文字，一边确认拾音状态。

**灵动岛自动避让。** 系统菜单显示在灵动岛上方。鼠标靠近时，灵动岛会让开，移开后归位。背景略微透明，点击会穿透到下方应用。

要体验这两个功能，请开启[辅助功能](#如何确认辅助功能已开启)，在「光效设置」中选择「所有屏幕」，勾选「显示灵动岛」，将「岛的位置」设为「三级定位」。如果应用不提供光标位置，灵动岛会依次尝试跟随输入框、停靠在屏幕顶部。

![彩虹边框与光标上方的拾音计时灵动岛示意图](preview.svg)

## 下载 v1.5.4

> **辅助功能只需开启一次，后续正常更新通常无需重复授权。** 实测通过应用内更新从 v1.5.1 升至 v1.5.2 后，VoiceGlow 重启后保留了辅助功能权限。

适用于 macOS 14.4 及以上，支持 Apple Silicon 和 Intel。

[下载 DMG](https://github.com/GongYouchai/VoiceGlow/releases/download/v1.5.4/VoiceGlow-v1.5.4.dmg) · [下载 ZIP](https://github.com/GongYouchai/VoiceGlow/releases/download/v1.5.4/VoiceGlow-v1.5.4.zip) · [校验值](https://github.com/GongYouchai/VoiceGlow/releases/download/v1.5.4/SHA256SUMS)

1. 打开 DMG 或解压 ZIP，将 VoiceGlow 拖入「应用程序」。从 VoiceFlow 升级时，先关闭旧版的登录启动并退出旧版。首次启动会迁移光效和输入法选择。请在新版中检查登录启动和辅助功能授权。
2. 打开 VoiceGlow。正式版使用 Developer ID 签名，应用和 DMG 均通过 Apple 公证并附带公证票据。从 v1.5 或更早版本首次升级时，macOS 可能要求重新授予辅助功能或麦克风权限。
3. 点击菜单栏的白底黑色声波图标，选择「预览 10 秒」。橙点代表预览，绿点代表检测到音频输入。关闭设置窗口后，程序继续在菜单栏运行。

<img src="MenuBar.png" alt="VoiceGlow" width="56"> 菜单栏图标，右上角出现橙点时有新版本可用。

窗口顶部的彩色声波横幅显示 VoiceGlow 和版本号，底部是柴犬头像与作者署名 GONG YOUCHAI。将鼠标悬停在菜单栏白底黑色声波图标上也能查看版本，点开菜单可选择「关于 VoiceGlow」。

**完整的光标和输入框跟随功能需要辅助功能权限。** 打开「光效设置」，点击「辅助功能」右侧的「前往授权」，在系统设置中打开 VoiceGlow。授权后，提示会收起，窗口底部显示绿色勾选和「辅助功能已授权」。

| 未授权时的界面示例 | 两项均已授权 |
| --- | --- |
| <img src="settings-pending-zh-Hans.png" width="360" alt="顶部显示辅助功能与可选的麦克风授权入口"> | <img src="settings-zh-Hans.png" width="360" alt="窗口底部显示两项绿色勾选"> |

## 应用内更新

从 VoiceFlow 或 VoiceGlow v1.4 升级需要手动安装一次。自 v1.4.1 起，VoiceGlow 默认每天检查新版。点菜单栏白底黑色声波图标 → **检查更新…** 可随时检查，也可取消勾选「自动检查更新」。发现新版时，按提示安装并重新启动，无需手动解压或替换应用。安装更新时，macOS 可能要求管理员批准。

更新使用 [Sparkle](https://sparkle-project.org/) 验证更新清单与 ZIP 的签名。请将应用放入「应用程序」后再更新。

## 使用方式

- **边框**提供流星、极光、彩虹等十种光效，可选仅主屏幕或所有屏幕。
- **灵动岛**显示本次连续拾音时长。默认三级定位优先跟随文字光标（字），其次是输入框（框），最后回到屏幕顶部（顶）。也可以跟随鼠标、固定在顶部或关闭。
- **自动启动**可在光效设置中开启。

## 只在听写时亮灯

菜单栏白底黑色声波图标 → 光效设置 → 指定输入法。首次使用默认选中 21 款应用。升级保留已保存的选择，如有需要请手动勾选新增应用。

- 中文输入法包括微信、豆包、千问、搜狗、百度。请选择输入法，聊天助手不在默认名单中。
- 独立客户端包括 Typeless、Wispr Flow、Superwhisper、Aqua Voice、Willow Voice、Monologue、VoiceInk、Handy、MacWhisper、Whispering、TypeWhisper、HyperWhisper、OpenSuperWhisper、BetterWispr、EnviousWispr、Buzz。
- Whisper 是模型，VoiceGlow 匹配具体客户端。可通过「添加听写应用…」补充独立客户端。取消全部勾选可关闭自动提示，仍可手动预览。

**通话与会议优先。** 每约 120 毫秒检查一次 Core Audio。选中的听写应用（包括其 .helper 或千问输入法服务）拾音时会自动亮灯。v1.4.2 修复了 macOS CoreSpeech 同时拾音导致 Typeless 光效闪灭的问题。CoreSpeech 单独运行不会亮灯。微信、Zoom、Teams、浏览器或未知进程同时拾音都会让提示熄灭。常见通话应用即使误选也会被拦截。

这是进程判断，无法识别静音会议、仅收听、同一客户端内的会议录音或其他非听写用途。需要全程不显示时请先退出 VoiceGlow。名单按应用标识整理，未经逐款真机验证，单独的录音进程可能漏报。

## 权限与隐私

### 如何确认辅助功能已开启

1. 在「系统设置 → 隐私与安全性 → 辅助功能」中打开 **VoiceGlow**。如果列表里没有它，点「+」从「应用程序」添加。
2. 如果出现下图的系统警告，请先逐项阅读。**图中五项全部显示「撤销」，表示五项都已允许。不要再点「撤销」。** 这是系统列出的广泛访问能力，包括敏感数据和键盘输入。只有在信任此版本并接受全部风险时，才按图中状态选择左下角「允许系统与 App 保护覆盖」。不接受可点「取消」并使用基础边框。
3. 返回 VoiceGlow，确认底部显示「辅助功能已授权」和绿色勾选。在文本框内移动光标，点击「预览 10 秒」后切回文本框，灵动岛显示「字」表示定位到了文字光标。

<img src="accessibility-zh-Hans.svg" width="600" alt="macOS 系统警告示意图，五项均显示撤销，左下角为允许系统与 App 保护覆盖">

图示复现完整授权状态，系统版本不同，措辞可能变化。未逐项验证关闭某一项的影响。详见 [Apple 辅助功能授权说明](https://support.apple.com/zh-cn/guide/mac-help/mh43185/mac)。

### VoiceGlow 权限设置

点击菜单栏白底黑色声波图标 → **光效设置**。顶部只显示尚未授权的项目，已授权的项目会移至底部。两项都授权后，窗口自动缩短。麦克风是可选项，只有「声波律动」需要它。

基础光效无需麦克风或辅助功能权限。光标和输入框定位需要为 VoiceGlow 单独开启「辅助功能」。部分应用无法提供光标坐标，可改用鼠标模式。设置中的「测试定位」可在两分钟内查看微信和 Chrome 的定位结果。

仅「声波律动」会请求麦克风权限，实时测量音量，音频写入 /dev/null，不保存录音。灵动岛内的波形为装饰动画。VoiceGlow 不上传音频或输入内容，也不负责语音转文字。更新检查和下载会连接 GitHub。

## 从源码构建

本地构建默认使用临时签名。正式发布时，将 `VOICEGLOW_SIGN_IDENTITY` 设为 Developer ID Application 证书的完整名称，并保持开发团队与应用标识一致。使用 `notarytool store-credentials` 在钥匙串中配置公证凭据，默认名称为 `VoiceGlow`，可通过 `VOICEGLOW_NOTARY_PROFILE` 指定其他名称。`./package.sh` 会公证正式签名的应用和 DMG，并附加公证票据。

首次构建会下载并核对 Sparkle 2.11.1 的 SHA-256。安装 Xcode Command Line Tools 后，在仓库根目录运行以下命令。

```sh
./build.sh
open build/VoiceGlow.app
```

运行 `./package.sh` 可在 `build/` 中生成 ZIP、DMG 和 SHA256SUMS。运行 `build/VoiceGlow.app/Contents/MacOS/VoiceGlow --check` 可检查当前音频输入活动。

运行 `build/VoiceGlow.app/Contents/MacOS/VoiceGlow --test-rules` 可测试应用匹配规则。

## 作者与许可

龚有柴 · v1.5.4 采用 [MIT + NO CLAUDE (MITNC-1.0)](LICENSE)，排除 Anthropic 及条款所列相关方。源码公开，不属于 OSI 定义的开源软件。[v1.0](https://github.com/GongYouchai/VoiceGlow/tree/v1.0) 仍适用原 MIT 许可。
