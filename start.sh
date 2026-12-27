#!/usr/bin/env bash
# 在 GitHub Codespaces 里用 QEMU 虚拟运行真 Windows（Server 2025 Core 评估版）
# 用法：./start.sh            首次自动无人值守安装，之后直接启动
#       ./start.sh --reinstall 删虚拟硬盘重装
set -euo pipefail
cd "$(dirname "$0")"

ISO="windows-server-2025-eval.iso"
DISK="windows.qcow2"
DISK_SIZE="${WIN_DISK_SIZE:-40G}"
MEM="${WIN_MEM:-4096}"          # Codespaces 免费档 8G，给 Windows 4G
CPUS="${WIN_CPUS:-2}"
ADMIN_PASSWORD="${WIN_ADMIN_PASSWORD:-Plank123!}"
VNC_DISPLAY=0                    # VNC 5900
NOVNC_PORT=6080

[ -f "$ISO" ] || bash ./download-iso.sh

if [ "${1:-}" = "--reinstall" ]; then
  echo "删除虚拟硬盘重装…"; rm -f "$DISK" .installed
fi

# 生成带密码的 autounattend ISO（Windows Setup 自动读取根目录 autounattend.xml）
mkdir -p .tmp-unattend
sed "s|__WIN_ADMIN_PASSWORD__|$ADMIN_PASSWORD|g" autounattend.xml > .tmp-unattend/autounattend.xml
xorriso -as mkisofs -iso-level 4 -o unattend.iso .tmp-unattend >/dev/null 2>&1 \
  || genisoimage -o unattend.iso .tmp-unattend

FIRST_INSTALL=0
if [ ! -f "$DISK" ]; then
  echo "创建虚拟硬盘 $DISK ($DISK_SIZE，稀疏)…"
  qemu-img create -f qcow2 "$DISK" "$DISK_SIZE"
  FIRST_INSTALL=1
fi

# KVM 可用就用（Codespaces 一般没有 /dev/kvm，退回 TCG 纯模拟）
ACCEL="tcg,thread=multi"
CPU="max"
if [ -w /dev/kvm ]; then ACCEL="kvm"; CPU="host"; echo "检测到 KVM，硬件加速。"; else echo "无 KVM，TCG 纯模拟（安装会慢，耐心等）。"; fi

# noVNC：websockify 把 VNC 5900 转到网页 6080
pkill -f "websockify.*$NOVNC_PORT" 2>/dev/null || true
websockify --web=/usr/share/novnc "$NOVNC_PORT" "localhost:$((5900 + VNC_DISPLAY))" >/tmp/websockify.log 2>&1 &

echo "============================================================"
echo " Windows Server 2025 Core（评估版 180 天）启动中"
echo " 打开 Codespaces 转发的 6080 端口 → noVNC 网页看终端"
echo " 登录：Administrator / $ADMIN_PASSWORD"
if [ "$FIRST_INSTALL" = 1 ]; then
  echo " 首次为无人值守安装（Server Core 无桌面），TCG 下可能 1-3 小时"
  echo " 装完自动重启进 SConfig/cmd 终端，之后 ./start.sh 秒进系统"
fi
echo " Ctrl+C 停机（相当于断电，装完后建议在 Windows 里 shutdown /s /t 0）"
echo "============================================================"

BOOT_ORDER="c"
[ "$FIRST_INSTALL" = 1 ] && BOOT_ORDER="d"

exec qemu-system-x86_64 \
  -machine "q35,accel=$ACCEL" \
  -cpu "$CPU" \
  -smp "$CPUS" \
  -m "$MEM" \
  -drive "file=$DISK,format=qcow2,if=ide,index=0" \
  -drive "file=$ISO,format=raw,if=ide,index=2,media=cdrom,readonly=on" \
  -drive "file=unattend.iso,format=raw,if=ide,index=3,media=cdrom,readonly=on" \
  -boot "order=$BOOT_ORDER,menu=on" \
  -netdev "user,id=net0,hostfwd=tcp::3389-:3389" \
  -device "e1000e,netdev=net0" \
  -vga std \
  -display "vnc=:$VNC_DISPLAY" \
  -usb -device usb-tablet
