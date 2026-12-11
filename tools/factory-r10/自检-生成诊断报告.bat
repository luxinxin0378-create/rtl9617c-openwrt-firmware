@echo off
chcp 65001 >nul
cd /d "%~dp0"
set "OUT=诊断结果.txt"
(
echo ===== R10 factory 工具自检 =====
echo 时间: %date% %time%
echo 当前目录: %cd%
echo.
echo ---- 本目录 .bin 文件 ----
dir /b *.bin 2>nul
echo.
echo ---- 工具是否能运行 ----
rtl9617c-factory.exe 2>&1
echo.
echo ---- 尝试 dump 每个 bin ----
for %%F in (*.bin) do (
  if /I not "%%F"=="factory.bin" (
    echo [文件] %%F
    rtl9617c-factory.exe dump --model youhua-pt1570-r10-4ge --device "%%F" 2>&1
    echo.
  )
)
) > "%OUT%" 2>&1
echo 自检完成，结果已写入: %OUT%
echo 请把这个文件发给技术支持。
notepad "%OUT%"
