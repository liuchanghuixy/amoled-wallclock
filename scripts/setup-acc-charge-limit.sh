#!/system/bin/sh
# 依赖：已安装 Magisk 与 VR-25/acc (Advanced Charging Controller) 模块
# 作用：将长期插电挂墙设备的电池充电区间锁定在 60%–70%，显著降低锂电池鼓包风险

ACC_BIN="/dev/.vr25/acc/acc"
if [ ! -x "$ACC_BIN" ]; then
  echo "ACC 未安装，请先在 Magisk 中安装 https://github.com/VR-25/acc"
  exit 1
fi

# 通用配置：70% 停充、60% 恢复充电、优先电池旁路供电
"$ACC_BIN" -s pc=70 rc=60 prioritize_batt_idle_mode=true

# 三星 Galaxy S20 系列（SM-G9810 等）专用硬件充电开关（如为其他机型可注释下行由 ACC 自动探测）
if [ -e /sys/class/power_supply/battery/batt_slate_mode ]; then
  "$ACC_BIN" -s 's=battery/batt_slate_mode 0 1'
fi

echo "ACC 充电保护已配置完成："
"$ACC_BIN" -s | grep -E "pause_capacity|resume_capacity|charging_switch|prioritize_batt_idle_mode"
