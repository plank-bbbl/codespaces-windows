<div align="center">

# 🪟 Codespaces Windows

**在 GitHub Codespaces 里虚拟运行真 Windows —— 极简终端版**

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/plank-bbbl/codespaces-windows)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Windows Server 2025](https://img.shields.io/badge/Windows%20Server-2025%20Core-blue)](https://www.microsoft.com/en-us/evalcenter/download-windows-server-2025)
[![QEMU](https://img.shields.io/badge/QEMU-TCG%20%2F%20KVM-orange)](https://www.qemu.org/)

不是模拟器皮肤，不是兼容层。是微软官方 Windows Server 2025 评估版，
跑在 Codespaces 的 QEMU 虚拟机里，Server Core 无桌面、纯终端，最轻。

[一键打开](#-一键打开) · [原理](#-原理) · [使用步骤](#-使用步骤) · [性能说明](#-性能说明) · [常见问题](#-常见问题)

</div>

---

## 🚀 一键打开

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/plank-bbbl/codespaces-windows)

点上面按钮创建 Codespace（免费档 2 核 / 8G / 32G 就够），等它自动装好 QEMU 并下载 ISO，然后：

```bash
./start.sh
```

打开 Codespaces 转发的 **6080 端口**，noVNC 网页里就是 Windows 终端。

| 项目 | 值 |
|---|---|
| 系统 | Windows Server 2025 Standard **Evaluation**（Server Core） |
| 来源 | 微软官方评估中心直链，脚本运行时下载，**ISO 不进仓库** |
| 评估期 | **180 天**（微软评估许可，装后 10 天内需联网激活评估） |
| 登录 | `Administrator` / `Plank123!`（可用 `WIN_ADMIN_PASSWORD` 改） |
| 界面 | noVNC 网页终端（6080），无桌面，SConfig + cmd + PowerShell |

## 🧩 原理

```mermaid
flowchart LR
    A[GitHub Codespaces<br/>2C / 8G Linux] --> B[QEMU<br/>TCG 纯模拟 / KVM]
    B --> C[Windows Server 2025 Core<br/>真 Windows · 纯终端]
    C --> D[VNC :5900]
    D --> E[websockify + noVNC :6080]
    E --> F[浏览器看终端<br/>Codespaces 端口转发]
```

- **devcontainer** 创建时自动装 `qemu-system-x86` + `novnc`，并预下载 ISO；
- **ISO** 从微软官方 fwlink 下载（重定向到 `software-static.download.prss.microsoft.com`），
  校验大小并生成 SHA256，不提交进仓库；
- **无人值守安装**：`autounattend.xml` 选镜像索引 1（Standard Core），
  自动分区、设管理员密码、跳 OOBE，全程不用点鼠标；
- **极简终端**：Server Core 没有桌面，只有 SConfig/cmd/PowerShell，
  这是真 Windows 里最轻的形态，TCG 纯模拟也能跑。

## 📖 使用步骤

1. 点一键按钮创建 Codespace，等 postCreate 跑完（装包 + 下 7.6 GiB ISO，几分钟）；
2. 终端执行 `./start.sh`；
3. Codespaces 弹出 6080 端口转发，点开 noVNC，点 Connect；
4. 首次是无人值守安装（见性能说明，慢），装完自动重启进终端；
5. 登录 `Administrator / Plank123!`，用 `sconfig` 管理、`powershell` 干活；
6. 关机：在 Windows 里 `shutdown /s /t 0`；下次 `./start.sh` 直接进系统，硬盘文件保留在 Codespace 里。
   重装：`./start.sh --reinstall`。

可调参数（环境变量）：`WIN_MEM`（默认 4096）、`WIN_CPUS`（2）、
`WIN_DISK_SIZE`（40G 稀疏）、`WIN_ADMIN_PASSWORD`、`WINDOWS_ISO_URL`（换官方镜像链接）。

## ⚡ 性能说明

说实话，不吹：

- Codespaces 一般**没有 /dev/kvm**，QEMU 走 TCG 纯 CPU 模拟，约真机的 1/10~1/20；
- **首次安装最慢**：Server Core 无人值守安装在 TCG 下可能 **1–3 小时**。
  这是演示项目的代价，装一次，之后启动进终端是分钟级；
- 装好后纯终端（cmd/PowerShell/SConfig）操作流畅；别指望跑桌面和大型软件；
- 有 KVM 的环境（自有 Linux 服务器等）脚本会自动用硬件加速，安装十几分钟；
- Codespaces 免费额度：每月 120 核时（2 核约 60 小时），装机那几小时要算进去，
  不用时记得停 Codespace，别挂机烧额度。

## ❓ 常见问题

**为什么不用桌面版 Windows？**
桌面版更重，TCG 下卡到没法用。Server Core 是真 Windows、纯终端，极简优先。
想换桌面：改 `autounattend.xml` 镜像索引为 2（Standard Desktop Experience），自担卡顿。

**ISO 合法吗？**
微软官方评估版，180 天评估许可，脚本从微软服务器下载，本仓库不分发 ISO。
到期后按微软条款处理（重装评估或买授权）。

**noVNC 黑屏 / 连不上？**
先看终端里 QEMU 是否还在跑；6080 端口要在 Codespaces 的 Ports 面板里确认已转发。
安装早期黑屏几分钟是正常的（TCG 慢）。

**密码忘了？**
默认 `Plank123!`。改过就用你设的 `WIN_ADMIN_PASSWORD`；实在不行 `--reinstall`。

## 📁 文件结构

```
.devcontainer/   Codespaces 环境（装 QEMU/noVNC、预下载 ISO、转发 6080）
download-iso.sh  微软官方评估版 ISO 下载 + 大小校验 + SHA256
autounattend.xml Server Core 无人值守安装配置
start.sh         一键启动（首次自动安装，之后直接进终端）
```

## ⚖️ 许可

本项目脚本 MIT © 2026 鈴木。Windows 为微软商标，评估版使用遵守微软评估许可条款（180 天）。
本项目为演示/学习用途，与微软、GitHub 无隶属关系。

---

<div align="center">Made by <a href="https://github.com/plank-bbbl">鈴木</a> · <a href="https://plankhot.xyz">PlankHot 免费建站</a></div>
