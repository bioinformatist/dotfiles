# Linglong keyboard PC host configuration.

{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ./disko-config.nix
    ../common/personal-workstation.nix
    (import ../../profiles/workstation.nix { inherit inputs; })
    ../../nixos/china-network.nix
    ../../nixos/proxy.nix
    ../../nixos/amd-mobile.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "linglong";
  networking.networkmanager.enable = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings.General.Experimental = true;
  };
  services.hardware.bolt.enable = true;
  services.colord.enable = true;
  services.power-profiles-daemon.package = pkgs.power-profiles-daemon.overrideAttrs (old: {
    pname = "${old.pname}-linglong";
    nativeBuildInputs = map (
      input:
      if lib.hasPrefix "python" input.name && lib.hasSuffix "-env" input.name then
        input.overrideAttrs (_: {
          name = "${old.pname}-linglong-${old.version}-build-python";
        })
      else
        input
    ) old.nativeBuildInputs;
    patches = (old.patches or [ ]) ++ [
      ./patches/power-profiles-daemon-ignore-unsupported-boost.patch
    ];
  });

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    # Make the GameMode client libraries visible inside Steam's runtime.
    extraPackages = with pkgs; [ gamemode ];
    extraCompatPackages = with pkgs; [ proton-ge-bin ];
  };
  programs.gamemode.enable = true;

  sops.defaultSopsFile = ../../secrets/secrets.yaml;
  sops.defaultSopsFormat = "yaml";
  sops.age.keyFile = "/persist/var/lib/sops-nix/key.txt";
  sops.secrets."ysun-password" = {
    neededForUsers = true;
  };
  sops.secrets."github-ssh-key-vm-test" = {
    owner = "ysun";
    path = "/home/ysun/.ssh/id_ed25519";
  };
  sops.secrets."sctmes-ops-ssh-key" = {
    owner = "ysun";
    path = "/home/ysun/.ssh/id_ed25519_sctmes_ops";
  };
  sops.secrets."be10000-ssh-key" = {
    owner = "ysun";
    mode = "0600";
    path = "/home/ysun/.ssh/be10000_rsa";
  };
  sops.secrets."github-mcp-token" = {
    owner = "ysun";
  };
  sops.secrets."context7-api-key" = {
    owner = "ysun";
    mode = "0400";
  };

  systemd.tmpfiles.rules = [
    "d /home/ysun/.ssh        0700 ysun users -"
    "d /home/ysun/.local/bin  0755 ysun users -"
  ];

  home-manager.backupFileExtension = "backup";
  home-manager.users.ysun.dotfiles.codex.githubTokenFile =
    config.sops.secrets."github-mcp-token".path;
  home-manager.users.ysun.dotfiles.codex.context7ApiKeyFile =
    config.sops.secrets."context7-api-key".path;

  fileSystems."/persist".neededForBoot = true;

  environment.persistence."/persist" = {
    hideMounts = true;
    directories = [
      "/var/log"
      "/var/lib/alsa"
      "/var/lib/boltd"
      "/var/lib/bluetooth"
      "/var/lib/nixos"
      "/var/lib/systemd/coredump"
      "/var/lib/NetworkManager"
      "/etc/NetworkManager/system-connections"
      "/var/lib/sops-nix"
      "/var/lib/upower"
      {
        directory = "/var/lib/colord";
        user = "colord";
        group = "colord";
        mode = "u=rwx,g=rx,o=";
      }
    ];
    files = [
      "/etc/machine-id"
      "/etc/ssh/ssh_host_ed25519_key"
      "/etc/ssh/ssh_host_ed25519_key.pub"
      "/etc/ssh/ssh_host_rsa_key"
      "/etc/ssh/ssh_host_rsa_key.pub"
    ];
    users.ysun = {
      directories = [
        "github.com"
        ".config/nix"
        ".config/sops"
        ".config/nushell"
        ".config/gh"
        ".config/google-chrome"
        ".config/Codex" # Codex Desktop settings, window state, and logs
        {
          directory = ".config/Signal";
          mode = "0700";
        }
        ".codex"
        ".local/share/io.github.clash-verge-rev.clash-verge-rev"
        ".config/ibus" # Rime data
        ".local/share/ibus-typing-booster"
        ".config/rclone"
        ".local/share/rime-sync"
        ".config/dconf"
        ".local/share/fcitx5"
        ".local/share/TelegramDesktop"
        ".local/share/Steam"
        ".xwechat"
        "xwechat_files"
        "Downloads"
        "Documents"
        ".local/state/noctalia"
        ".cache/noctalia/calendar"
        ".cache/fontconfig"
        ".cache/codex-runtimes" # Codex Desktop managed runtimes patched for NixOS
      ];
      files = [
        ".ssh/known_hosts"
        ".config/hypr/monitors.lua"
        ".config/hypr/monitors.conf" # Retain the old layout for rollback
      ];
    };
  };
}
