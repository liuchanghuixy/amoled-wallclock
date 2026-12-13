<#
.SYNOPSIS
    一键通过 ADB 将 AMOLED Wall Clock 部署至已 Root 且安装 WebviewKiosk 的安卓手机。
.EXAMPLE
    .\deploy-adb.ps1
#>

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$repoRoot  = Split-Path -Parent $scriptDir
$htmlPath  = Join-Path $repoRoot "web\index.html"
$bootSh    = Join-Path $repoRoot "scripts\99-amoled-wallclock.sh"

Write-Host "[1/4] 推送 index.html 至手机..." -ForegroundColor Cyan
adb push $htmlPath /data/local/tmp/wallclock_index.html
adb push $bootSh   /data/local/tmp/99-amoled-wallclock.sh

Write-Host "[2/4] 复制至 WebviewKiosk 沙箱目录并配置系统常亮与横屏..." -ForegroundColor Cyan
$remote = @'
am force-stop uk.nktnet.webviewkiosk
su -c '
OWNER=$(stat -c "%u:%g" /data/data/uk.nktnet.webviewkiosk)
mkdir -p /data/data/uk.nktnet.webviewkiosk/files/web-content-files
cp /data/local/tmp/wallclock_index.html /data/data/uk.nktnet.webviewkiosk/files/web-content-files/index.html
chown -R "$OWNER" /data/data/uk.nktnet.webviewkiosk/files/web-content-files

mkdir -p /data/adb/service.d
cp /data/local/tmp/99-amoled-wallclock.sh /data/adb/service.d/99-amoled-wallclock.sh
chmod 755 /data/adb/service.d/99-amoled-wallclock.sh
rm -f /data/local/tmp/wallclock_index.html /data/local/tmp/99-amoled-wallclock.sh
'

# 插电保持常亮 + 熄屏超时拉至最大值（防止 ACC 断充后 60 秒超时熄屏）+ 彻底禁用锁屏与旧屏保 + 强制横屏 + 24小时制
settings put global stay_on_while_plugged_in 7
settings put system screen_off_timeout 2147483647
settings put secure screensaver_enabled 0
su -c 'locksettings set-disabled true 2>/dev/null'
settings put system accelerometer_rotation 0
settings put system user_rotation 1
settings put system time_12_24 24
dumpsys deviceidle whitelist +uk.nktnet.webviewkiosk >/dev/null
'@
$remote | adb shell sh

Write-Host "[3/4] 启动 WebviewKiosk 全屏挂墙界面..." -ForegroundColor Cyan
adb shell "input keyevent 224; am start -n uk.nktnet.webviewkiosk/.MainActivity"

Write-Host "[4/4] 部署完成！若为首次运行，请在手机右下角点击扳手 -> Lock 即可进入无边框锁定全屏。" -ForegroundColor Green
