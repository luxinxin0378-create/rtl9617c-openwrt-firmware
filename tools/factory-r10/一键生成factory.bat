@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

echo ============================================================
echo   PT1570-R10 Factory 镜像生成工具
echo   从整片 ubi_device 备份提取硬件身份与校准数据
echo ============================================================
echo.

cd /d "%~dp0"

rem ---- 查找 ubi_device 备份文件（按优先级，排除输出文件 factory.bin）----
set "DEVICE="
rem 优先级 1: 文件名含 ubi_device
for %%F in (*ubi_device*.bin) do if "!DEVICE!"=="" set "DEVICE=%%F"
rem 优先级 2: 文件名含 mtd4
for %%F in (*mtd4*.bin) do if "!DEVICE!"=="" set "DEVICE=%%F"
rem 优先级 3: 兜底任意 bin，但排除本工具生成的输出 factory.bin
if "!DEVICE!"=="" (
    for %%F in (*.bin) do (
        if /I not "%%F"=="factory.bin" if "!DEVICE!"=="" set "DEVICE=%%F"
    )
)

if "%DEVICE%"=="" (
    echo [错误] 当前目录没有找到备份文件。
    echo.
    echo 请把刷机前备份的整片 ubi_device 文件（如 mtd4-ubi_device.bin）
    echo 放到本工具所在文件夹，然后重新双击运行。
    echo.
    pause
    exit /b 1
)

echo 找到备份文件: %DEVICE%
echo.

rem ---- 先 dump 预览提取到的字段 ----
echo ---------- 预览提取内容 ----------
rtl9617c-factory.exe dump --model youhua-pt1570-r10-4ge --device "%DEVICE%"
if errorlevel 1 (
    echo.
    echo [警告] 预览时部分字段提取失败，可能是备份文件不是 ubi_device 整片镜像，
    echo        或该文件来自其它机型。请确认后重试。
    echo.
    pause
)

echo.
echo ---------- 生成 factory.bin ----------
rtl9617c-factory.exe build --model youhua-pt1570-r10-4ge --device "%DEVICE%" -o factory.bin
if errorlevel 1 (
    echo.
    echo [错误] 生成失败。请把上面的提示信息截图发给技术支持。
    pause
    exit /b 1
)

echo.
echo ============================================================
echo  生成成功！文件: %~dp0factory.bin
echo  大小应为 65536 字节（64 KiB）。
echo.
echo  下一步：在 U-Boot 恢复页
echo   1. UBI 管理 -^> 重建 UBI（腾出空间）
echo   2. Factory 页 -^> 上传 factory.bin（恢复校准）
echo   3. 环境变量 -^> 恢复默认
echo   4. 固件升级 -^> 刷入 R10 固件
echo ============================================================
echo.
pause
