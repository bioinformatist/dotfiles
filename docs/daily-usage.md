# Daily Usage Guide

#### [中文](daily-usage.zh-CN.md) | English

An overview of applications, keybindings, and day-to-day workflows configured in this NixOS system.

## 🖥️ Host Configuration

This repository currently manages the `homePC` workstation and `linglong` keyboard PC configurations.

| Property | `homePC` | `linglong` |
| :--- | :--- | :--- |
| **Hostname** | `homePC` | `linglong` |
| **Architecture** | `x86_64-linux` | `x86_64-linux` |
| **User** | `ysun` | `ysun` |
| **Boot** | systemd-boot | systemd-boot |
| **Root FS** | Ephemeral (`tmpfs`), persistent at `/persist` | Ephemeral (`tmpfs`), persistent at `/persist` |
| **Networking** | `NetworkManager` | `NetworkManager` |
| **GPU** | NVIDIA hardware acceleration | AMD hardware acceleration |
| **Timezone** | `Asia/Shanghai` | `Asia/Shanghai` |

### NixOS Infrastructure Modules

| Module | Purpose |
| :--- | :--- |
| [disko](https://github.com/nix-community/disko) | Declarative disk partitioning (GPT, btrfs subvolumes for `/nix` and `/persist`) |
| [impermanence](https://github.com/nix-community/impermanence) | Ephemeral root — only whitelisted paths survive reboot |
| [sops-nix](https://github.com/Mic92/sops-nix) | Declarative secret management with Age encryption (same key shared across machines) |
| [home-manager](https://github.com/nix-community/home-manager) | User-level configuration (integrated as NixOS module) |

### Persisted Paths (Impermanence)

**System**:

| Path | Purpose |
| :--- | :--- |
| `/var/log` | System logs |
| `/var/lib/alsa` | ALSA mixer and sound-card state |
| `/var/lib/bluetooth` | Bluetooth device pairings |
| `/var/lib/nixos` | NixOS state (UIDs/GIDs) |
| `/var/lib/systemd/coredump` | Crash dumps |
| `/etc/NetworkManager/system-connections` | Saved Wi-Fi / VPN profiles |
| `/var/lib/NetworkManager` | NetworkManager runtime state |
| `/var/lib/sops-nix` | Age key for secret decryption |
| `/var/lib/colord` | Color profile calibration data |
| `/var/lib/upower` | Battery and power-device history (`linglong` only) |
| `/etc/machine-id` | Stable machine identity (required by systemd / journald) |
| `/etc/ssh/ssh_host_*` | SSH host keys (prevent known_hosts warnings after reboot) |

**User (`ysun`)**:

| Path | Purpose |
| :--- | :--- |
| `~/github.com` | All source code and dotfiles |
| `~/.config/nix` | Per-user Nix config |
| `~/.config/sops` | Age private key for sops secret decryption |
| `~/.config/nushell` | Nushell user config (env.nu, config.nu) |
| `~/.config/gh` | GitHub CLI auth state |
| `~/.config/google-chrome` | Chrome profile (bookmarks, passwords, extensions) |
| `~/.codex` | Codex config, auth, history, and MCP server state |
| `~/.local/share/io.github.clash-verge-rev.clash-verge-rev` | Clash Verge proxy profiles and settings |
| `~/.config/ibus/rime` | Rime user dictionary and learned words |
| `~/.local/share/rime-sync` | Native Rime sync snapshots |
| `~/.local/share/ibus-typing-booster` | Portuguese learning data |
| `~/.local/share/TelegramDesktop` | Telegram login session and chat cache |
| `~/.local/share/Steam` | Steam games, Proton prefixes, save data |
| `~/.local/share/steam-config-nix` | Managed Steam shortcut state (homePC) |
| `~/.cargo/registry` | Cargo crate cache (speeds up Rust builds) (`homePC` only) |
| `~/.xwechat` | WeChat login and device session state |
| `~/xwechat_files` | WeChat chat history and files |
| `~/Downloads` | Downloads |
| `~/Documents` | Documents |
| `~/.local/state/noctalia` | Noctalia Settings overrides, account state, and OAuth tokens |
| `~/.cache/noctalia/calendar` | Noctalia synchronized calendar event snapshots |
| `~/.cache/fontconfig` | Font cache for GTK/Pango application startup |
| `~/.ssh/known_hosts` | SSH known hosts (persisted as file, not directory — see note in config) |
| `~/.config/hypr/monitors.lua` | Active monitor layout written by nwg-displays |
| `~/.config/hypr/monitors.conf` | Previous layout retained for rollback |

Everything else is wiped on reboot.
Removing a path from this list does not delete its existing copy under `/persist`;
retired application data must be removed from that partition separately.

---

## 🚀 Installed Software

### Desktop & GUI

| Application | Package / Source | Description |
| :--- | :--- | :--- |
| **Hyprland** | Official `inputs.hyprland` flake | v0.57.0 Lua configuration and matching portal, launched via UWSM |
| **Ghostty** | Official `inputs.ghostty` flake | v1.4.0 GPU-accelerated terminal, shared by NixOS and Home Manager |
| **Anyrun** | `pkgs.anyrun` + `pkgs.anyrun-provider` | 26.10.0 launcher with applications, rink, shell, symbols, and websearch plugins |
| **Google Chrome** | `pkgs.google-chrome` | Web browser |
| **Clash Verge** | `programs.clash-verge` (NixOS module) | GUI proxy client (network flexibility) |
| **Noctalia** | `pkgs.noctalia` + native Home Manager module | 5.4.0 bar, background, hardware controls, notifications, and panels |
| **hyprlock** | `pkgs.hyprlock` | Hyprland-native lock screen |
| **XDG Desktop Portal** | `xdg-desktop-portal-hyprland` | Hyprland-native portal for screen sharing, file dialogs, etc. |
| **WeChat** | `pkgs.wechat-uos` | WeChat desktop client with Referer download and Fcitx/controller wrappers (XWayland) |
| **grim** + **slurp** | `pkgs.grim`, `pkgs.slurp` | Wayland screen capture + region selector |
| **satty** | `pkgs.satty` | Screenshot annotation editor (arrows, text, blur, brush) |

Hyprland loads `hyprland.lua` and the writable `hypr/monitors.lua` under a nonempty
`XDG_CONFIG_HOME`, falling back to `~/.config`. Activation creates only a missing
layout file; it does not convert `monitors.conf`. Use nwg-displays 0.4.4 to save
layouts; its GUI and saved-JSON paths include the Lua DPMS (display power) patch
tracked in [#225](https://github.com/bioinformatist/dotfiles/issues/225#issuecomment-6498033996).
See [the migration procedure](maintenance.md#hyprland-057-layout-handoff) before deployment.

### Shared Noctalia Workstation Shell

The exported workstation Home Manager module starts Noctalia once from
the `hyprland.start` Lua callback in the UWSM session; its separate systemd service stays disabled. Noctalia owns the outlined multi-monitor bar, notification
daemon, attached control center and session panel, and the native network,
Bluetooth, audio, battery, brightness, and power-profile clients. NetworkManager,
BlueZ, PipeWire, UPower, and power-profiles-daemon remain the system backends.
Anyrun, Hyprlock, the KDE Polkit agent, and the existing Hyprland
keybindings continue to own launching, locking, authorization, and
hardware keys.

Noctalia defaults to a static `surface` background with wallpaper automation
disabled. The swww daemon, rotation script, and five repository-managed PNGs
are retired. Personal images and Noctalia state remain user-owned; existing
Settings overrides under `~/.local/state/noctalia` continue to take precedence.

The shared `dotfiles.noctalia.weatherLocation` option is nullable and defaults
to `null`, which disables configured weather. Yu Sun's personal Home Manager
layer sets `Guangzhou, China`, Celsius, with a 10-minute refresh. Changes made
in Noctalia Settings—including location, automatic location, unit, and refresh
interval—are written under `~/.local/state/noctalia`; those persisted overrides
load after the declarative defaults and therefore win across restarts. The
weather bar item intentionally shows only its icon and temperature, omitting
condition text.

The bar keeps workspaces 1–10 visible and uses compact CPU and GPU use
percentages, with RAM also shown as a percentage. Network, Bluetooth, volume,
notifications, and the control center use Noctalia's native panels; volume
overdrive is disabled, so the primary control stays within 0–100%. Battery,
brightness, GPU, and power-profile surfaces depend on the hardware and backend
actually reported by each host and must degrade without presenting broken
controls when a device is absent.

The calendar's `No events` pane shows the selected day's events read-only; it is
not an event editor or task list. To add Chinese statutory holidays, subscribe
to `https://yangh9.github.io/ChinaCalendar/cal_holiday.ics` through Google
Calendar's URL-subscription UI. Then connect Google independently in Noctalia
Settings on each host. Google owns the ICS subscription, while
`~/.local/state/noctalia` stores Noctalia account overrides and OAuth tokens,
and the persisted `~/.cache/noctalia/calendar/events.json` stores synchronized
event snapshots.

The tray renders applications' official StatusNotifierItem (SNI) icons. Clash
Verge, Fcitx, and WeChat use their own items when exported; there is no second
launcher or popup for them. AnyRun indexes WeChat's package-owned
`com.tencent.wechat.desktop` entry; the repository does not define a duplicate.
That entry and `SUPER + W` share one managed launch path. `SUPER + W` launches
or restores a missing main window, then hides or shows every currently mapped
WeChat child window with it as one preserved group. `SUPER + C` exits the
complete application when the main window is active, but closes only the active
child when used on a WeChat child window.
Battle.net appears only if the Wine application exports SNI; absence is an
observation, not evidence that a compatibility bridge should be added.

The workstation module exposes `dotfiles.noctalia.d2r.enable`, which defaults
to `false`. Both personal hosts enable it and place the pinned
[`bioinformatist/d2r-tz`](https://github.com/bioinformatist/noctalia-d2r)
plugin after weather in the bar. It shows the current and next Reign of the
Warlock online D2R Terror Zones from D2Runewizard, with XP and loot grades and
a source tooltip.
The plugin supplies its own zone groups and ratings; the personal layer selects
Simplified Chinese zone names. No account or token is needed. Noctalia Settings
can persist plugin and bar overrides under `~/.local/state/noctalia`, so check
those if the live bar differs from the declared layout. The reusable workstation
export still keeps Clash disabled by default; the personal Home Manager layer
starts Clash Verge for the maintained personal GUI hosts in the UWSM session.

### Evaluated But Not Installed

| Application | Decision |
| :--- | :--- |
| **Warp Terminal** | Not a good fit for this system. It needs extra NixOS/Nushell compatibility wrapping, and its OpenAI integration currently supports API-key billing rather than reusing a ChatGPT Plus/Pro subscription. |

### TUI & Shell

| Application | Package / Source | Description |
| :--- | :--- | :--- |
| **[Nushell](https://www.nushell.sh/)** | `pkgs.nushell` (default shell) | Modern shell treating data as structured tables |
| **[Starship](https://starship.rs/)** | Home Manager | Minimal, blazing-fast cross-shell prompt |
| **[Helix](https://helix-editor.com/)** (`hx`) | `pkgs.helix` + Home Manager | Modal text editor (`$EDITOR` / `$VISUAL`) |
| **[Yazi](https://yazi-rs.github.io/)** (`y`) | `pkgs.yazi` | Blazing fast terminal file manager (Rust). Use `y` (not `yazi`) — the shell wrapper changes your cwd on exit |
| **[ripgrep](https://github.com/BurntSushi/ripgrep)** (`rg`) | Home Manager | Recursive regex search tool |

Zellij has been retired from the maintained workstation configurations.
Helix and Yazi use the main nixpkgs in workstation and exported TUI modules.
Yazi's archive helper is `_7zz` (`7zz`).

### System Utilities

| Package | Description |
| :--- | :--- |
| `git` | Version control |
| `gh` | GitHub CLI |
| `wl-clipboard` | Wayland clipboard utilities (`wl-copy` / `wl-paste`) |
| `proxychains` | Force any program through SOCKS5/HTTP proxy (`127.0.0.1:7897`) |
| `nix-ld` | Dynamic linker for unpatched binaries |

### Input Method

Personal workstations use the IBus Wayland frontend. `Ctrl + Space` cycles
through the US keyboard, Rime, and Typing Booster. Rime defaults to Rime Ice
and retains Cantonese Jyutping; `F4` opens its schema menu. Typing Booster uses
the Brazilian Portuguese dictionary (`pt_BR`) with word suggestions and
conservative automatic candidate selection.

The US layout and Right Alt Compose are unchanged: press and release Right Alt,
then type `'` and `a` for `á`, `~` and `a` for `ã`, `,` and `c` for `ç`, or
`^` and `e` for `ê`.

Rime learning data lives in `~/.config/ibus/rime` and native sync snapshots in
`~/.local/share/rime-sync`, outside Git. Portuguese learning data lives in
`~/.local/share/ibus-typing-booster`. Both are persistent.

Rime's **Sync data** action creates and merges snapshots. The user timer
`rime-drive-sync.timer` transfers them hourly: each workstation uploads only
its own Rime Ice and Jyutping `*.userdb.txt` files and downloads the other workstation's snapshots
from the private Google Drive `RimeSync` folder. It never deletes snapshots or
copies live databases. Let the transfer finish before running **Sync data**
to merge incoming words. Allow one minute for newly generated snapshots before
transferring them. To transfer on demand, run
`systemctl --user start rime-drive-sync.service`.

On a new workstation, configure the `rime-drive` remote with `rclone config`
using the same Google account, OAuth client and `drive.file` scope. Keep the
credentials in persistent local configuration, never Git. Without authorization
the timer skips transfers if the config file is absent. The shared Rclone OAuth
client may be rate-limited in the future; local input remains available.
To recover a lost local dictionary, download its own saved snapshots separately
before invoking Rime's native restore. Typing Booster remains local.

### Fonts

| Font | Usage |
| :--- | :--- |
| Sarasa Gothic | Default sans-serif (CJK) |
| Noto Sans/Serif CJK SC | Fallback CJK fonts |
| JetBrains Mono | Default monospace |

### Services & Security

| Item | Detail |
| :--- | :--- |
| **PipeWire** | Audio server (ALSA + PulseAudio compat, 32-bit support) |
| **OpenSSH** | SSH daemon enabled |
| **ssh-agent** | User-level SSH agent (Home Manager service) |
| **rtkit** | Realtime scheduling for PipeWire |
| **sudo** | `ysun` has passwordless `NOPASSWD` sudo |

---

## ⌨️ Keybindings (Hyprland)

The **SUPER** key (Windows key) is the primary modifier for most shortcuts.

### System Actions
| Command | Action |
| :--- | :--- |
| `SUPER + SHIFT + Q` | **Force Logout** (Kill Hyprland session) |
| `SUPER + C` | Close the active window; on WeChat's main window, exit the complete application |
| `SUPER + V` | Toggle **Floating** |
| `SUPER + F` | Toggle **Maximized** (keeps input-method candidates visible) |
| `SUPER + SHIFT + F` | Toggle **Fullscreen** |
| `CTRL + Space` | Cycle US keyboard, Rime and Typing Booster (bypasses application shortcut inhibition) |
| `SUPER + Return` | Launch **Terminal** (Ghostty) |
| `SUPER + W` | Launch or restore **WeChat**, then hide/show its mapped windows as one preserved group |
| `SUPER + S` | Launch Signal, bring its main window to the current workspace, or hide it without quitting |
| `SUPER + L` | **Lock Screen** (hyprlock) |
| `SUPER + R` | Enter **Resize Mode** (arrow keys to resize, `Escape` to exit) |
| `ALT + A` | **Screenshot** region → annotate (satty) → clipboard |
| `Print` | **Screenshot** region → annotate (satty) → clipboard |
| `SUPER + Print` | **Screenshot** full screen → annotate (satty) → clipboard |

### Window & Workspace Management
| Command | Action |
| :--- | :--- |
| `SUPER + Arrow Keys` | Move focus between windows |
| `SUPER + SHIFT + Arrow Keys` | Move/swap window position |
| `SUPER + [1-0]` | Switch to **Workspace** 1-10 |
| `SUPER + SHIFT + [1-0]` | Move active window to **Workspace** 1-10 |
| `SUPER + T` | Toggle the Telegram special workspace |
| `SUPER + G` | Toggle Group (Tabs) |
| `SUPER + A` | Change active window within Group |
| `SUPER + P` | Pseudo-tile (Dwindle layout) |
| `SUPER + J` | Toggle split direction (Dwindle layout) |
| `SUPER + Mouse LMB` | Drag to move window |
| `SUPER + Mouse RMB` | Drag to resize window |

### Multimedia Keys

Volume and brightness bindings repeat while held and work while locked. Playback
bindings work while locked without repeating.

- **Volume**: `XF86AudioRaiseVolume` / `LowerVolume` / `Mute`
- **Brightness**: `XF86MonBrightnessUp` / `Down`
- **Playback**: `XF86AudioPlay` / `Next` / `Prev` (Requires `playerctl`)

---

## 🔄 Daily System Update

Update selected flake inputs when needed, review the changes, then build and
apply the current checkout. These commands use Nushell on an installed system;
see the [Maintenance Guide](maintenance.md) for cache, proxy, and adoption details.

### Update a Selected Input

An input is a flake dependency and may supply several applications. Updating
one input does not necessarily update only one package. If its URL pins a
revision or tag, edit the pin in `flake.nix` first.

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

Replace `nixpkgs` with the input you need and stage only intended changes.
Renovate is disabled. Committing before activation is recommended, but
`maint-switch` does not require a clean checkout. It builds the current checkout
without pulling from Git, updating inputs, or running a cache gate. Missing
substitutes may require compilation. Kernel or NVIDIA changes automatically
select activation for the next boot; `--boot` explicitly requests that mode.

### China Network Note

Source fetching and binary cache downloads use different paths. Input updates
use the scoped proxy from `dotfiles-maint-config`. Nix tries USTC directly
first, then the official cache, then the target's declared third-party caches.
The China profile declares priorities 10, 40, and 60 respectively.

The configured proxy feeds `nix-daemon` and `/etc/dotfiles/nix-network.json`
for maintenance commands. It is not exported to desktop sessions or passed
through `sudo` for activation.

### Codex Proxy Recovery Guidance

The personal `homePC` and `linglong` configurations enable
`dotfiles.codex.proxyRecovery.enable` by default. It appends guidance to the
user's global Codex `~/.codex/AGENTS.md`: after normal retries fail on a
connection expected to use a proxy, Codex reports the error and attempt count
and asks you to switch proxy nodes before continuing. A node switch is a
recovery suggestion, not a diagnosis. The reusable Codex module and headless
consumer leave this option disabled by default. Set it to `false` in a Home
Manager module to override the personal default:

```nix
dotfiles.codex.proxyRecovery.enable = false;
```

Add other personal guidance through the mergeable upstream option; it is
appended alongside the proxy guidance when that switch is enabled:

```nix
programs.codexBase.extraInstructions = ''
  Your additional instructions here.
'';
```


---

## 🌐 Network Proxy & Dynamic Routing

The system follows a **Nix maintenance-scoped localhost proxy** strategy:
- **Nix maintenance traffic**: `nix-daemon` uses `http://127.0.0.1:7897`, and `maint-*` commands read the same proxy env from `/etc/dotfiles/nix-network.json`.
- **Desktop applications**: GUI apps do not inherit `http_proxy` / `https_proxy` / `all_proxy` from NixOS config by default.
- **Clash Verge (User GUI)**: Starts automatically on personal GUI hosts and handles the actual upstream connection (e.g., your LAN proxy, airport Wi-Fi, 5G hotspot).

| Item | Detail |
| :--- | :--- |
| **WiFi** | `NetworkManager` |
| **Nix Maintenance Proxy** | Points to `http://127.0.0.1:7897`; scoped to `nix-daemon` and `maint-*` commands |
| **Clash Verge** | Handles actual upstream routing (LAN proxy, airport, hotspot, etc.) |
| **Nix Substituters** | USTC first, then the official cache, then declared third-party caches |

### Setting up an Upstream LAN Proxy

For example, `192.168.0.116:7890`:

1.  Open **Clash Verge** from its official tray icon or the application launcher; its GUI service starts automatically.
2.  Go to **Profiles** -> **New Local Profile**.
3.  Right-click the new profile -> **Edit File**.
4.  Add your LAN proxy as a "Proxy" node:
    ```yaml
    proxies:
      - name: "My LAN Proxy"
        type: http # or socks5
        server: 192.168.0.116
        port: 7890

    proxy-groups:
      - name: Proxy
        type: select
        proxies:
          - "My LAN Proxy"
    ```
5.  Select this profile to activate it. The system will automatically route traffic through it via the localhost interface.

### Clash Profile Persistence

Clash Verge profile data is persisted at `~/.local/share/io.github.clash-verge-rev.clash-verge-rev/` and survives reboots. Remote subscription links are no longer managed by this repository; configure profiles in the Clash Verge GUI using the currently supported provider flow.

### Preventing direct OpenAI/ChatGPT QUIC traffic

This repository does not disable QUIC globally with Chrome's `QuicAllowed = false` policy because that would also affect local HTTP/3 web application development and testing. The following Clash Verge rules reject UDP only for OpenAI and ChatGPT, causing the browser to fall back to proxied TCP.

The rules survive an ordinary reboot. Check and restore them after reinstalling the system, re-importing a subscription, resetting its enhancements, or switching to a new primary subscription:

1. Open the **Profiles** page in Clash Verge.
2. Right-click the active subscription and select **Edit Rules**.
3. Remove duplicate custom OpenAI/ChatGPT rules, then place these four rules at the start of the rule list in this order:
   ```yaml
   AND,((NETWORK,UDP),(DOMAIN-SUFFIX,openai.com)),REJECT
   AND,((NETWORK,UDP),(DOMAIN-SUFFIX,chatgpt.com)),REJECT
   DOMAIN-SUFFIX,openai.com,Proxy
   DOMAIN-SUFFIX,chatgpt.com,Proxy
   ```
4. Save and refresh the active subscription so the enhanced rules are applied to the generated runtime configuration.

`Proxy` must be the name of an existing proxy policy group in the subscription. If the subscription uses another name, replace `Proxy` in the last two rules. These rules must precede the subscription's general rules and its `MATCH` rule.

To verify the result, open `chatgpt.com`, perform a Google sign-in, and inspect the Clash Verge logs:

- UDP 443 for OpenAI/ChatGPT should show `using REJECT`.
- TCP 443 for the same domains should show `using Proxy[...]`.
- OpenAI/ChatGPT UDP must no longer show `using DIRECT`.

Adding only `DOMAIN-SUFFIX,...,Proxy` does not cover every case. When a UDP request selects a proxy node without UDP support, Mihomo continues matching subsequent rules and may eventually use `DIRECT`. The first two rules reject QUIC so the browser cannot expose its location through a direct connection.

---

## 🎮 Gaming (`homePC` and `linglong`)

The gaming workflow is configured on both `homePC` and `linglong`. Both hosts use Steam, Proton-GE, and GameMode for D2R; `homePC` uses the NVIDIA driver while `linglong` uses the AMD 780M Mesa/Vulkan stack.

### Battle.net Installation (Steam + Proton)

On homePC, Home Manager manages the existing **BattleNet** non-Steam shortcut through steam-config-nix. It retains App ID `3155648754`, the original Proton prefix, GE-Proton, GameMode and overlay suppression.

1. Sign in to Steam first if this is a clean Steam installation.
2. Rebuild with `maint-switch`. If Steam is open, the patcher waits for it to close; do not force-close a running game. If the first service run preceded Steam initialization, close Steam after signing in and run `systemctl --user start steam-config-patcher`.
3. Open Steam and launch **BattleNet**. On an empty prefix, this starts the pinned official mainland China installer. Use its default installation directory. After installation, the same entry starts the installed client automatically.
4. Sign in to Battle.net and install or launch D2R from its interface. Account authentication, terms and game updates remain under the official client's control.

The existing D2R install does not need to be moved or reinstalled. Do not delete the shortcut, reset its Proton prefix or create another entry. If the launcher is incomplete, use the official installer to repair it; the launch hook does not delete or reset data.

Linglong retains its existing Steam entry until its App ID has been verified and adopted separately. Its Proton prefix is independent of homePC.

After D2R starts, minimize the Battle.net main window if possible. Leaving the Chromium/CEF Battle.net UI visible can add CPU/GPU/compositor load on top of D2R.

### D2R Mod Installation

**Step 1 — Find the D2R Proton prefix**

```nushell
glob "~/.local/share/Steam/steamapps/compatdata/*/pfx/drive_c/Program Files (x86)/Diablo II Resurrected"
```

Note the numeric ID in the returned path.

**Step 2 — Drop in mod files**

D2R mods follow a fixed directory layout (using `ProjectDiablo2` as an example):

```
<D2R install dir>/
└── mods/
    └── ProjectDiablo2/        ← dir name = mod name
        └── ProjectDiablo2.mpq  ← .mpq name = mod name
```

```nushell
let d2r = $"($env.HOME)/.local/share/Steam/steamapps/compatdata/<PREFIX_ID>/pfx/drive_c/Program Files (x86)/Diablo II Resurrected"
mkdir $"($d2r)/mods/ProjectDiablo2"
cp ProjectDiablo2.mpq $"($d2r)/mods/ProjectDiablo2/"
```

**Step 3 — Set launch arguments**

In Battle.net → D2R **Game Settings → Additional command line arguments**:
```
-mod ProjectDiablo2 -txt
```

> `-mod` specifies the mod name (must match the subdirectory under `mods/`). `-txt` enables text file overrides required by some mods.

---

## 🛠 Tips & Tricks

### Data Persistence
This system uses an **ephemeral root** approach. Only specific directories are persisted between reboots — see the Persisted Paths table above.

### Software Rendering (VM Only)
In VM environments where GPU acceleration is unstable, software rendering is forced globally via `LIBGL_ALWAYS_SOFTWARE=1`. The maintained physical hosts (`homePC` and `linglong`) do not include this setting.

### IBus Not Switching

Check the current engine with `ibus engine`. If it cannot switch, log out and
back in to restart IBus using Hyprland's Wayland frontend.

### GitHub CLI Authentication

`gh` is installed declaratively, but its auth state is user-managed. After a fresh install, authenticate once with the GitHub token stored in sops:

```nu
open /run/secrets/github-mcp-token | str trim | ^gh auth login --with-token
^gh config set git_protocol ssh --host github.com
```

On `homePC` and `linglong`, `~/.config/gh` is persisted so this login survives reboot. Do not manage `~/.config/gh/hosts.yml` with Nix or sops; `gh` owns and migrates that file itself.


### Sops Bootstrapping (First Time)
If you are on a new machine and `sops` fails to find your keys, run this in Nushell:
```nu
$env.SOPS_AGE_KEY_FILE = ("~/.config/sops/age/keys.txt" | path expand)
```
This is already configured in `config.nu`, but may be needed if you haven't rebooted or re-applied the configuration.
