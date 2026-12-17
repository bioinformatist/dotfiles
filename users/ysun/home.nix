{
  pkgs,
  ...
}:
{
  imports = [
    ./workstation-common.nix
    ../../home/programs/gaming.nix
  ];

  # Manual controller only; do not enable the system service.
  home.packages = [ pkgs.rustdesk-flutter ];

  dotfiles.hyprland.noHardwareCursors = true;
}
