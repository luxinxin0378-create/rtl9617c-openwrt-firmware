#!/usr/bin/env bash
# 在云端上游源码根目录执行：替换 feeds 源为已验证可用的镜像组合，并拉取插件。
# 依赖：上游源码已 checkout，位于当前工作目录。
set -euo pipefail

echo "========== 1. 写入 feeds.conf =========="
cat > feeds.conf <<'EOF'
src-git packages https://github.com/openwrt/packages.git
# LuCI 使用 ImmortalWrt 25.12：其概览页 10_system.js 已内置 getCPUInfo 调用，
# rpcd ucode/luci 主脚本也实现了 getCPUInfo/getTempInfo 接口，配合 autocore
# 即可在「架构」行显示 CPU 频率与温度。
src-git luci https://github.com/immortalwrt/luci.git;openwrt-25.12
src-git routing https://github.com/openwrt/routing.git
src-git telephony https://github.com/openwrt/telephony.git
src-git video https://github.com/openwrt/video.git
src-git kenzok8 https://github.com/kenzok8/openwrt-packages.git^17d58810c2a827c51a97e5858d1b1e0559bae63d
src-git rtl9617c https://github.com/crysister/rtl9617c-packages.git
src-git passwallpkgs https://github.com/Openwrt-Passwall/openwrt-passwall-packages.git
src-git passwall https://github.com/Openwrt-Passwall/openwrt-passwall.git
src-git openclash https://github.com/vernesong/OpenClash.git
src-git qmodem https://github.com/FUjr/QModem.git
EOF

echo "========== 2. 更新 feeds =========="
export CURL_OPTIONS="--connect-timeout 30 --max-time 600 --retry 5"
for i in 1 2 3; do
  ./scripts/feeds update -a && break
  echo "feeds update 重试 $i/3"; sleep 5
done
./scripts/feeds install -a

echo "========== 3. 加入 autocore（提供 /sbin/cpuinfo + rpcd 温度/频率接口）=========="
# autocore 位于 coolsnowwolf/lede 的 package/lean/autocore，不是独立 feed。
# 直接 sparse clone 这一个包目录到 package/autocore —— OpenWrt 编译会自动扫描
# package/ 下的 Makefile，无需 feeds 索引（避免 feeds 扫描器对多变体 eval 写法的误判）。
if [ ! -f package/autocore/Makefile ]; then
  TMP_AC=$(mktemp -d)
  git clone --depth=1 --filter=blob:none --sparse \
    https://github.com/coolsnowwolf/lede.git "$TMP_AC/lede"
  ( cd "$TMP_AC/lede" && git sparse-checkout set package/lean/autocore )
  mkdir -p package/autocore
  cp -r "$TMP_AC/lede/package/lean/autocore/." package/autocore/
  rm -rf "$TMP_AC"
fi
echo "autocore 已就位: $(ls package/autocore/ | tr '\n' ' ')"

echo "========== 4. 补装多包 Makefile 未被自动链接的核心包 =========="
# feeds install 对某些多包子包（如 v2ray-geodata 的 geoip/geosite）不会自动建链接，手动补
P=package/feeds/passwallpkgs
[ -d feeds/passwallpkgs/v2ray-geodata ] && ln -sfn ../../../feeds/passwallpkgs/v2ray-geodata "$P/v2ray-geodata"
[ -d feeds/passwallpkgs/xray-core ] && ln -sfn ../../../feeds/passwallpkgs/xray-core "$P/xray-core"

echo "========== 4. feeds 就绪 =========="
ls package/feeds/ | tr '\n' ' '; echo
