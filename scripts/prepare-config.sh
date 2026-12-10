#!/usr/bin/env bash
# 合并 common.config + 机型 config，切换 profile，然后 defconfig 并校验。
# 用法：prepare-config.sh <profile> <openwrt源码目录>
set -euo pipefail

PROFILE="${1:?Usage: prepare-config.sh <profile> <src>}"
SRC="${2:?Usage: prepare-config.sh <profile> <src>}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
COMMON="$ROOT/configs/common.config"
DEVICE="$ROOT/configs/${PROFILE}.config"

[ -f "$COMMON" ] || { echo "缺少 $COMMON" >&2; exit 1; }
[ -f "$DEVICE" ] || { echo "缺少 $DEVICE" >&2; exit 1; }

echo "========== 强制 LuCI 默认语言为中文 =========="
# 本地固件是把 feeds/luci/modules/luci-base/root/etc/config/luci 的
# `option lang 'auto'` 改成 `option lang 'zh_cn'` 实现的。云端 checkout 的是原始上游，
# 这里在 feeds install 之后同样改写，确保刷机后无论浏览器语言都显示简体中文。
LUCI_CFG_CANDIDATES=(
  "$SRC/feeds/luci/modules/luci-base/root/etc/config/luci"
  "$SRC/package/feeds/luci/luci-base/root/etc/config/luci"
)
for lf in "${LUCI_CFG_CANDIDATES[@]}"; do
  if [ -f "$lf" ]; then
    # 官方 luci 用 `option lang 'auto'`（带引号），ImmortalWrt 25.12 用 `option lang auto`
    # （不带引号），两种写法都要兼容，否则强制中文会失效。
    sed -i "s/option lang 'auto'/option lang 'zh_cn'/; s/option lang auto/option lang 'zh_cn'/" "$lf"
    echo "已改写: $lf -> $(grep 'option lang' "$lf")"
  fi
done

echo "========== 合并配置: common + $PROFILE =========="
cat "$COMMON" "$DEVICE" > "$SRC/.config"

# 确保只选中一个 device profile
sed -i '/^CONFIG_TARGET_rtl9617c_generic_DEVICE_.*=y$/d' "$SRC/.config"
echo "CONFIG_TARGET_rtl9617c_generic_DEVICE_${PROFILE}=y" >> "$SRC/.config"

# 复制 files/ 覆盖层（如存在）：强制中文已在 common.config 的 luci 配置中
if [ -d "$ROOT/files" ]; then
  mkdir -p "$SRC/files"
  cp -r "$ROOT/files/." "$SRC/files/"
  echo "已复制 files/ 覆盖层"
fi

echo "========== defconfig =========="
cd "$SRC"
export FORCE_UNSAFE_CONFIGURE=1
make defconfig > /tmp/defconfig-${PROFILE}.log 2>&1 || {
  tail -40 /tmp/defconfig-${PROFILE}.log; exit 1; }

echo "========== 配置校验 =========="
grep -q '^CONFIG_TARGET_rtl9617c=y' .config || { echo "::error::目标平台未选中"; exit 1; }
grep -q '^CONFIG_TARGET_rtl9617c_generic=y' .config || { echo "::error::Subtarget 未选中"; exit 1; }
N=$(grep -c '^CONFIG_TARGET_rtl9617c_generic_DEVICE_.*=y' .config || true)
[ "$N" -eq 1 ] || { echo "::error::应只选中 1 个机型，实际 $N"; exit 1; }

# 关键插件校验（defconfig 后真实生效）
for p in luci-app-qmodem-next qmodem luci-app-passwall luci-app-openclash \
         ddns-go ddnsto adblock-fast luci-app-rtl9617c-pe luci-app-rtl9617c-pon \
         luci-app-rtl9617c-fxs luci-app-rtl9617c-qos-v2 autocore-arm; do
  grep -q "^CONFIG_PACKAGE_${p}=y" .config || echo "::warning::${p} 未在最终配置中启用"
done
# 内核：只要 Xray + USB 驱动
grep -q '^CONFIG_PACKAGE_xray-core=y' .config || echo "::warning::xray-core 未启用"
grep -q '^CONFIG_PACKAGE_kmod-usb-core=y' .config || echo "::warning::USB 驱动未启用"
# 简体中文：这套 OpenWrt 用 PACKAGE_luci-i18n-base-zh-cn 直接选中（非 LUCI_LANG_zh_Hans）
grep -q '^CONFIG_PACKAGE_luci-i18n-base-zh-cn=y' .config || echo "::warning::简体中文语言包未启用"

echo "校验通过: $(grep '^CONFIG_TARGET_rtl9617c_generic_DEVICE_.*=y' .config)"
