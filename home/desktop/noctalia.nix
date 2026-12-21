{ inputs }:

{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.dotfiles.noctalia;
in
{
  options.dotfiles.noctalia = {
    d2r.enable = lib.mkEnableOption "D2R Terror Zones";

    weatherLocation = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = ''
        Fixed weather location for Noctalia. Set to null to disable configured
        weather and leave location unset.
      '';
    };

    weatherRefreshMinutes = lib.mkOption {
      type = lib.types.ints.between 5 240;
      default = 30;
      description = ''
        Weather refresh interval in minutes. Noctalia accepts values from 5 to
        240 minutes in increments of 5.
      '';
    };
  };

  config.assertions = [
    {
      assertion = lib.mod cfg.weatherRefreshMinutes 5 == 0;
      message = "dotfiles.noctalia.weatherRefreshMinutes must be divisible by 5";
    }
  ];

  config.programs.noctalia = {
    enable = true;
    systemd.enable = false;
    package = pkgs.noctalia;
    checkConfig = true;

    settings = lib.mkMerge [
      {
        shell = {
          font_family = "JetBrainsMono Nerd Font";
          telemetry_enabled = false;
          setup_wizard_enabled = false;
          external_ip_enabled = false;
          polkit_agent = true;
          clipboard_enabled = false;
          screen_time_enabled = false;
          launch_apps_as_systemd_services = false;
          launch_apps_custom_command = "uwsm-app -- $CMD";

          shadow = {
            direction = "center";
            alpha = 0.8;
          };

          panel = {
            transparency_mode = "solid";
            borders = true;
            shadow = true;
            control_center_placement = "attached";
            session_placement = "attached";
          };

          session.power = {
            shutdown = "${lib.getExe pkgs.hyprshutdown} -p 'systemctl poweroff'";
            reboot = "${lib.getExe pkgs.hyprshutdown} -p 'systemctl reboot'";
          };

          session.actions = [
            {
              action = "logout";
              command = "uwsm stop";
              variant = "default";
            }
            {
              action = "reboot";
              variant = "primary";
            }
            {
              action = "shutdown";
              variant = "destructive";
            }
          ];
        };

        theme = {
          mode = "auto";
          source = "custom";
          custom_palette = "dotfiles";
          pure_black_dark = false;
          templates = {
            enable_builtin_templates = false;
            enable_community_templates = false;
          };
        };

        bar.main = {
          layer = "auto";
          position = "top";
          thickness = 42;
          background_opacity = 1.0;
          radius = 8;
          margin_ends = 8;
          margin_edge = 6;
          padding = 10;
          widget_spacing = 5;
          shadow = true;
          border = "primary";
          border_width = 1.0;
          font_weight = 700;
          start = [ "workspaces" ];
          center = [
            "clock"
            "weather"
          ];
          end = [
            "cpu"
            "mem"
            "gpu"
            "tray"
            "notifications"
            "network"
            "bluetooth"
            "volume"
            "battery"
            "control-center"
            "session"
          ];
        };

        widget = {
          workspaces = {
            hide_when_empty = false;
            labels_only_when_occupied = false;
            focused_color = "primary";
            occupied_color = "secondary";
            empty_color = "secondary";
          };

          cpu = {
            type = "sysmon";
            stat = "cpu_usage";
            visualization = "none";
            show_value = true;
            scale = 0.85;
            capsule = true;
            capsule_fill = "surface_container";
            capsule_foreground = "on_surface";
            capsule_padding = 5;
            capsule_radius = 6.0;
          };

          mem = {
            type = "sysmon";
            stat = "ram_pct";
            visualization = "none";
            show_value = true;
            scale = 0.85;
            capsule = true;
            capsule_fill = "surface_container";
            capsule_foreground = "on_surface";
            capsule_padding = 5;
            capsule_radius = 6.0;
          };

          gpu = {
            type = "sysmon";
            stat = "gpu_usage";
            visualization = "none";
            show_value = true;
            scale = 0.85;
            capsule = true;
            capsule_fill = "surface_container";
            capsule_foreground = "on_surface";
            capsule_padding = 5;
            capsule_radius = 6.0;
          };

          network.show_label = false;
          bluetooth.show_label = false;
          volume.show_label = false;
          weather.show_condition = false;
        };

        system.monitor = {
          enabled = true;
          gpu_poll_seconds = 2.0;
        };

        weather = {
          enabled = cfg.weatherLocation != null;
          refresh_minutes = cfg.weatherRefreshMinutes;
          unit = "celsius";
        };

        location = {
          auto_locate = false;
        }
        // lib.optionalAttrs (cfg.weatherLocation != null) {
          address = cfg.weatherLocation;
        };

        audio.enable_overdrive = false;
        notification = {
          enable_daemon = true;
          layer = "top";
        };
        wallpaper = {
          enabled = lib.mkDefault true;
          automation.enabled = lib.mkDefault false;
          fill_color = lib.mkDefault "surface";
        };
        dock.enabled = false;
        desktop_widgets.enabled = false;
        lockscreen.enabled = false;
        lockscreen_widgets.enabled = false;
      }
      (lib.mkIf cfg.d2r.enable {
        plugins = {
          source = [
            {
              name = "official";
              kind = "git";
              location = "https://github.com/noctalia-dev/official-plugins";
              enabled = true;
            }
            {
              name = "community";
              kind = "git";
              location = "https://github.com/noctalia-dev/community-plugins";
              enabled = true;
            }
            {
              name = "noctalia-d2r";
              kind = "path";
              location = toString inputs.noctalia-d2r;
              enabled = true;
            }
          ];
          enabled = [ "bioinformatist/d2r-tz" ];
        };
        widget.d2r-tz.type = "bioinformatist/d2r-tz:tz";
        bar.main.center = lib.mkAfter [ "d2r-tz" ];
      })
    ];

    customPalettes.dotfiles.dark = {
      mPrimary = "#FFA31A";
      mOnPrimary = "#000000";
      mSecondary = "#21D4FD";
      mOnSecondary = "#000000";
      mTertiary = "#21D4FD";
      mOnTertiary = "#000000";
      mError = "#E5484D";
      mOnError = "#FFFFFF";
      mSurface = "#090909";
      mOnSurface = "#FFFFFF";
      mSurfaceVariant = "#161616";
      mOnSurfaceVariant = "#C7C7C7";
      mOutline = "#FFA31A";
      mHover = "#242424";
      mOnHover = "#FFFFFF";
      terminal = {
        foreground = "#FFFFFF";
        background = "#090909";
        cursor = "#FFA31A";
        cursorText = "#000000";
        selectionFg = "#000000";
        selectionBg = "#21D4FD";
        normal = {
          black = "#090909";
          red = "#E5484D";
          green = "#5FD75F";
          yellow = "#FFA31A";
          blue = "#4EA1FF";
          magenta = "#D75FD7";
          cyan = "#21D4FD";
          white = "#C7C7C7";
        };
        bright = {
          black = "#595959";
          red = "#FF6B70";
          green = "#87E887";
          yellow = "#FFC266";
          blue = "#78B7FF";
          magenta = "#E889E8";
          cyan = "#6BE4FF";
          white = "#FFFFFF";
        };
      };
    };
  };

}
