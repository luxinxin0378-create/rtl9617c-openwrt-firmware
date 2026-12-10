# RTL9617C OpenWrt 预编译固件

本仓库存放 **Realtek RTL9617C（Taurus）** 平台路由器/光猫一体机的 OpenWrt 预编译固件，覆盖 8 个机型 profile。

> **2026-12-09 更新**：固件已基于上游最新 `57c1733` 重新编译（原 `fe6378c`）。本次更新修复了 2.5G 网口 10/100M 协商问题、改进了 Realtek WiFi 6（8852CE / 8192XBE）固件与驱动，并新增天邑 TYFZA1 的 4GE 及 ASIC 硬件变体；U-Boot 镜像同步更新（改进按住 Reset 进入 Web 恢复页的检测）。旧版固件保留在仓库的 `archive/` 目录。

## 固件来源（重要）

这些固件**并非本仓库原创**，而是基于原作者 **[lyq1996](https://github.com/lyq1996)** 的开源项目编译生成：

- **上游源码仓库**：[lyq1996/rtl9617c-openwrt](https://github.com/lyq1996/rtl9617c-openwrt)
- **编译分支**：`refactor`（该仓库的默认分支）
- **源码提交**：`57c1733198a8f644698194612992c32056488768`（2026-12-09，Merge PR #21 2.5G 网口 10/100M 协商修复）
- **上游相关工具仓库**：`rtl9617c-uboot`、`rtl9617c-factory`、`rtl9617c-migration-tools`、`rtl9617c-wfo`（同为 lyq1996 所有）

本仓库的作用是**按上游各机型的编译配置（profile）逐一编译出可刷写的固件镜像并集中分发**，便于下载使用。固件源码版权归原作者及 OpenWrt / GNU 等上游项目所有，采用 **GPL-2.0** 及相关许可证。

## 支持机型

对应上游 `target/linux/rtl9617c/image/Makefile` 中的 8 个 profile：

| 厂商 | 型号 | 网口变体 | Profile 标识 | 特性说明 |
|---|---|---|---|---|
| 友华 Youhua | PT1500-H10 | 2.5G | `youhua_pt1500_h10_2p5g` | 含 FXS 语音支持；与 H01 共用镜像 |
| 友华 Youhua | PT1500-H01 | 2.5G | `youhua_pt1500_h01_2p5g` | 无语音模块 |
| 友华 Youhua | PT1570-H10-CU | 2.5G | `youhua_pt1570_h10_cu_2p5g` | 双频 Wi-Fi + WFO 硬件卸载 |
| 友华 Youhua | PT1570-R10 | 4GE | `youhua_pt1570_r10_4ge` | 双频 Wi-Fi + WFO 硬件卸载 |
| 天邑 Tianyi | TYFZA1 | 2.5G（FPGA） | `tianyi_tyfza1_2p5g` | 双频 Wi-Fi + WFO + FXS 语音 |
| 天邑 Tianyi | TYFZA1 | 4GE（FPGA） | `tianyi_tyfza1_4ge` | **新增**，4 千兆口版本 |
| 天邑 Tianyi | TYFZA1 | 2.5G ASIC | `tianyi_tyfza1_2p5g_asic` | **新增**，V1.0.5+ 硬件（UMM1001M 硬连线 OLT） |
| 天邑 Tianyi | TYFZA1 | 4GE ASIC | `tianyi_tyfza1_4ge_asic` | **新增**，4GE 的 V1.0.5+ 硬件 |

> ⚠️ **天邑 TYFZA1 的 FPGA 与 ASIC 变体不可混刷**：ASIC 版是 V1.0.5+ 的新 PCB（UMM1001M 硬连线 FTTR OLT、LED 引脚映射不同），boot.bin 与固件都不同。刷机前务必按硬件版本（V1.0.4 = FPGA / V1.0.5+ = ASIC）选择对应镜像。
>
> 注意：上游 `rtl9617c-uboot` / `migration-tools` 支持的 TYFCA1 全系、PT1500-H10-CT、PT1570-H10-CT 等机型，在当前 OpenWrt 源码的 `refactor` 分支中**暂无对应编译 profile**，故未提供固件。但这些机型的 **U-Boot 引导镜像**已在 [`tools/uboot/`](tools/uboot/) 中提供。

## 刷机工具

本仓库 [`tools/`](tools/) 目录收录了刷机/迁移所需的工具，均来自原作者仓库的官方 Release 或按上游源码编译：

| 文件 | 来源 | 架构 / 用法 |
|---|---|---|
| `rtl9617c-migration-tools` | [官方 Release v0.4.0](https://github.com/lyq1996/rtl9617c-migration-tools/releases/tag/v0.4.0) | aarch64 静态二进制，上传到设备 `/tmp` 执行；内置 5.10 / 6.18 内核模块与全部机型配置（含 PT1570-R10-CU-4GE） |
| `rtl9617c-factory` | [官方 Release v1.0](https://github.com/lyq1996/rtl9617c-factory/releases/tag/v1.0) | x86_64 Linux（musl 静态），在电脑上处理原厂分区镜像、生成 Factory 分区 |
| `tools/uboot/*.boot.bin` | [rtl9617c-uboot](https://github.com/lyq1996/rtl9617c-uboot) 源码编译（commit `13103611`） | 完整 mtd0 引导镜像，正常 U-Boot 刷写路径；8 个机型/版本。本次更新含 failsafe 按键检测修复 |
| `tools/uboot/*.fip.bin` | 同上 | FIP 槽镜像，用于 BL2 Xmodem `F` 救砖恢复 |
| `tools/uboot/*.manifest.json` | 同上 | 每个镜像的输入/输出 SHA-256 清单 |

U-Boot 镜像均通过上游 `build.sh` 的完整校验（签名链、内容哈希、与原厂备份的字节比对，全部 `ALL CHECKS PASSED`）。

### 附加插件（`tools/plugins/`）

[`tools/plugins/`](tools/plugins/) 提供 **ddns-go、ddnsto、AdGuard Home** 三个常用插件的独立安装包（含 LuCI 界面），按需安装、不改变固件本身。注意本固件使用 **apk** 包管理器，安装用 `apk add`（不是 `opkg`）。详见 [`tools/plugins/README.md`](tools/plugins/README.md)。

关于 **PT1570-R10 的上游支持情况**，见 [`PT1570-R10-SUPPORT.md`](PT1570-R10-SUPPORT.md)。

## 固件文件说明

每个机型提供两种 `.itb` 镜像：

- **`*-squashfs-sysupgrade.itb`**（约 14 MB）：正式系统镜像，用于从已有 OpenWrt 系统升级，或在已完成引导环境部署后刷入。
- **`*-initramfs-recovery.itb`**（约 16 MB）：带 initramfs 的恢复镜像，用于首次救砖/恢复、临时启动。

文件命名格式：`openwrt-rtl9617c-generic-<profile>-<类型>.itb`

## 编译信息

| 项目 | 值 |
|---|---|
| 目标平台 | `rtl9617c/generic`（aarch64, cortex-a53） |
| 内核版本 | Linux 6.18 |
| 工具链 | OpenWrt GCC 15.3.0 + musl |
| 构建版本号 | `r0-57c1733` |
| 编译日期 | 2026-12-10 |
| 管理界面语言 | **默认简体中文（`zh_cn`，强制，不随浏览器语言变化）**；如需英文可在 LuCI「System → System → Language」手动切换 |
| 状态页信息 | LuCI「状态 → 系统 → 系统信息」的**架构行后直接显示实时 CPU 频率与温度**（由 autocore 提供 `/sbin/cpuinfo`，如 `ARMv8 Processor x 4 (1000MHz, 45.2°C)`），无需进终端敲命令 |
| 默认预置组件 | PON 控制、QoS、PE 硬件卸载、LuCI（ImmortalWrt 25.12 + Argon 主题 + 中文包）、网络调试工具、透明代理相关内核模块 |
| 内置插件 | 见下方「内置插件清单」（随每次编译自动同步） |
| 关于内核 | 见下方「内置插件清单」说明 |

<!-- PLUGINS_BEGIN -->
### 内置插件清单

> 下列插件已编译进固件，刷机即用。本清单由编译配置自动生成，每次发布固件时同步更新。

| 插件 | 功能 |
|---|---|
| PassWall | 代理工具客户端（LuCI 界面） |
| OpenClash | 代理工具客户端（LuCI 界面） |
| Adblock-Fast | 轻量 DNS 去广告（黑名单拦截） |
| ddns-go | 动态域名解析 DDNS |
| ddnsto | 内网穿透 / 远程访问 |

**关于代理内核**：PassWall 已内置代理内核：**Xray**。 OpenClash **不含** clash/meta 内核，需自行放置内核文件到 `/etc/openclash/core/`。
<!-- PLUGINS_END -->

## 刷机前必读

> 📖 **完整刷机步骤见 [`tools/刷机教程.md`](tools/刷机教程.md)**（备份 → 刷 U-Boot → Web 恢复页刷固件，含救砖流程）。

1. **先确认机型与固件 profile 严格对应**，不同硬件变体（2.5G / 4GE、H10 / H01）不可混刷。
2. RTL9617C 平台通常涉及 U-Boot / 分区布局的迁移。刷机前请务必阅读上游文档：
   - [rtl9617c-uboot](https://github.com/lyq1996/rtl9617c-uboot)（支持机型与 Web Failsafe）
   - [rtl9617c-migration-tools](https://github.com/lyq1996/rtl9617c-migration-tools)（原厂固件迁移）
   - [rtl9617c-factory](https://github.com/lyq1996/rtl9617c-factory)（Factory 分区生成）
3. 首次部署建议先用 `*-initramfs-recovery.itb` 通过恢复环境启动，确认正常后再刷 `sysupgrade`。
4. **刷机有风险，可能导致设备变砖**。请自行备份原厂固件（尤其是 `factory` / `ubi_device` 校准分区）。

## 校验

每个固件的 SHA-256 校验值见 [`sha256sums.txt`](sha256sums.txt)。下载后建议先校验再使用：

```sh
sha256sum -c sha256sums.txt
```

U-Boot 镜像的逐项校验清单见各 `tools/uboot/*.manifest.json`；命令行工具的官方校验值见 `tools/factory-sha256sums.txt`。

## 免责声明

本仓库仅提供按上游开源项目编译的二进制固件镜像，**不提供任何担保**。固件按“原样”提供，刷机和使用的一切后果由使用者自行承担。如需技术支持、Bug 反馈或功能请求，请前往[上游源码仓库](https://github.com/lyq1996/rtl9617c-openwrt)联系原作者。

## 许可证

固件源码遵循 GPL-2.0 及上游各组件许可证；详情参见[上游仓库 LICENSE](https://github.com/lyq1996/rtl9617c-openwrt/blob/refactor/LICENSE)。
