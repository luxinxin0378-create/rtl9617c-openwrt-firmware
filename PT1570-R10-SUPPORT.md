# 友华 PT1570-R10 上游支持情况说明

本文件说明原作者 [lyq1996](https://github.com/lyq1996) 的 RTL9617C 系列仓库对 **友华 Youhua PT1570-R10** 机型的支持情况，以及本仓库提供的对应固件/工具。

## 结论

**支持。** PT1570-R10（4GE 网口版）在作者的 OpenWrt、U-Boot、迁移工具三个核心仓库中均有明确支持，但不同仓库对它的命名略有差异：

| 仓库 | 机型标识 | 支持状态 |
|---|---|---|
| `rtl9617c-openwrt` | `youhua_pt1570_r10_4ge`（PT1570-R10 4GE） | ✅ 有编译 profile |
| `rtl9617c-uboot` | `youhua-pt1570-r10-cu-4ge`（PT1570-R10-CU 4GE） | ✅ 有 defconfig + 设备树 |
| `rtl9617c-migration-tools` | `youhua-pt1570-r10-cu-4ge` | ✅ 有迁移配置（含内核模块） |
| `rtl9617c-factory` | — | ❌ 不支持（仅 4 个 model，无 R10） |
| `rtl9617c-wfo` | — | ✅ 通用组件（R10 固件已启用 WFO） |

> 命名差异说明：U-Boot / 迁移工具中写作 `PT1570-R10-CU 4GE`（带 `CU` 后缀），OpenWrt 中写作 `PT1570-R10 4GE`。两者指向同一硬件，设备树兼容串为 `youhua,pt1570-r10-4ge` / `youhua,pt1570-r10`。

## 上游支持的历史脉络

| 日期 | 仓库 | 事件 |
|---|---|---|
| 2026-11-20 | `rtl9617c-migration-tools` | commit `d2011ade` 加入 `pt1570-r10-cu-4ge` 板级支持 |
| 2026-12-06 | `rtl9617c-openwrt` | PR #13（贡献者 xcc360）加入 PT1570-R10 板级支持，commit `6334e346` |
| 2026-12-06 | `rtl9617c-openwrt` | commit `4b32a942` 修复 R10 镜像构建、清理 DTS/升级逻辑 |
| 2026-12-06 | `rtl9617c-openwrt` | commit `342e346c` 为 PT1570 系列启用 WFO 硬件卸载（从 DT 读取射频布局） |

也就是说，R10 的 OpenWrt 支持是**较新加入的**（2026-12-06），本仓库编译所用的 `fe6378c` 基线已经包含上述全部修复。

## 本仓库为 R10 提供的文件

| 文件 | 用途 | 架构 |
|---|---|---|
| `openwrt-rtl9617c-generic-youhua_pt1570_r10_4ge-squashfs-sysupgrade.itb` | 正式系统镜像 | aarch64 |
| `openwrt-rtl9617c-generic-youhua_pt1570_r10_4ge-initramfs-recovery.itb` | 恢复/救砖镜像 | aarch64 |
| `tools/rtl9617c-migration-tools` | 原厂固件迁移（内置 R10 配置 + 5.10/6.18 内核模块） | aarch64 静态 |
| `tools/rtl9617c-uboot/` | R10 的 U-Boot / BL33 引导镜像与打包产物 | aarch64 |

## 刷机提示

1. R10 是 4GE 网口变体，**不可与 2.5G 变体（PT1570-H10-CU 等）混刷**。
2. 首次部署建议先用 `-initramfs-recovery.itb` 启动，确认无线、网口正常后再刷 `sysupgrade`。
3. 从原厂系统迁移时，用 `rtl9617c-migration-tools` 完成 U-Boot/分区布局迁移；该文件需上传到设备 `/tmp` 后执行。
4. `rtl9617c-factory` 目前**不支持** R10——正常迁移时无需生成 Factory 镜像（原厂 factory 卷会随 `ubi_device` 原样保留，固件直接读取其中的 MAC / PON SN / Wi-Fi / BOSA 校准数据）。但 R10 **同样依赖** factory 卷：一旦该卷被清空（例如误点 U-Boot Web 页的「重建 UBI」、或更换 Flash），就没有现成工具重建。因此务必提前备份 `mtd4(ubi_device)`，且尽量避免执行「重建 UBI」。详见 [`tools/刷机教程.md`](tools/刷机教程.md) 第七节。
5. 刷机有变砖风险，请务必先备份原厂的 `factory` / `ubi_device` 校准分区。
