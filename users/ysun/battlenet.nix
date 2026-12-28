{
  config,
  lib,
  pkgs,
  ...
}:
let
  download = pkgs.fetchurl {
    url = "https://downloader.battlenet.com.cn/download/installer/win/1.0.69/Battle.net-Setup-CN.exe";
    hash = "sha256-NqclI2BLARw4J+dnC1kNs5zWMWdYa66D1yS0l5EiBCM=";
  };
  # The module accepts a package or executable path, not a top-level store file.
  installer =
    pkgs.runCommand "battlenet-cn-installer" { meta.mainProgram = "Battle.net-Setup-CN.exe"; }
      ''
        install -Dm755 ${download} "$out/bin/Battle.net-Setup-CN.exe"
      '';
  installerPath = lib.getExe installer;
in
{
  programs.steam.config = {
    enable = true;
    nonSteamApps.BattleNet = {
      # Adopt the existing homePC shortcut and its Proton prefix.
      id = 3155648754;
      target = installer;
      startIn = config.home.homeDirectory;
      # NixOS already supplies GE-Proton through extraCompatPackages.
      compatTool = "GE-Proton";
      allowOverlay = false;
      # Retain the verified runtime-level suppression and GameMode ordering.
      rawLaunchOptions = "LD_PRELOAD= DISABLE_VK_LAYER_VALVE_steam_overlay_1=1 VK_LOADER_LAYERS_DISABLE='*steam_overlay*' gamemoderun %command%";
      preHook = ''
        : "''${STEAM_COMPAT_DATA_PATH:?Steam did not supply a Proton prefix}"
        launcher="$STEAM_COMPAT_DATA_PATH/pfx/drive_c/Program Files (x86)/Battle.net/Battle.net Launcher.exe"
        client="$STEAM_COMPAT_DATA_PATH/pfx/drive_c/Program Files (x86)/Battle.net/Battle.net.exe"
        if [[ -f "$launcher" && -f "$client" ]]; then
          count=0
          for i in "''${!game_command[@]}"; do
            if [[ "''${game_command[i]}" == ${lib.escapeShellArg installerPath} ]]; then
              game_command[i]="$client"
              count=$((count + 1))
            fi
          done
          if [[ "$count" != 1 ]]; then
            echo "Battle.net: unexpected Steam launch command" >&2
            exit 1
          fi
        fi
      '';
    };
  };
}
