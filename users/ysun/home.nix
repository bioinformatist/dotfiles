{
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    ./workstation-common.nix
    ../../home/programs/gaming.nix
    inputs.steam-config-nix.homeModules.default
    ./battlenet.nix
  ];

  # Manual controller only; do not enable the system service.
  home.packages = [ pkgs.rustdesk-flutter ];

  dotfiles.hyprland.noHardwareCursors = true;
}
