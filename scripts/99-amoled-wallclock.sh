#!/system/bin/sh
# 放置路径：/data/adb/service.d/99-amoled-wallclock.sh (chmod 755)
# 作用：设备断电重启后自动唤醒屏幕并拉起 WebviewKiosk 全屏挂墙时钟

while [ "$(getprop sys.boot_completed)" != "1" ]; do
  sleep 2
done
sleep 15

# 唤醒屏幕并启动全屏容器
input keyevent 224
sleep 1
am start -n uk.nktnet.webviewkiosk/.MainActivity >/dev/null 2>&1
