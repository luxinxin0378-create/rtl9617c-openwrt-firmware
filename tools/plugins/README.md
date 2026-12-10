# 附加插件包（ddns-go / ddnsto / AdGuard Home）

本目录提供三个常用插件的**独立安装包**，可按需安装到本仓库的 RTL9617C 固件，**不影响出厂固件本身**。

| 插件 | 作用 | 版本 |
|---|---|---|
| **ddns-go** | 动态域名解析（支持阿里云、腾讯云、Cloudflare、DNSPod 等） | 6.17.8 |
| **ddnsto** | DDNS.to 内网穿透（无需公网 IP） | 4.2.2（aa64 / standard） |
| **AdGuard Home** | 全网络 DNS 广告与追踪过滤、DNS 仪表盘 | 1.0.1 |

## ⚠️ 重要：包格式是 `.apk`，不是 `.ipk`

本仓库固件基于上游 `refactor` 分支，`CONFIG_USE_APK=y`，使用 **apk** 作为包管理器（`apk-mbedtls`）。因此安装命令是 `apk add`，**不是** `opkg install`。

所有包均为 **aarch64_cortex-a53（musl）** 架构，与 RTL9617C 固件完全匹配。

## 文件清单

| 文件 | 说明 |
|---|---|
| `ddns-go-6.17.8-r1.apk` | ddns-go 主程序 |
| `luci-app-ddns-go-*.apk` | ddns-go 的 LuCI 管理界面 |
| `ddnsto-4.2.2~aa64-r1.apk` | ddnsto 主程序（aarch64 预编译版） |
| `luci-app-ddnsto-*.apk` | ddnsto 的 LuCI 管理界面 |
| `adguardhome-1.0.1-r1.apk` | AdGuard Home 主程序 |
| `luci-app-adguardhome-*.apk` | AdGuard Home 的 LuCI 管理界面（**不含**二进制，需搭配上面的主程序包） |

## 安装方法

### 方法一：命令行（推荐）

把需要的 `.apk` 文件上传到设备的 `/tmp` 目录（可用 `scp` 或 LuCI 的文件传输），然后执行：

```sh
cd /tmp

# ddns-go（主程序 + 界面）
apk add --allow-untrusted ddns-go-6.17.8-r1.apk luci-app-ddns-go-*.apk

# ddnsto（主程序 + 界面）
apk add --allow-untrusted ddnsto-4.2.2~aa64-r1.apk luci-app-ddnsto-*.apk

# AdGuard Home（主程序 + 界面，两个都要装）
apk add --allow-untrusted adguardhome-1.0.1-r1.apk luci-app-adguardhome-*.apk
```

> `--allow-untrusted` 是因为这些包是本地文件、非官方签名源；包名来自本仓库，校验值见 [`../sha256sums.txt`](../sha256sums.txt)。

安装后刷新 LuCI 页面（可能需要清除浏览器缓存），在菜单中即可看到：
- ddns-go：服务 → ddns-go
- ddnsto：服务 → ddnsto
- AdGuard Home：服务 → AdGuard Home

### 方法二：LuCI 网页上传

如果固件带 `luci-app-apk`（部分版本有），可在「系统 → 软件包」中上传 `.apk` 安装。若页面没有上传入口，请用方法一。

## 依赖说明

- 三个主程序包已包含运行所需的 Go 运行时依赖，`ddns-go` 与 `adguardhome` 还会依赖 `ca-bundle/ca-certs`（固件已预置）。
- `luci-app-ddnsto` 依赖 `block-mount`。
- `luci-app-adguardhome` 依赖 `ca-certs`、`curl`、`wget-ssl`（固件已预置）；其 `INCLUDE_binary` 选项默认关闭，因此**必须同时安装独立的 `adguardhome` 主程序包**才有实际程序。

## 首次配置提示

- **ddns-go**：安装后访问 `http://<路由器IP>:9876` 或在 LuCI 中配置，先到对应云服务商创建 Access Key / Token。
- **ddnsto**：需到 [ddnsto 官网](https://www.ddnsto.com/) 获取令牌，在 LuCI 页面填入。
- **AdGuard Home**：首次启动会进入设置向导，管理端口默认 3000（注意与 LuCI 的 80 端口不冲突）；如需接管全网络 DNS，还需在「网络 → DHCP/DNS」把 DNS 指向路由器自身，或让 AdGuard Home 监听 53 端口并关闭系统 dnsmasq 的 DNS 占用。

## 来源与许可

这些包由本仓库基于上游源码编译/打包，来源：

- ddns-go：[jeessy2/ddns-go](https://github.com/jeessy2/ddns-go)（MIT）
- ddnsto：[koolcenter 官方预编译包](https://fw0.koolcenter.com/binary/ddnsto/linux-binary/)（经 kenzok8 OpenWrt feed 打包）
- AdGuard Home：[AdguardTeam/AdGuardHome](https://github.com/AdguardTeam/AdGuardHome)（GPL-3.0）
- LuCI 界面：[kenzok8/openwrt-packages](https://github.com/kenzok8/openwrt-packages)、[openwrt/luci](https://github.com/openwrt/luci)

编译基于本仓库固件同一套源码（commit `57c1733`）与 aarch64 toolchain（GCC 15.3.0 + musl），编译日期 2026-12-10。
