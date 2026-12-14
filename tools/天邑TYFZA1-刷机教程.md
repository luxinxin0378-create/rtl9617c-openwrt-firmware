# 天邑 TYFZA1 系列刷机教程

> 适用机型：**TYFZA1 4GE**（4× 千兆口，无 2.5G 口）为主，兼含 TYFZA1 2.5G（1× 2.5G + 3× GE）。
> 4GE 版没有 2.5G 口，不存在"2.5G 口刷机不可用"的问题——**4 个千兆口随便插一个**即可。
> 依据原作者 [lyq1996](https://github.com/lyq1996) 的 `rtl9617c-uboot` / `rtl9617c-migration-tools` / `rtl9617c-factory` 官方文档与源码整理。
> **刷机有变砖风险。操作前务必备份 `mtd0`、`env`、`env2`、`ubi_device` 全部分区，并自行承担后果。**

---

## 〇、动手前必须知道的三件事

### 1. 网口：4GE 版插任意口，2.5G 版别插 2.5G 口

**TYFZA1 4GE（4× GE，无 2.5G 口）**：刷机全程 4 个千兆口**任意插一个**，没有限制。

仅 **2.5G 版**（1× 2.5G lan1 + 3× GE lan2/3/4）有此限制——上游 U-Boot README：**"The 2.5G external PHY is currently unsupported"**（U-Boot 无 RTL8221B 驱动）：

| 阶段 | 2.5G 口 (lan1) | 千兆口 (lan2/3/4) |
|---|---|---|
| 迁移工具（原厂系统下） | 可用 | 可用 |
| U-Boot Web 恢复页 | ❌ 不可用（无驱动） | ✅ 用这个 |
| OpenWrt 系统内 | ✅ 可用 | ✅ 可用 |

### 2. 分清 FPGA 版和 ASIC 版（固件不可混刷）

| 硬件版本 | 判断依据 | 固件 profile |
|---|---|---|
| **FPGA 版** | 设备标签 V1.0.4 | 4GE: `tianyi_tyfza1_4ge`；2.5G: `tianyi_tyfza1_2p5g` |
| **ASIC 版** | 设备标签 V1.0.5 及以上（UMM1001M 硬连线 OLT、LED 引脚映射不同） | 4GE: `tianyi_tyfza1_4ge_asic`；2.5G: `tianyi_tyfza1_2p5g_asic` |

**你手里的 4GE：先看标签硬件版本 → V1.0.4 刷 `tianyi_tyfza1_4ge`，V1.0.5+ 刷 `tianyi_tyfza1_4ge_asic`。**

**看设备背面标签的硬件版本号选固件**，FPGA 与 ASIC 固件互刷会 LED 异常/不启动。

### 3. U-Boot 镜像版本怎么选

- TYFZA1 **2.5G 和 4GE 共用同一个 U-Boot 镜像**，不用区分网口形态。
- V1.0.4 与 V1.0.5 两个 `boot.bin` 的 **payload 实际相同**，分两个文件只是为了通过迁移工具按原厂 FIP 哈希做的机型校验。
- 规则：**按设备标签选同名版本**（V1.0.4 用 `tianyi-tyfza1-v1.0.4.boot.bin`，V1.0.5 用 `-v1.0.5` 的）。刷错会被迁移工具拒绝（保护机制），换另一个版本即可。

---

## 一、文件对照

| 你要刷的 | 文件 |
|---|---|
| U-Boot（迁移用） | `tools/uboot/tianyi-tyfza1-v1.0.4.boot.bin` 或 `-v1.0.5.boot.bin` |
| 救砖用 FIP | 同名 `.fip.bin` |
| **FPGA 4GE 固件**（V1.0.4） | `openwrt-...-tianyi_tyfza1_4ge-{squashfs-sysupgrade,initramfs-recovery}.itb` |
| **ASIC 4GE 固件**（V1.0.5+） | `openwrt-...-tianyi_tyfza1_4ge_asic-...itb` |
| FPGA 2.5G 固件（V1.0.4） | `openwrt-...-tianyi_tyfza1_2p5g-...itb` |
| ASIC 2.5G 固件（V1.0.5+） | `openwrt-...-tianyi_tyfza1_2p5g_asic-...itb` |
| 迁移工具 | `tools/rtl9617c-migration-tools`（aarch64 静态，上传设备运行） |
| Factory 工具 | `tools/rtl9617c-factory`（x86_64，电脑上跑，**官方支持 TYFZA1**） |

校验：`sha256sum -c sha256sums.txt`；U-Boot 另有同名 `.manifest.json`。

---

## 二、标准流程（设备能进原厂系统）

```
插千兆口 → 备份全分区 → 迁移工具刷 U-Boot → 断电按住Reset通电 → Web恢复页刷固件
```

### 1. 备份

电脑连设备**千兆口（lan2/3/4）**，从原厂系统把 `rtl9617c-migration-tools` 上传到 `/tmp` 执行：

```sh
chmod +x /tmp/rtl9617c-migration-tools
/tmp/rtl9617c-migration-tools
```

浏览器开 `http://<设备IP>:3333/`，**下载全部分区**：`mtd0`、`env`、`env2`、`ubi_device`（含 Factory 校准）。

### 2. 刷 U-Boot

- 同一页面上传对应版本的 `tianyi-tyfza1-v1.0.x.boot.bin`（不是 `fip.bin`）。
- 工具校验 BL2/BL31 与本机 `mtd0` 一致才允许写入；提示含 `Both FIP slots rewritten in /dev/mtd0 ...` 即成功。

### 3. 进 Web 恢复页（还是千兆口）

1. 断电，**按住 Reset 不放再通电**，LED 进入特殊状态后松开。
2. 电脑 DHCP，访问 `http://192.168.0.1/`。
3. 打不开页面时优先换一个千兆口再试——**不要插 2.5G 口排查**。

### 4. 刷固件

1. 「固件升级」先刷对应变体的 `*-initramfs-recovery.itb`，确认网口/无线/话机（FXS）正常；
2. 进 OpenWrt 后再刷 `*-squashfs-sysupgrade.itb` 固化。

---

## 三、Factory 校准（TYFZA1 官方工具支持）

TYFZA1 在官方 `rtl9617c-factory` 支持列表内。正常迁移不需要重建；仅当换过 Flash 或校准丢失时才做：

```sh
# 电脑上：从整片 ubi_device 备份生成 factory 镜像
./rtl9617c-factory build --model tianyi-tyfza1-2p5g \
    --device mtd4-ubi_device.bin -o factory.bin

# 预览字段
./rtl9617c-factory dump --model tianyi-tyfza1-2p5g --device mtd4-ubi_device.bin
```

生成的 `factory.bin`（65,536 字节）在 Web 恢复页 **Factory** 入口上传，或 OpenWrt 里 `ubiupdatevol` 写回。

> 4GE 变体的 factory 数据同样含在 `ubi_device` 备份里，按同思路处理；官方工具 model 名以 `--help` 输出为准。

---

## 四、救砖（U-Boot 损坏 / 进不了 Web 页）

USB-TTL 串口线（115200），BL2 Xmodem 流程：

1. 上电，串口按键进 BL2 菜单 → `M` → `F`；
2. Xmodem 上传 `tianyi-tyfza1-v1.0.x.fip.bin`；
3. 重启（没生效就断电重启一次，让它从 `fip0` 启动）；
4. Web 恢复页「U-Boot 更新」上传完整 `.boot.bin`。

---

## 五、常见问题

**Q：Web 恢复页怎么都打不开？**
先确认插的是**千兆口**（lan2/3/4）——2.5G 口在 U-Boot 阶段没有驱动，插它必然连不上。再确认电脑 DHCP、试 `http://192.168.0.1/`。

**Q：迁移工具识别出 TYFZA1 V1.0.4 和 V1.0.5 两个候选？**
按设备标签选；选错版本上传会被拒绝，不影响设备，换对应版本文件即可。

**Q：刷完固件 LED 乱/不上线？**
八成是 FPGA/ASIC 固件选错了，按标签硬件版本重选 `sysupgrade` 镜像重刷。

**Q：Wi-Fi 功率异常？**
factory 校准卷丢了，按第三节从你的 `ubi_device` 备份重建并导入。

**Q：我是 4GE，教程里说的"2.5G 口不可用"跟我有关吗？**
无关。4GE 版没有 2.5G 口，4 个千兆口刷机随便插。那条限制只针对 2.5G 版的 lan1。

---

## 参考链接

- 固件源码：[lyq1996/rtl9617c-openwrt](https://github.com/lyq1996/rtl9617c-openwrt)
- U-Boot（含 2.5G PHY 说明）：[lyq1996/rtl9617c-uboot](https://github.com/lyq1996/rtl9617c-uboot)
- 通用教程：本仓库 [`tools/刷机教程.md`](刷机教程.md)
- PT1570 系列教程：[`tools/PT1570-刷机教程.md`](PT1570-刷机教程.md)
