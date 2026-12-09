# 日常使用指南

#### 中文 | [English](daily-usage.md)

本指南概述了此 NixOS 系统中配置的应用程序、快捷键和日常工作流。

## 🖥️ 主机配置

本仓库目前维护 `homePC` 工作站和 `linglong` 玲珑键盘电脑配置。

| 属性 | `homePC` | `linglong` |
| :--- | :--- | :--- |
| **主机名** | `homePC` | `linglong` |
| **架构** | `x86_64-linux` | `x86_64-linux` |
| **用户** | `ysun` | `ysun` |
| **引导** | systemd-boot | systemd-boot |
| **根文件系统** | 临时（`tmpfs`），持久化于 `/persist` | 临时（`tmpfs`），持久化于 `/persist` |
| **网络** | `NetworkManager` | `NetworkManager` |
| **GPU** | NVIDIA 硬件加速 | AMD 硬件加速 |
| **时区** | `Asia/Shanghai` | `Asia/Shanghai` |

### NixOS 基础设施模块

| 模块 | 用途 |
| :--- | :--- |
| [disko](https://github.com/nix-community/disko) | 声明式磁盘分区（GPT，btrfs 子卷用于 `/nix` 和 `/persist`） |
| [impermanence](https://github.com/nix-community/impermanence) | 临时根文件系统 —— 仅白名单路径在重启后保留 |
| [sops-nix](https://github.com/Mic92/sops-nix) | 声明式密钥管理，使用 Age 加密（两台机器共享同一 key） |
| [home-manager](https://github.com/nix-community/home-manager) | 用户级配置管理（作为 NixOS 模块集成） |

### 持久化路径（Impermanence）

**系统级**：

| 路径 | 用途 |
| :--- | :--- |
| `/var/log` | 系统日志 |
| `/var/lib/alsa` | ALSA 混音器和声卡状态 |
| `/var/lib/bluetooth` | 蓝牙设备配对信息 |
| `/var/lib/nixos` | NixOS 状态（UID/GID 映射） |
| `/var/lib/systemd/coredump` | 崩溃转储文件 |
| `/etc/NetworkManager/system-connections` | 已保存的 Wi-Fi / VPN 配置 |
| `/var/lib/NetworkManager` | NetworkManager 运行时状态 |
| `/var/lib/sops-nix` | 用于解密 secrets 的 Age 密钥 |
| `/var/lib/colord` | 颜色配置文件校准数据 |
| `/var/lib/upower` | 电池和电源设备历史（仅 `linglong`） |
| `/etc/machine-id` | 机器唯一标识（systemd / journald 所需） |
| `/etc/ssh/ssh_host_*` | SSH 主机密钥（避免重启后 known_hosts 警告） |

**用户（`ysun`）**：

| 路径 | 用途 |
| :--- | :--- |
| `~/github.com` | 所有源码和 dotfiles |
| `~/.config/nix` | 用户级 Nix 配置 |
| `~/.config/sops` | sops 解密所需的 Age 私钥 |
| `~/.config/nushell` | Nushell 用户配置（env.nu、config.nu） |
| `~/.config/gh` | GitHub CLI 登录状态 |
| `~/.config/google-chrome` | Chrome 配置（书签、密码、扩展） |
| `~/.codex` | Codex 配置、认证、历史和 MCP server 状态 |
| `~/.local/share/io.github.clash-verge-rev.clash-verge-rev` | Clash Verge 代理配置和设置 |
| `~/.local/share/fcitx5` | Rime 用户词典和学习数据 |
| `~/.local/share/TelegramDesktop` | Telegram 登录会话和聊天缓存 |
| `~/.local/share/Steam` | Steam 游戏、Proton 前缀、存档（仅 `homePC`） |
| `~/.cargo/registry` | Cargo 包缓存（加速 Rust 构建，仅 `homePC`） |
| `~/.xwechat` | 微信登录和设备会话状态 |
| `~/xwechat_files` | 微信聊天记录和文件 |
| `~/Downloads` | 下载目录 |
| `~/Documents` | 文档目录 |
| `~/.local/state/noctalia` | Noctalia Settings 覆盖、账户状态和 OAuth 令牌 |
| `~/.cache/noctalia/calendar` | Noctalia 同步的日历事件快照 |
| `~/.cache/fontconfig` | GTK/Pango 应用启动用字体缓存 |
| `~/.ssh/known_hosts` | SSH 已知主机（以文件而非目录形式持久化，详见配置注释） |
| `~/.config/hypr/monitors.lua` | nwg-displays 写入的当前显示器布局 |
| `~/.config/hypr/monitors.conf` | 为回滚保留的旧布局 |

其他所有内容在重启时清除。
从持久化列表移除路径不会删除 `/persist` 中已有的副本；停用应用后的旧数据需另行清理。

---

## 🚀 已安装软件

### 桌面与 GUI

| 应用 | 包 / 来源 | 说明 |
| :--- | :--- | :--- |
| **Hyprland** | 官方 `inputs.hyprland` flake | v0.57.0 Lua 配置及配套 portal，通过 UWSM 启动 |
| **Ghostty** | 官方 `inputs.ghostty` flake | v1.4.0 GPU 加速终端，NixOS 与 Home Manager 共用同一个包 |
| **Anyrun** | `pkgs.anyrun` + `pkgs.anyrun-provider` | 26.10.0 启动器，保留 applications、rink、shell、symbols、websearch 五插件 |
| **Google Chrome** | `pkgs.google-chrome` | Web 浏览器 |
| **Clash Verge** | `programs.clash-verge`（NixOS 模块） | GUI 代理客户端（灵活网络管理） |
| **Noctalia** | `pkgs.noctalia` + Home Manager 内建模块 | 5.4.0 状态栏、背景、硬件控制、通知和面板 |
| **hyprlock** | `pkgs.hyprlock` | Hyprland 原生锁屏 |
| **XDG Desktop Portal** | `xdg-desktop-portal-hyprland` | Hyprland 原生门户（屏幕共享、文件对话框等） |
| **微信** | `pkgs.wechat-uos` | 保留 Referer 下载及 Fcitx/controller 包装的微信客户端（XWayland） |
| **grim** + **slurp** | `pkgs.grim`、`pkgs.slurp` | Wayland 屏幕截图 + 区域选择器 |
| **satty** | `pkgs.satty` | 截图标注编辑器（箭头、文字、模糊、画笔） |

Hyprland 从非空 `XDG_CONFIG_HOME`（否则为 `~/.config`）读取 `hyprland.lua`
和可写的 `hypr/monitors.lua`。activation 只创建缺失的布局文件，不转换或读取
`monitors.conf`。继续使用 nwg-displays 0.4.4 保存布局；其 GUI 与保存 JSON 的应用
路径包含 Lua DPMS（显示器电源管理）补丁，见
[#225](https://github.com/bioinformatist/dotfiles/issues/225#issuecomment-6498033996)。
部署前参照[布局交接程序](maintenance.zh-CN.md#hyprland-057-布局交接)。

### 共享 Noctalia 工作站桌面壳

导出的工作站 Home Manager 模块在 UWSM 会话中通过 `hyprland.start` Lua 回调启动一次 Noctalia，其独立 systemd 服务保持禁用。
Noctalia 负责带轮廓的多显示器状态栏、通知守护进程、附着式控制中心和会话面板，
并原生提供网络、蓝牙、音频、电池、亮度和电源 profile 客户端。NetworkManager、
BlueZ、PipeWire、UPower 和 power-profiles-daemon 仍是系统后端。Anyrun、
Hyprlock、KDE Polkit agent 和现有 Hyprland 快捷键继续分别负责启动、锁屏、
授权和硬件按键。

Noctalia 默认使用静态 `surface` 背景并关闭壁纸自动切换。swww 守护进程、轮换脚本
与五张仓库受管 PNG 已退役；个人图像和 Noctalia 状态仍由用户管理，
`~/.local/state/noctalia` 中已有的 Settings 覆盖继续优先。

共享的 `dotfiles.noctalia.weatherLocation` 选项可为空，默认 `null` 会关闭声明式天气。
Yu Sun 的个人 Home Manager 层将其设为 `Guangzhou, China`、摄氏度和 10 分钟刷新。
在 Noctalia Settings 中修改地点、自动定位、单位或刷新间隔时，结果写入
`~/.local/state/noctalia`；这些持久化覆盖在声明式默认值之后加载，因此重启后仍优先。
状态栏中的天气项有意只显示图标和温度，不显示天气状况文字。

状态栏保持工作区 1–10 可见，并显示紧凑的 CPU 和 GPU 使用百分比，内存也以百分比
显示。网络、蓝牙、音量、通知和控制中心均使用 Noctalia 原生面板；音量 overdrive
已关闭，主控制范围保持 0–100%。电池、亮度、GPU 和电源 profile 界面取决于各主机
实际报告的硬件和后端，设备缺失时应安全降级而不是显示损坏的控件。

日历中的 `No events` 面板以只读方式显示所选日期的事件；它不是事件编辑器或任务列表。
如需添加中国法定节假日，请通过 Google Calendar 的“通过网址订阅”界面添加
`https://yangh9.github.io/ChinaCalendar/cal_holiday.ics`，再在每台主机的 Noctalia
Settings 中分别连接 Google。ICS 订阅归 Google 管理；`~/.local/state/noctalia`
保存 Noctalia 账户覆盖和 OAuth 令牌，持久化的
`~/.cache/noctalia/calendar/events.json` 保存同步事件快照。

托盘显示应用自己导出的 StatusNotifierItem（SNI）图标。Clash Verge、Fcitx 和微信
在实际导出时使用各自官方托盘项，不添加第二个启动器或弹窗。AnyRun 索引微信软件包
自带的 `com.tencent.wechat.desktop` 条目；仓库不定义重复条目。该条目与
`SUPER + W` 共用同一条受管启动路径。`SUPER + W` 会启动或恢复缺失的微信主窗口，
并把当前已映射的所有微信子窗口作为一个保留状态的窗口组一起隐藏或显示。在微信主
窗口按 `SUPER + C` 会退出整个应用；在微信子窗口按同一快捷键只关闭当前子窗口。
Battle.net 只有在 Wine 应用实际导出 SNI 时才会出现；缺失只是一项观察，不代表需要
添加兼容桥。

工作站模块提供默认关闭的 `dotfiles.noctalia.d2r.enable`。两台个人主机启用该选项，
并在天气项后放置固定版本的
[`bioinformatist/d2r-tz`](https://github.com/bioinformatist/noctalia-d2r) 插件。
它从 D2Runewizard 显示 D2R《术士君临》（RotW）当前和下一轮在线恐怖地带、经验与
掉落评级，并在提示中标明数据来源。区域分组和评级由插件提供；个人层选择简体中文
地名，无需账号或令牌。
Noctalia Settings 可将插件和状态栏的运行时覆盖保存到 `~/.local/state/noctalia`；
如果实际状态栏与声明式布局不同，应检查相关覆盖。可复用工作站导出仍默认关闭 Clash；
个人 Home Manager 层在维护中的个人 GUI 主机的 UWSM 会话中启动 Clash Verge。

### 已评估但未安装

| 应用 | 结论 |
| :--- | :--- |
| **Warp Terminal** | 当前不适合本系统。它需要额外的 NixOS/Nushell 兼容封装，并且 OpenAI 集成目前走 API key 计费，不能直接复用 ChatGPT Plus/Pro 订阅。 |

### TUI & Shell

| 应用 | 包 / 来源 | 说明 |
| :--- | :--- | :--- |
| **[Nushell](https://www.nushell.sh/)** | `pkgs.nushell`（默认 shell） | 将数据视为结构化表格的现代 Shell |
| **[Starship](https://starship.rs/)** | Home Manager | 极简、极速的跨 Shell 提示符 |
| **[Helix](https://helix-editor.com/)**（`hx`） | `pkgs.helix` + Home Manager | 模态文本编辑器（`$EDITOR` / `$VISUAL`） |
| **[Yazi](https://yazi-rs.github.io/)** (`y`) | `pkgs.yazi` | 极速终端文件管理器（Rust）。使用 `y`（而非 `yazi`）——shell 封装器在退出时会自动切换工作目录 |
| **[ripgrep](https://github.com/BurntSushi/ripgrep)**（`rg`） | Home Manager | 递归正则表达式搜索工具 |

Zellij 已从维护中的工作站配置退役。
工作站与导出的 TUI 模块统一使用主 nixpkgs 的 Helix 和 Yazi。
Yazi 的归档辅助包为 `_7zz`（`7zz`）。

### 系统工具

| 包 | 说明 |
| :--- | :--- |
| `git` | 版本控制 |
| `gh` | GitHub CLI |
| `wl-clipboard` | Wayland 剪贴板工具（`wl-copy` / `wl-paste`） |
| `proxychains` | 强制任何程序通过 SOCKS5/HTTP 代理（`127.0.0.1:7897`） |
| `nix-ld` | 未打补丁二进制文件的动态链接器 |

### 输入法

| 组件 | 说明 |
| :--- | :--- |
| **Fcitx5**（系统级） | 输入法框架，已启用 Wayland 前端 |
| **Fcitx5 插件**（NixOS `i18n.inputMethod`） | `fcitx5-rime`、`fcitx5-gtk`、`fcitx5-configtool` |

Compose（组合键）通过一段短按键序列输入单个字符，不改变当前美式键盘布局。在个人
工作站上，按下并松开右 Alt，再依次输入：`'`、`a` 得到 `á`；`~`、`a` 得到 `ã`；
`,`、`c` 得到 `ç`；`^`、`e` 得到 `ê`。普通标点和 `Ctrl + Space` 切换 Fcitx/Rime
的行为保持不变。

### 字体

| 字体 | 用途 |
| :--- | :--- |
| Sarasa Gothic（更纱黑体） | 默认无衬线字体（CJK） |
| Noto Sans/Serif CJK SC | CJK 回退字体 |
| JetBrains Mono | 默认等宽字体 |

### 服务与安全

| 项目 | 详情 |
| :--- | :--- |
| **PipeWire** | 音频服务器（ALSA + PulseAudio 兼容，32 位支持） |
| **OpenSSH** | SSH 守护进程已启用 |
| **ssh-agent** | 用户级 SSH Agent（Home Manager 服务） |
| **rtkit** | PipeWire 实时调度 |
| **sudo** | `ysun` 拥有免密码 `NOPASSWD` sudo |

---

## ⌨️ 快捷键（Hyprland）

**SUPER** 键（Windows 键）是大多数快捷键的主修饰符。

### 系统操作
| 快捷键 | 操作 |
| :--- | :--- |
| `SUPER + SHIFT + Q` | **强制注销**（终止 Hyprland 会话） |
| `SUPER + C` | 关闭当前窗口；焦点在微信主窗口时退出整个微信应用 |
| `SUPER + V` | 切换**浮动** |
| `SUPER + F` | 切换**最大化**（保留输入法候选框可见） |
| `SUPER + SHIFT + F` | 切换**全屏** |
| `CTRL + Space` | 切换 Fcitx5（仅此绑定绕过应用快捷键抑制） |
| `SUPER + Return` | 启动**终端**（Ghostty） |
| `SUPER + W` | 启动或恢复**微信**，并把已映射窗口作为一个保留状态的窗口组隐藏/显示 |
| `SUPER + S` | 启动 Signal，将主窗口召到当前工作区，或隐藏主窗口而不退出 |
| `SUPER + L` | **锁屏**（hyprlock） |
| `SUPER + R` | 进入**调整大小模式**（方向键调整，`Escape` 退出） |
| `ALT + A` | **截图**选区 → 标注（satty） → 剪贴板 |
| `Print` | **截图**选区 → 标注（satty） → 剪贴板 |
| `SUPER + Print` | **截图**全屏 → 标注（satty） → 剪贴板 |

### 窗口 & 工作区管理
| 快捷键 | 操作 |
| :--- | :--- |
| `SUPER + 方向键` | 在窗口之间移动焦点 |
| `SUPER + SHIFT + 方向键` | 移动/交换窗口位置 |
| `SUPER + [1-0]` | 切换到**工作区** 1-10 |
| `SUPER + SHIFT + [1-0]` | 将当前窗口移至**工作区** 1-10 |
| `SUPER + T` | 切换 Telegram 特殊工作区 |
| `SUPER + G` | 切换分组（标签页模式） |
| `SUPER + A` | 在分组内切换活动窗口 |
| `SUPER + P` | 伪平铺（Dwindle 布局） |
| `SUPER + J` | 切换分割方向（Dwindle 布局） |
| `SUPER + 鼠标左键` | 拖拽移动窗口 |
| `SUPER + 鼠标右键` | 拖拽调整窗口大小 |

### 多媒体按键

音量和亮度绑定长按重复，锁屏时仍可用；播放控制锁屏时可用，不重复触发。

- **音量**：`XF86AudioRaiseVolume` / `LowerVolume` / `Mute`
- **亮度**：`XF86MonBrightnessUp` / `Down`
- **播放控制**：`XF86AudioPlay` / `Next` / `Prev`（需要 `playerctl`）

---

## 🔄 日常系统更新

需要时更新指定 flake input，查看差异后构建和应用当前 checkout。
以下命令在已安装系统的 Nushell 中执行；缓存、代理和首次采用说明见
[维护指南](maintenance.zh-CN.md)。

### 更新指定输入

input 是 flake 的依赖输入，可能提供多个应用；更新一个 input 不保证只改变
一个软件。如果 URL 固定了 revision 或 tag，先修改 `flake.nix` 中的 pin。

```nu
cd /path/to/dotfiles
with-env (dotfiles-maint-config) {
  nix flake update nixpkgs
}
git diff -- flake.nix flake.lock
git add flake.nix flake.lock
git commit -m "chore: update nixpkgs input"
maint-switch
```

将 `nixpkgs` 换成需要更新的输入，只暂存预期差异。Renovate 已停用。
建议激活前提交，但 `maint-switch` 不强制要求 checkout 干净。它直接构建当前
checkout，不拉取 Git 更新、不更新 inputs，也不运行缓存门禁。缺少替代时可能
需要编译。内核或 NVIDIA 变化会自动选择下次启动生效；`--boot` 可显式选择该模式。

### 中国大陆网络须知

源码获取和二进制缓存下载使用不同路径。更新 inputs 时使用
`dotfiles-maint-config` 提供的局部代理。Nix 优先直连 USTC，其次尝试官方缓存，
再尝试目标已声明的第三方缓存；China profile 的优先级依次为 10、40、60。

配置的代理只供 `nix-daemon` 和 `/etc/dotfiles/nix-network.json` 中的维护设置
使用，不导出到桌面会话，也不通过 `sudo` 传给激活过程。

### Codex 代理恢复指引

个人 `homePC` 和 `linglong` 配置默认启用
`dotfiles.codex.proxyRecovery.enable`，把恢复指引追加到用户的全局 Codex
`~/.codex/AGENTS.md`。预期经过代理的连接在常规重试耗尽后仍失败时，Codex 会报告
错误和尝试次数，请用户切换代理节点后继续受阻操作。切换节点只是恢复建议，
不代表已查明根因。复用 Codex 模块及 headless 消费者默认关闭此选项。
在 Home Manager 模块中设置普通的 `false` 即可覆盖个人默认值：

```nix
dotfiles.codex.proxyRecovery.enable = false;
```

其他个人指令可通过上游可合并选项追加；开关启用时，它会与代理指引同时保留：

```nix
programs.codexBase.extraInstructions = ''
  在此填写其他个人指令。
'';
```


---

## 🌐 网络代理 & 动态路由

系统采用 **Nix 维护路径作用域的本地代理**策略：
- **Nix 维护流量**：`nix-daemon` 使用 `http://127.0.0.1:7897`，`maint-*` 命令从 `/etc/dotfiles/nix-network.json` 读取同一组代理环境变量。
- **桌面应用**：GUI 应用默认不会从 NixOS 配置继承 `http_proxy` / `https_proxy` / `all_proxy`。
- **Clash Verge（用户 GUI）**：在个人 GUI 主机上自动启动，负责处理实际的上游连接（如局域网代理、机场 WiFi、5G 热点等）。

| 项目 | 详情 |
| :--- | :--- |
| **WiFi** | `NetworkManager` |
| **Nix 维护代理** | 指向 `http://127.0.0.1:7897`；仅作用于 `nix-daemon` 和 `maint-*` 命令 |
| **Clash Verge** | 处理实际上游路由（局域网代理、机场、热点等） |
| **Nix Substituters** | 优先 USTC，其次官方缓存，再尝试已声明的第三方缓存 |

### 设置上游局域网代理

例如 `192.168.0.116:7890`：

1.  通过官方托盘图标或应用启动器打开 **Clash Verge**；其 GUI 服务会自动启动。
2.  进入 **Profiles** -> **New Local Profile**。
3.  右键新配置文件 -> **Edit File**。
4.  将局域网代理添加为"Proxy"节点：
    ```yaml
    proxies:
      - name: "My LAN Proxy"
        type: http # 或 socks5
        server: 192.168.0.116
        port: 7890

    proxy-groups:
      - name: Proxy
        type: select
        proxies:
          - "My LAN Proxy"
    ```
5.  选择此配置文件激活。系统将自动通过本地回环接口路由流量。

### Clash 配置持久化

Clash Verge 的配置文件数据持久化在 `~/.local/share/io.github.clash-verge-rev.clash-verge-rev/` 中，重启后保留。远程订阅链接不再通过本仓库托管；需要时请在 Clash Verge GUI 中按当前服务商支持的方式配置。

### 防止 OpenAI/ChatGPT 的 QUIC 流量直连

本仓库不会通过 Chrome 的 `QuicAllowed = false` 策略全局禁用 QUIC，因为这也会影响本地 HTTP/3 Web 应用的开发和测试。Clash Verge 中的以下规则只拒绝 OpenAI/ChatGPT 的 UDP 流量，使浏览器回退到经代理转发的 TCP。

普通重启后不需要重复设置。重装系统、重新导入订阅、重置订阅增强配置，或者更换主订阅后，应检查并恢复这些规则：

1. 打开 Clash Verge 的 **Profiles** 页面。
2. 右键当前使用的订阅，选择 **Edit Rules**（编辑规则）。
3. 删除重复的 OpenAI/ChatGPT 自定义规则，然后按以下顺序将四条规则放在规则列表最前面：
   ```yaml
   AND,((NETWORK,UDP),(DOMAIN-SUFFIX,openai.com)),REJECT
   AND,((NETWORK,UDP),(DOMAIN-SUFFIX,chatgpt.com)),REJECT
   DOMAIN-SUFFIX,openai.com,Proxy
   DOMAIN-SUFFIX,chatgpt.com,Proxy
   ```
4. 保存并刷新当前订阅，使增强规则重新生成运行配置。

这里的 `Proxy` 必须是订阅中实际存在的代理策略组名称；如果订阅使用其他名称，应同步替换后两条规则中的 `Proxy`。这些规则必须位于订阅的一般规则和 `MATCH` 规则之前。

验证时，在 Clash Verge 日志中访问一次 `chatgpt.com` 并执行 Google 登录：

- OpenAI/ChatGPT 的 UDP 443 应显示 `using REJECT`。
- 同一域名的 TCP 443 应显示 `using Proxy[...]`。
- 不应再出现 OpenAI/ChatGPT UDP `using DIRECT`。

仅添加 `DOMAIN-SUFFIX,...,Proxy` 不足以覆盖所有情况。Mihomo 在 UDP 请求匹配到不支持 UDP 的代理节点时会继续向下匹配，最终可能使用 `DIRECT`；前两条规则通过拒绝 QUIC，阻止浏览器从直连出口暴露所在地区。

---

## 🎮 游戏（`homePC` 和 `linglong`）

游戏工作流在 `homePC` 和 `linglong` 上配置。两台主机都使用 Steam、Proton-GE 和 GameMode 运行 D2R；`homePC` 使用 NVIDIA 驱动，`linglong` 使用 AMD 780M 的 Mesa/Vulkan 驱动。

### Battle.net 安装（Steam + Proton）

Battle.net 作为**非 Steam 游戏**添加到 Steam，通过 Proton 兼容层运行。
只有 Battle.net 通过 Wine 导出 SNI 托盘项时才预期显示图标；本配置不添加 XEmbed 桥。

1. 下载 `Battle.net-Setup.exe`（官网检测到 Linux UA 会屏蔽下载按钮，用 `curl` 绕过）：
   ```nushell
   # 国服（中国大陆）
   curl -L -o Battle.net-Setup-CN.exe "https://downloader.battlenet.com.cn/download/getInstallerForGame?os=win&gameProgram=BATTLENET_APP&version=Live"
   # 国际服（备用）
   curl -A "Mozilla/5.0 (Windows NT 10.0; Win64; x64)" -L -o Battle.net-Setup.exe "https://www.battle.net/download/getInstallerForGame?os=win&locale=enUS&version=LIVE&gameProgram=BATTLENET_APP"
   ```
2. Steam → **游戏库** → 左下角**添加游戏** → **添加非 Steam 游戏**，选择下载的安装程序
3. 右键该条目 → **属性** → **兼容性** → 勾选"强制使用特定 Steam Play 兼容工具" → 选择 **Proton-GE**
4. 启动，完成 Battle.net 安装流程
5. 安装完成后，**编辑同一个非 Steam 游戏条目**，不要继续启动 `Battle.net-Setup*.exe`，也不要新建一个新的非 Steam 游戏条目
6. 在 Nushell 中获取已安装的 Battle.net 路径：
   ```nushell
   d2r-bnet-steam
   ```
7. 将输出中的 `target` 填入 Steam 属性里的 **Target**，将 `start_in` 填入 **Start In**。两个字段都要保留双引号，因为路径里有空格和 `(x86)`：
   ```text
   Target:
   "/home/ysun/.local/share/Steam/steamapps/compatdata/<ID>/pfx/drive_c/Program Files (x86)/Battle.net/Battle.net.exe"

   Start In:
   "/home/ysun/.local/share/Steam/steamapps/compatdata/<ID>/pfx/drive_c/Program Files (x86)/Battle.net"
   ```
8. 在同一个 Steam 条目的 **Launch Options** 中填入已验证的启动项：
   ```text
   LD_PRELOAD= DISABLE_VK_LAYER_VALVE_steam_overlay_1=1 VK_LOADER_LAYERS_DISABLE='*steam_overlay*' gamemoderun %command%
   ```
   Steam UI 里的 **在游戏中启用 Steam 界面** 开关对这个非 Steam Battle.net 条目不可靠；即使界面显示关闭，实际运行时仍可能注入 `gameoverlayrenderer.so` 并允许 `Shift+Tab` 呼出 overlay。上面的环境变量用于硬禁用 Steam overlay，`gamemoderun` 经实测可明显降低 D2R 的 CPU 占用。
9. 通过 Battle.net 安装并启动 D2R

`Battle.net-Setup*.exe` 只用于第一次安装。日常启动必须指向 prefix 里的 `Battle.net.exe`；否则每次点击 Play 都会再次运行安装器，看起来像“重新安装”或“安装后再更新”。Steam 会按非 Steam 游戏条目创建 Proton prefix，新建条目可能分配新的 `compatdata/<ID>`，所以安装完成后优先编辑原条目。

> Steam 为每个非 Steam 游戏创建独立的 Proton prefix，存储在 `~/.local/share/Steam/steamapps/compatdata/<数字ID>/`。

D2R 启动后，尽量最小化 Battle.net 主窗口。Battle.net 的 Chromium/CEF 界面保持可见时，可能在 D2R 之外继续增加 CPU、GPU 和合成器负载。

### D2R Mod 安装

**第一步：找到 D2R 所在的 Proton 前缀**

```nushell
glob ($env.HOME + "/.local/share/Steam/steamapps/compatdata/*/pfx/drive_c/Program Files \\(x86\\)/Diablo II Resurrected")
```

记录输出路径中的数字 ID（即 `compatdata/<ID>`）。

**第二步：放入 mod 文件**

D2R mod 目录结构（以 `ProjectDiablo2` 为例）：

```
<D2R安装目录>/
└── mods/
    └── ProjectDiablo2/        ← 目录名 = mod 名
        └── ProjectDiablo2.mpq  ← .mpq 文件名 = mod 名
```

```nushell
let d2r = $"($env.HOME)/.local/share/Steam/steamapps/compatdata/<PREFIX_ID>/pfx/drive_c/Program Files (x86)/Diablo II Resurrected"
mkdir $"($d2r)/mods/ProjectDiablo2"
cp ProjectDiablo2.mpq $"($d2r)/mods/ProjectDiablo2/"
```

很多 mod 会附带 Windows 批处理文件（`*.bat`）来生成配置或补丁文件。先进入上面创建或复制的 mod 目录，再用 `d2r-bat` 运行对应的批处理文件：

```nushell
cd $"($d2r)/mods/ProjectDiablo2"
d2r-bat setup.bat
```

`d2r-bat` 会自动找到 D2R 的 Proton prefix 和 `proton-ge-bin` 里的 Wine。如果不进入具体 mod 目录，也可以直接传相对 `mods/` 的路径：

```nushell
d2r-bat ProjectDiablo2/setup.bat
```

**第三步：设置启动参数**

在 Battle.net → D2R **游戏设置 → 其他参数** 中添加：
```
-mod ProjectDiablo2 -txt
```

> `-mod` 指定 mod 名（与 `mods/` 下子目录名一致），`-txt` 允许 mod 覆盖文本文件（部分 mod 必需）。

---

## 🛠 注意事项

### 数据持久化
本系统采用**临时根文件系统**方案。仅特定目录在重启之间保持持久化，详见上方"持久化路径"表格。

### 软件渲染（仅 VM）
在 GPU 加速不稳定的虚拟机环境中，通过全局设置 `LIBGL_ALWAYS_SOFTWARE=1` 强制使用软件渲染。当前维护的物理主机（`homePC` 和 `linglong`）不包含此设置。

### Fcitx5 Wayland 输入无法切换（Ctrl+Space 失效）

即使 `fcitx5-remote` 仍可连接且切换命令成功返回，Fcitx5 Wayland 前端也可能已经
失效。此时原生 Wayland 应用可能仍停留在美式键盘，而 XWayland 应用仍能切换输入法。
这与合成器的快捷键抑制是两个独立问题。

手动重启现有的 Fcitx5 自启动服务即可恢复：

```nu
systemctl --user restart app-org.fcitx.Fcitx5@autostart.service
```

> UWSM 会在图形会话就绪后通过此 XDG 自启动服务启动 Fcitx5。仅在 Wayland 前端
> 失效时重启该服务；无需重新加载合成器。

### GitHub CLI 认证

`gh` 通过声明式配置安装，但它的登录状态由用户态管理。全新安装后，用 sops 中保存的 GitHub token 认证一次：

```nu
open /run/secrets/github-mcp-token | str trim | ^gh auth login --with-token
^gh config set git_protocol ssh --host github.com
```

在 `homePC` 和 `linglong` 上，`~/.config/gh` 已持久化，因此这次登录会跨重启保留。不要用 Nix 或 sops 管理 `~/.config/gh/hosts.yml`；这个文件由 `gh` 自己维护和迁移。


### Sops 首次引导
如果你在新机器上运行 `sops` 时找不到密钥，请在 Nushell 中运行：
```nu
$env.SOPS_AGE_KEY_FILE = ("~/.config/sops/age/keys.txt" | path expand)
```
此设置已在 `config.nu` 中配置，但在未重启或未重新应用配置时可能需要手动执行。
