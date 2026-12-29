{
  inputs,
  config,
  osConfig,
  pkgs,
  lib,
  ...
}:
{
  imports = [
    (import ../../home/workstation.nix { inherit inputs; })
  ];

  home.pointerCursor = {
    name = "Bibata-Modern-Classic";
    package = pkgs.bibata-cursors;
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  dotfiles.noctalia.weatherLocation = "Guangzhou, China";
  dotfiles.noctalia.weatherRefreshMinutes = 10;
  dotfiles.noctalia.d2r.enable = true;
  programs.noctalia.settings = lib.mkIf config.dotfiles.noctalia.d2r.enable {
    plugin_settings."bioinformatist/d2r-tz".zone_language = "zh-Hans";
  };
  dotfiles.hyprland.rightAltCompose = true;

  wayland.windowManager.hyprland.extraConfig = lib.mkAfter ''
    hl.window_rule({ name = "signal_float", match = { initial_class = "^signal$" }, float = true })

    hl.bind("SUPER + S", function()
        local workspace = hl.get_active_workspace()
        if not workspace then return end

        local signal = hl.get_window("initialclass:^signal$")
        if not signal then
            hl.dispatch(hl.dsp.exec_cmd("${lib.getExe pkgs.signal-desktop}"))
        elseif signal.workspace.id == workspace.id then
            hl.dispatch(hl.dsp.window.move({ window = signal, workspace = "special:signal", follow = false }))
        else
            hl.dispatch(hl.dsp.window.move({ window = signal, workspace = workspace, follow = false }))
            hl.dispatch(hl.dsp.focus({ window = signal }))
        end
    end)
  '';

  systemd.user.services.clash-verge-gui = {
    Unit = {
      Description = "Clash Verge graphical client";
      After = [
        "graphical-session.target"
      ];
      ConditionPathExists = "/run/current-system/sw/bin/clash-verge";
    };
    Service = {
      ExecStart = "/run/current-system/sw/bin/clash-verge";
      Environment = "PATH=${lib.makeBinPath [ pkgs.coreutils ]}:/run/current-system/sw/bin";
      Slice = "app-graphical.slice";
      Restart = "on-failure";
      RestartSec = 3;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  dotfiles.codex.trustedProjects = [
    "/home/ysun/github.com/bioinformatist/dotfiles"
  ];
  dotfiles.codex.personalRules.enable = true;
  dotfiles.codex.proxyRecovery.enable = lib.mkDefault true;

  home.packages = [
    pkgs.rclone
    inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.chatgpt
    # Keep the office suite user-scoped on our two workstations. Match the
    # NixOS module's font integration without installing it system-wide.
    (pkgs.onlyoffice-desktopeditors.override { extraFontPackages = osConfig.fonts.packages; })
    pkgs.signal-desktop
  ];

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = [ "google-chrome.desktop" ];
      "application/xhtml+xml" = [ "google-chrome.desktop" ];
      "x-scheme-handler/http" = [ "google-chrome.desktop" ];
      "x-scheme-handler/https" = [ "google-chrome.desktop" ];
      "x-scheme-handler/clash" = [ "clash-verge.desktop" ];
      "x-scheme-handler/clash-verge" = [ "clash-verge.desktop" ];
      "x-scheme-handler/codex" = [ "chatgpt.desktop" ];
    };
  };

  # Rime and Typing Booster keep mutable learning data outside the repository.
  xdg.configFile = {
    "ibus/rime/default.custom.yaml".text = ''
      patch:
        __include: rime_ice_suggestion:/
        schema_list:
          - schema: rime_ice
          - schema: jyut6ping3
        menu/page_size: 9
        ascii_composer/switch_key/Shift_L: commit_code
        ascii_composer/switch_key/Shift_R: noop
    '';
    "ibus/rime/jyut6ping3.custom.yaml".text = ''
      patch:
        switches:
          - name: ascii_mode
            reset: 0
          - name: full_shape
            reset: 0
          - name: simplification
            reset: 0
          - name: ascii_punct
            reset: 0
    '';
    "autostart/ibus-daemon.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=IBus
      Hidden=true
    '';
  };

  dconf.settings = {
    "desktop/ibus/general" = {
      preload-engines = [
        "xkb:us::eng"
        "rime"
        "typing-booster"
      ];
      engines-order = [
        "xkb:us::eng"
        "rime"
        "typing-booster"
      ];
      use-system-keyboard-layout = true;
    };
    "org/freedesktop/ibus/engine/typing-booster" = {
      dictionary = "pt_BR";
      inputmethod = "NoIME";
      wordpredictions = true;
      emojipredictions = false;
      autoselectcandidate = 1;
      inlinecompletion = 0;
    };
  };

  home.activation.rimeInstallation = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    RIME_DIR="$HOME/.config/ibus/rime"
    mkdir -p "$RIME_DIR" "$HOME/.local/share/rime-sync"
    chmod 700 "$HOME/.local/share/rime-sync"
    if [ ! -f "$RIME_DIR/installation.yaml" ]; then
      printf '%s\n' 'installation_id: "${osConfig.networking.hostName}"' "sync_dir: \"$HOME/.local/share/rime-sync\"" > "$RIME_DIR/installation.yaml"
    fi
  '';

  # Rime owns dictionary merging. The transport only copies native snapshots.
  systemd.user.services.rime-drive-sync = {
    Unit = {
      Description = "Transfer Rime dictionary snapshots via Google Drive";
      ConditionPathExists = "%h/.config/rclone/rclone.conf";
    };
    Service = {
      Type = "oneshot";
      UMask = "0077";
      ExecStart = lib.getExe (
        pkgs.writeShellApplication {
          name = "rime-drive-sync";
          runtimeInputs = [ pkgs.rclone ];
          text = ''
            snapshots="$HOME/.local/share/rime-sync"
            remote="rime-drive:RimeSync"
            own="${osConfig.networking.hostName}"
            other="${if osConfig.networking.hostName == "homePC" then "linglong" else "homePC"}"

            rclone mkdir "$remote"
            if [[ -d "$snapshots/$own" ]]; then
              rclone copy "$snapshots/$own" "$remote/$own" --include '/rime_ice.userdb.txt' --include '/jyut6ping3.userdb.txt' --min-age 1m --checksum
            fi
            rclone copy "$remote" "$snapshots" --include "/$other/rime_ice.userdb.txt" --include "/$other/jyut6ping3.userdb.txt" --checksum
          '';
        }
      );
    };
  };
  systemd.user.timers.rime-drive-sync = {
    Unit.Description = "Periodically transfer Rime dictionary snapshots";
    Timer = {
      OnCalendar = "hourly";
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };

  programs.git = {
    enable = true;
    signing.format = "openpgp";
    settings = {
      user.name = "Yu Sun";
      user.email = "ysun@sctmes.com";
    };
  };

  # OpenSSH rejects Nix-store-backed symlinked user config on this tmpfs/persist
  # layout, so write a real 0600 file instead of using programs.ssh.
  home.activation.sshConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        mkdir -p "$HOME/.ssh"
        chmod 700 "$HOME/.ssh"
        rm -f "$HOME/.ssh/config"
        install -m 600 /dev/stdin "$HOME/.ssh/config" <<'EOF'
    Host 116 bigdick 192.168.0.116
      IdentitiesOnly yes
      User ysun
      HostName 192.168.0.116
      IdentityFile ~/.ssh/id_ed25519_sctmes_ops
      UpdateHostKeys no

    Host 116-public 8.sctmes.com
      IdentitiesOnly yes
      User ysun
      HostName 8.sctmes.com
      Port 20222
      IdentityFile ~/.ssh/id_ed25519_sctmes_ops
      UpdateHostKeys no
    EOF
  '';

  home.file.".ssh/id_ed25519_sctmes_ops.pub".text =
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGtt7b+dw26OWbwowudCyFf+HwR6Phh/8pUA0DnA26tV ysun@sctmes-ops\n";

  services.ssh-agent.enable = true;
}
