# RTL9617C OpenWrt 预编译固件

本仓库存放 **Realtek RTL9617C（Taurus）** 平台路由器/光猫一体机的 OpenWrt 预编译固件，覆盖 5 个机型。

## 固件来源（重要）

这些固件**并非本仓库原创**，而是基于原作者 **[lyq1996](https://github.com/lyq1996)** 的开源项目编译生成：

- **上游源码仓库**：[lyq1996/rtl9617c-openwrt](https://github.com/lyq1996/rtl9617c-openwrt)
- **编译分支**：`refactor`（该仓库的默认分支）
- **源码提交**：`fe6378c2e266510f7524853253c58f2477aed3e4`（2026-12-06，Merge PR #14 fix-and-cleanup）
- **上游相关工具仓库**：`rtl9617c-uboot`、`rtl9617c-factory`、`rtl9617c-migration-tools`、`rtl9617c-wfo`（同为 lyq1996 所有）

本仓库的作用是**按上游各机型的编译配置（profile）逐一编译出可刷写的固件镜像并集中分发**，便于下载使用。固件源码版权归原作者及 OpenWrt / GNU 等上游项目所有，采用 **GPL-2.0** 及相关许可证。

## 支持机型

对应上游 `target/linux/rtl9617c/image/Makefile` 中的 5 个 profile：

| 厂商 | 型号 | 网口变体 | Profile 标识 | 特性说明 |
|---|---|---|---|---|
| 友华 Youhua | PT1500-H10 | 2.5G | `youhua_pt1500_h10_2p5g` | 含 FXS 语音支持；与 H01 共用镜像 |
| 友华 Youhua | PT1500-H01 | 2.5G | `youhua_pt1500_h01_2p5g` | 无语音模块 |
| 友华 Youhua | PT1570-H10-CU | 2.5G | `youhua_pt1570_h10_cu_2p5g` | 双频 Wi-Fi + WFO 硬件卸载 |
| 天邑 Tianyi | TYFZA1 | 2.5G | `tianyi_tyfza1_2p5g` | 双频 Wi-Fi + WFO 硬件卸载 |
| 友华 Youhua | PT1570-R10 | 4GE | `youhua_pt1570_r10_4ge` | 双频 Wi-Fi + WFO 硬件卸载 |

> 注意：上游 `rtl9617c-uboot` / `migration-tools` 支持的 TYFCA1 全系、PT1500-H10-CT、PT1570-H10-CT 等机型，在当前 OpenWrt 源码的 `refactor` 分支中**暂无对应编译 profile**，故未提供固件。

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
| 构建版本号 | `r0-fe6378c` |
| 编译日期 | 2026-12-08 |
| 默认预置组件 | PON 控制、QoS、PE 硬件卸载、LuCI（Argon 主题 + 中文包）、网络调试工具、透明代理相关内核模块 |

## 刷机前必读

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

## 免责声明

本仓库仅提供按上游开源项目编译的二进制固件镜像，**不提供任何担保**。固件按“原样”提供，刷机和使用的一切后果由使用者自行承担。如需技术支持、Bug 反馈或功能请求，请前往[上游源码仓库](https://github.com/lyq1996/rtl9617c-openwrt)联系原作者。

## 许可证

固件源码遵循 GPL-2.0 及上游各组件许可证；详情参见[上游仓库 LICENSE](https://github.com/lyq1996/rtl9617c-openwrt/blob/refactor/LICENSE)。
