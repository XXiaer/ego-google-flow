# Ego Google Flow

这个 Codex 技能通过 Ego 浏览器的已有登录会话操作 Google Flow。提出实际生成请求后，Codex 会打开 Flow 代理、核对生成参数和点数、跟进进度、下载原片并用 FFmpeg 检查文件。

默认使用 Omni 1.2 Flash，生成 1 条 8 秒、720p、16:9 的视频。可以在请求里指定其他规格。生成可能消耗 Google Flow 点数，按页面显示的方案和报价执行。

## 在 Windows 上安装

先准备 Codex、Ego 浏览器及其 `ego-browser` 技能、Git 和 FFmpeg。在 Ego 中登录能使用 Flow 的 Google 账号。确保 PowerShell 可以运行 `ego-browser skill` 和 `ffmpeg -version`。

在希望保留仓库的目录中运行以下命令。已有同名技能时脚本会停止，避免覆盖原安装。

```powershell
git clone https://github.com/XXiaer/ego-google-flow.git
if ($LASTEXITCODE -ne 0) { throw 'Clone failed' }
$source = (Resolve-Path '.\ego-google-flow\skills\ego-google-flow').Path
$target = Join-Path $HOME '.codex\skills\ego-google-flow'
if (Test-Path -LiteralPath $target) { throw 'Skill already installed' }
New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
New-Item -ItemType Junction -Path $target -Target $source
```

目录联接指向本地克隆。保留该目录，在其中运行 `git pull --ff-only` 即可更新技能。

## 验证与使用

在 PowerShell 里测试连接。该命令只打开 Flow 并检查页面，成功后关闭测试页，不会创建项目或生成视频。

```powershell
ego-browser skill
& "$HOME\.codex\skills\ego-google-flow\scripts\connect-flow.ps1" -CheckOnly
```

新开一个 Codex 会话，输入“用 $ego-google-flow 检查 Google Flow 连接，不生成视频”即可测试技能调用。连接脚本负责打开页面，后续操作由 Codex 根据 [SKILL.md](skills/ego-google-flow/SKILL.md) 执行。

技能允许自动调用。若希望跨项目固定使用这条流程，可将下面一行追加到个人 `~/.codex/AGENTS.md`。

> 每次用户要求实际生成 AI 视频时，自动加载并执行 `$ego-google-flow`，优先使用 Ego 浏览器、Google Flow 代理和 Omni 1.2 Flash。用户明确指定其他方式时遵循当次要求。仅写提示词、检查连接、查询状态或剪辑已有视频时不提交新生成。

登录、验证码和人工验证需要本人处理。请勿提交浏览器凭据、下载签名链接或个人项目数据。
