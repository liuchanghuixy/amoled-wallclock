# AMOLED Wall Clock（极简挂墙时钟与天气显示器）

专为闲置安卓手机（尤其是 AMOLED 屏幕旧旗舰，如 Samsung Galaxy S20 5G 等）打造的**极简无边框全屏挂墙时钟 + 实时天气显示方案**。零外部框架依赖、单 HTML 文件驱动，兼顾远距离高可读性、AMOLED 防烧屏、夜间自动护眼与长期插电防电池鼓包实践。

![AMOLED Wall Clock 实机效果图](docs/preview.png)

> 上图为 Samsung Galaxy S20 5G（Android 15 纯净类原生 + WebviewKiosk 全屏锁定）夜间模式下的真实运行截图。

---

## 一、核心功能与设计规范

### 1. 70 / 30 黄金比例极简布局
- **纯黑 AMOLED 底色（`#000000`）**：充分利用 OLED 自发光特性，背景像素完全熄灭，无背光漏光、极低功耗且夜间不刺眼。
- **左侧 70% — 超大等宽数字时钟**：采用 `tabular-nums` 等宽无衬线粗体（`min(24.5vw, 58vh)`），冒号每秒轻微呼吸过渡，客厅 5 米外一眼清晰可读。
- **极细分隔线**：`1px` 低透明度（`rgba(255,255,255,0.09)`）竖线视觉分隔左右两区。
- **右侧 30% — 极简天气图标 + 温度数字**：仅展示大号矢量 SVG 天气图标与整数摄氏温度（如 `5°`），**不显示城市名、日期、风速或任何冗余文字**，最大化视觉纯净度。

### 2. 免 API Key 实时天气与断网兜底
- 数据源采用免费的 [Open-Meteo API](https://open-meteo.com/)，无需注册账号或申请 API Key。
- 完整映射 WMO 天气代码（晴天太阳 / 夜间新月 / 少云 / 多云 / 阴 / 雾 / 雨 / 雪 / 雷暴），每 **15 分钟**自动静默刷新。
- 内置 `localStorage` 本地缓存：临时断网时保留上次有效温度与图标，不弹出报错提示，并在 60 秒后静默重试。

### 3. AMOLED 防烧屏保护
- 每 **3 分钟**触发一次平滑微幅位移（`±12px` 随机偏移，2.5 秒缓动过渡），肉眼几乎无感，但可有效避免静态像素长期高亮点亮导致的烧屏残影。

### 4. 自动夜间护眼与触控切档
- 默认每天 **22:30 – 06:30** 自动切入夜间低亮暖色护眼模式，白天自动恢复高亮纯白。
- **轻点屏幕任意位置**可在三种显示模式间循环切换：`自动夜间` → `强制正常高亮` → `强制极暗夜间`。

### 5. 挂墙无人值守配套脚本（可选 Root 增强）
- **断电重启自动拉起**：通过 Magisk `service.d` 脚本（`scripts/99-amoled-wallclock.sh`），停电来电重启后自动唤醒屏幕并进入全屏界面。
- **60%–70% 充电上限保护**：配合 [VR-25/acc](https://github.com/VR-25/acc)（`scripts/setup-acc-charge-limit.sh`），将电池长期锁定在 60%–70% 浅充浅放区间并优先启用电池旁路供电，显著降低 24 小时插电挂墙的锂电池鼓包风险。

---

## 二、项目目录结构

```text
amoled-wallclock/
├── README.md                        # 项目说明与完整部署指南
├── LICENSE                          # MIT 开源协议
├── docs/
│   └── preview.png                  # 实机全屏运行截图
├── web/
│   └── index.html                   # 零依赖单文件挂墙时钟与天气前端
└── scripts/
    ├── deploy-adb.ps1               # Windows PowerShell 一键 ADB 部署脚本
    ├── 99-amoled-wallclock.sh       # Magisk 开机自动唤醒与拉起脚本
    └── setup-acc-charge-limit.sh    # ACC 60%–70% 充电保护配置脚本
```

---

## 三、自定义配置说明

无需任何构建工具，直接编辑 `web/index.html` 顶部 `<script>` 区域的配置常量即可：

```javascript
const LAT = parseFloat(params.get('lat')) || 32.0603;   // 默认纬度（示例：南京）
const LON = parseFloat(params.get('lon')) || 118.7969;  // 默认经度（示例：南京）
const TZ  = params.get('tz') || 'Asia/Shanghai';        // 时区
const NIGHT_START_MIN = 22 * 60 + 30;                   // 夜间模式开始时间：22:30
const NIGHT_END_MIN   = 6 * 60 + 30;                    // 夜间模式结束时间：06:30
const WEATHER_REFRESH_MS = 15 * 60 * 1000;              // 天气刷新间隔：15 分钟
const BURN_IN_SHIFT_MS   = 3 * 60 * 1000;               // 防烧屏偏移间隔：3 分钟
```

同时支持直接通过 **URL 查询参数** 覆盖城市坐标与时区，无需修改代码：

```text
index.html?lat=39.9042&lon=116.4074&tz=Asia/Shanghai
```

---

## 四、部署指南

### 方式一：零 Root 快速体验（任意安卓手机 / 平板 / 浏览器）
1. 在设备上安装任意支持全屏加载本地网页的容器（推荐开源项目 [nktnet1/webview-kiosk](https://github.com/nktnet1/webview-kiosk)）。
2. 将 `web/index.html` 拷贝至设备（或部署到局域网静态页 / GitHub Pages）。
3. 在容器设置中开启「允许本地文件」「全屏沉浸模式」「屏幕常亮」与「横屏锁定」，将首页设为该页面路径，点击锁定全屏即可使用。

### 方式二：完整挂墙方案（已 Root + WebviewKiosk + ACC，支持一键 ADB 部署）
1. **前置准备**：
   - 手机已开启 USB 调试并连接电脑（已安装 `adb`）；
   - 手机已安装 [WebviewKiosk](https://github.com/nktnet1/webview-kiosk/releases)（包名 `uk.nktnet.webviewkiosk`）并具备 Magisk Root 权限；
   - 若使用纯净无谷歌 AOSP（如 Treble GSI），请先确保系统 WebView 已激活：
     ```bash
     adb shell "su -c 'pm enable com.android.webview && cmd webviewupdate set-webview-implementation com.android.webview'"
     ```
2. **执行一键部署脚本（Windows PowerShell）**：
   ```powershell
   .\scripts\deploy-adb.ps1
   ```
   脚本会自动完成：推送 `web/index.html` 至 WebviewKiosk 沙箱目录、写入 Magisk 开机自启脚本、配置插电常亮与强制横屏、并拉起全屏界面。
3. **进入无边框全屏锁定**：首次运行时在屏幕右下角点击扳手图标 → **Lock**，即可隐藏顶部地址栏、状态栏与悬浮按钮（如需临时退出，从屏幕底部边缘上滑停顿即可解除固定）。
4. **配置长期插电防鼓包保护（推荐）**：
   在 Magisk 中安装 [VR-25/acc](https://github.com/VR-25/acc/releases) 模块后执行：
   ```bash
   adb push scripts/setup-acc-charge-limit.sh /data/local/tmp/
   adb shell "su -c 'sh /data/local/tmp/setup-acc-charge-limit.sh'"
   ```
   *(若不 Root，也可配合智能定时插座设置每日定时通断电保护电池。)*

---

## 五、开源协议

本项目基于 [MIT License](LICENSE) 开源，欢迎自由修改与二次定制。
