# jiyi — 本地端侧个人与代码记忆引擎（预编译发布仓库）

> 本仓库用于公开分发 **jiyi** 的跨平台预编译便携包与安装脚本（源码仓库暂未开源）。反馈问题或建议请直接提交 [GitHub Issues](https://github.com/dwdcth/jiyi-release/issues)。

**jiyi** 是一款纯本地运行、无需 Python 环境的个人与编程记忆引擎，内置 **MCP 服务 + Hooks + 现代 WebUI + 浏览器扩展**，可无缝接入 **Claude Code / Codex CLI / Cursor** 与日常网页/文档沉淀：

- **100% 本地隐私**：默认仅监听 `127.0.0.1:8787`，自动生成随机 `api_key` 与 `0600` 权限配置，数据仅存储在本地 SQLite。
- **开箱即用的轻量分发包（~60–83 MB）**：内置原生 GPU/CPU 加速引擎（Linux/Windows Vulkan + 多指令集 CPU 动态后端；macOS Apple Silicon Metal）、中英双语 WebUI、IDE/浏览器插件与 **2 个自研微调 LoRA**；开源底座模型在首次使用时一键按需从 Hugging Face / 国内镜像站拉取。
- **项目级硬隔离**：多代码仓库自动按 `project` 隔离记忆与上下文，防止跨项目串音。

---

## 一键安装（推荐）

### Linux x86_64 / macOS Apple Silicon (M1–M4)

```bash
curl -fsSL https://raw.githubusercontent.com/dwdcth/jiyi-release/main/install.sh | bash
```

> 可选参数：自定义安装目录 `--dir ~/jiyi`；国内加速可指定代理前缀 `JIYI_GH_PROXY="https://ghfast.top/"`。

### Windows x86_64 (PowerShell)

```powershell
irm https://raw.githubusercontent.com/dwdcth/jiyi-release/main/install.ps1 | iex
```

---

## 手动下载预编译包

前往 [Releases 页面](https://github.com/dwdcth/jiyi-release/releases/latest) 下载对应平台压缩包及 `.sha256` 校验文件：

| 平台 | 文件名 | 加速后端 |
|---|---|---|
| **Linux x86_64** | `jiyi-vX.Y.Z-linux-x86_64.tar.gz` | Vulkan GPU + 14 CPU 指令集自动调度 + 内置中文分词 |
| **macOS ARM64 (M1–M4)** | `jiyi-vX.Y.Z-macos-arm64.tar.gz` | Apple Silicon Metal GPU + Accelerate + 内置中文分词 |
| **Windows x86_64** | `jiyi-vX.Y.Z-windows-x86_64.zip` | Vulkan GPU + 9 CPU 指令集自动调度 + `simple.dll` 中文分词 |

> **macOS 手动解压提示**：因未走 Apple Developer 商业公证，首次手动解压运行前请先在解压目录执行一次：
> ```bash
> xattr -dr com.apple.quarantine .
> ```
> （使用上方 `install.sh` 一键安装脚本已自动处理此步骤。）

---

## 3 步快速上手

### 第 1 步：一键拉取开源底座模型并生成配置

支持 `--mirror` 直连国内镜像站 `https://hf-mirror.com`（不加时也会在 3.5 秒连不通官网时自动切换），内置断点续传与魔数校验：

```bash
# Linux / macOS（若已安装到 ~/.local/bin，可直接运行 jiyi）
jiyi models pull --preset core --mirror --write-config

# Windows PowerShell
.\bin\jiyi.exe models pull --preset core --mirror --write-config
```

可选模型套餐（`--preset`）：

| 套餐 | 包含模型 | 体积 | 适用场景 |
|---|---|---|---|
| `core`（推荐） | `Qwen3.5-0.8B (Q4_K_M)` + `EmbeddingGemma 2` | ~676 MiB | 纯文本记忆、代码编程接入、文档导入、语义检索 |
| `vision` | `core` + `Qwen3.5-0.8B mmproj (F16)` | ~872 MiB | 额外支持截图 / 图片 VLM 视觉理解与 OCR |
| `full` | `vision` + `EmbeddingGemma 2 mmproj` + `Moonshine ZH ASR` | ~1.48 GiB | 额外支持跨模态图片/音频向量检索 + 离线中文语音转写 |

> `--write-config` 会在 `~/.config/jiyi/jiyi.toml`（Windows 为 `%USERPROFILE%\.config\jiyi\jiyi.toml`）自动写入已下载底座路径、内置 2 个微调 LoRA 路径与随机生成的 `api_key`（不打印明文）。

### 第 2 步：启动服务 & 打开 WebUI

```bash
jiyi serve
```

浏览器访问 `http://127.0.0.1:8787/ui`：
- 查看本机登录密钥：
  - Linux / macOS：`grep '^api_key' ~/.config/jiyi/jiyi.toml`
  - Windows PowerShell：`Select-String '^api_key' "$env:USERPROFILE\.config\jiyi\jiyi.toml"`
- 支持手工记录与编辑记忆、按项目筛选、记忆图谱与时间轴浏览、拖拽导入 Markdown 文档与媒体文件。

### 第 3 步：一键接入编程工具与浏览器扩展

```bash
# 接入 Claude Code（项目级 MCP + 自动召回/落库 Hooks）
cd /path/to/your-project
jiyi setup claude-code --hooks --project

# 接入 Codex CLI / Cursor
jiyi setup codex --project-name my-project
jiyi setup cursor --project
```

**浏览器扩展**：位于安装目录的 `integrations/browser-extension/`，在 Chrome / Edge 打开 `chrome://extensions` 开启开发者模式后选择「加载已解压的扩展程序」，在扩展弹窗填入 `http://127.0.0.1:8787` 和上述 `api_key` 即可一键收藏网页片段到指定项目。

---

## 开源组件声明

本软件预编译包包含或链接了多个开源项目（如 `llama.cpp`、`transcribe.cpp`、`simple`、`sqlite-vec` 等），详见 [THIRD_PARTY_LICENSES.md](./THIRD_PARTY_LICENSES.md)。
