#!/usr/bin/env bash
# 从微软官方下载 Windows Server 2025 Evaluation ISO（180 天评估版）
# 官方入口：https://www.microsoft.com/en-us/evalcenter/download-windows-server-2025
# fwlink 为微软官方直达链接，重定向到 software-static.download.prss.microsoft.com
set -euo pipefail
cd "$(dirname "$0")"

ISO="windows-server-2025-eval.iso"
URL="${WINDOWS_ISO_URL:-https://go.microsoft.com/fwlink/?linkid=2345730&clcid=0x409&culture=en-us&country=us}"
# 2026-12-27 实测 HEAD：26100.32230 SERVER_EVAL_x64FRE_en-us.iso
EXPECTED_SIZE="${WINDOWS_ISO_SIZE:-8152356864}"

if [ -f "$ISO" ]; then
  SIZE=$(stat -c%s "$ISO")
  if [ "$SIZE" = "$EXPECTED_SIZE" ]; then
    echo "ISO 已存在且大小正确：$ISO ($SIZE bytes)，跳过下载。"
    exit 0
  fi
  echo "ISO 已存在但大小不对（$SIZE != $EXPECTED_SIZE），断点续传/重下。"
fi

echo "下载中（约 7.6 GiB，Codespaces 网络通常几分钟）：$URL"
curl -L --fail --retry 3 -C - -o "$ISO" "$URL"

SIZE=$(stat -c%s "$ISO")
echo "下载完成：$ISO ($SIZE bytes)"
if [ "$SIZE" != "$EXPECTED_SIZE" ]; then
  echo "警告：大小与预期不一致（微软可能刷新了评估版镜像）。" >&2
  echo "如需更新预期大小：WINDOWS_ISO_SIZE=$SIZE ./download-iso.sh" >&2
  # 不直接失败：镜像刷新后大小变化是正常的，QEMU 能否启动以实际为准
fi
sha256sum "$ISO" | tee "$ISO.sha256"
