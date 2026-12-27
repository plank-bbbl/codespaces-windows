#!/usr/bin/env bash
# Codespaces 创建后自动运行：装 QEMU + noVNC，预下载 Windows 评估版 ISO
set -euo pipefail
cd "$(dirname "$0")/.."

echo "==> 安装 QEMU / noVNC / 工具"
sudo apt-get update -y
sudo apt-get install -y --no-install-recommends \
  qemu-system-x86 qemu-utils novnc websockify xorriso curl ca-certificates

echo "==> 预下载 Windows Server 2025 Evaluation ISO（微软官方，约 7.6 GiB）"
bash ./download-iso.sh

echo "==> 完成。运行 ./start.sh 启动 Windows，端口 6080 打开 noVNC。"
