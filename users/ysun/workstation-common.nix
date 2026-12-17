{
  inputs,
  config,
  osConfig,
  pkgs,
  lib,
  ...
}:
let
  nur = import inputs.nur {
    inherit pkgs;
    nurpkgs = pkgs;
  };
in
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
    inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.chatgpt
    # Keep the office suite user-scoped on our two workstations. Match the
    # NixOS module's font integration without installing it system-wide.
    (pkgs.onlyoffice-desktopeditors.override { extraFontPackages = osConfig.fonts.packages; })
    pkgs.signal-desktop
    # Manual outgoing controller. Do not register the vendor daemon as a service.
    nur.repos.so1ve.sunloginclient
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

  xdg.dataFile = {
    "fcitx5/rime/default.custom.yaml".text = ''
      patch:
        schema_list:
          - schema: luna_pinyin    # Mandarin Pinyin (Simplified)
          - schema: jyut6ping3     # Cantonese Jyutping (Traditional)
        menu:
          page_size: 9
        ascii_composer:
          switch_key:
            Shift_L: commit_code
            Shift_R: noop
    '';

    "fcitx5/rime/luna_pinyin.custom.yaml".text = ''
      patch:
        switches:
          - name: ascii_mode
            reset: 0
          - name: full_shape
            reset: 0
          - name: simplification
            reset: 1
          - name: ascii_punct
            reset: 0
    '';

    "fcitx5/rime/jyut6ping3.custom.yaml".text = ''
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
  };

  home.activation.rimeInstallation = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    RIME_DIR="$HOME/.local/share/fcitx5/rime"
    if [ ! -f "$RIME_DIR/installation.yaml" ]; then
      mkdir -p "$RIME_DIR"
      printf '%s\n' 'installation_id: "nixos-ysun"' 'sync_dir: "/home/ysun/github.com/bioinformatist/dotfiles/rime-sync"' > "$RIME_DIR/installation.yaml"
    fi
  '';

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
