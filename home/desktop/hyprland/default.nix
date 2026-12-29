{
  config,
  osConfig ? null,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.dotfiles.hyprland;
  useIbus = osConfig != null && (osConfig.i18n.inputMethod.type or null) == "ibus";
  toggle = if useIbus then "${osConfig.i18n.inputMethod.package}/bin/ibus" else "fcitx5-remote";
  # Temporary tested pin until https://github.com/icyleaf/hypr-input-switcher/pull/11 lands.
  # Switch to the upstream revision containing contrib/ibus once merged.
  ibusMemory = pkgs.fetchFromGitHub {
    owner = "bioinformatist";
    repo = "hypr-input-switcher";
    rev = "7a41d06b25e5cafbb532c8236c998c6452d2c254";
    hash = "sha256-3yQpt6g5gHHgXWQY7HSXXksNnxISboJsQZI84W/cXqw=";
  };
  reconcile = pkgs.writeShellScript "ibus-memory-reconcile" ''
    export PATH=${
      lib.makeBinPath [
        osConfig.i18n.inputMethod.package
        config.wayland.windowManager.hyprland.package
        pkgs.util-linux
        pkgs.coreutils
      ]
    }:$PATH
    exec ${ibusMemory}/contrib/ibus/reconcile.sh
  '';
in
{
  options.dotfiles.hyprland = {
    noHardwareCursors = lib.mkEnableOption "software-rendered Hyprland cursors";
    rightAltCompose = lib.mkEnableOption "Right Alt as the XKB Compose key";
  };

  config = {
    # XWayland clients launched from the graphical session need IBus XIM.
    xdg.configFile."uwsm/env.d/ibus".text = lib.mkIf useIbus ''
      export XMODIFIERS=@im=ibus
    '';

    # nwg-displays needs a writable layout; never replace an existing one.
    home.activation.ensureMonitorsLua = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      hypr_dir="''${XDG_CONFIG_HOME:-$HOME/.config}/hypr"
      mkdir -p "$hypr_dir"
      if [ ! -e "$hypr_dir/monitors.lua" ]; then
        touch "$hypr_dir/monitors.lua"
      fi
    '';

    wayland.windowManager.hyprland = {
      systemd.enable = false;
      enable = true;
      configType = "lua";
      extraConfig =
        builtins.readFile ./hyprland.lua
        + (
          if useIbus then
            ''
              hl.on("hyprland.start", function()
                  hl.exec_cmd("${toggle} start --type wayland")
              end)
              dofile("${ibusMemory}/contrib/ibus/memory.lua")({
                  reconcile = "${reconcile}",
                  engines = { "xkb:us::eng", "rime", "typing-booster" },
              })
            ''
          else
            ''
              hl.bind("CTRL + space", hl.dsp.exec_cmd("fcitx5-remote -t"), { dont_inhibit = true })
            ''
        )
        + ''

          hl.on("hyprland.start", function()
              hl.exec_cmd("${lib.getExe config.programs.noctalia.package}")
          end)
        ''
        + lib.optionalString cfg.rightAltCompose ''

          hl.config({ input = { kb_options = "compose:ralt" } })
        ''
        + lib.optionalString cfg.noHardwareCursors ''

          -- Avoid NVIDIA hardware cursor flicker from DRM page-flip timing races.
          hl.config({ cursor = { no_hardware_cursors = true } })
        '';
    };
  };
}
