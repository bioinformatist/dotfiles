{ lib, ... }:
{
  dotfiles.workstation.ibus.enable = true;
  dotfiles.workstation.clash.enable = lib.mkDefault true;
  networking.enableIPv6 = false;
  # NetworkManager can restore IPv6 on reconnect unless the kernel disables it.
  boot.kernelParams = [ "ipv6.disable=1" ];

  # Trust the personal server declaratively so ephemeral workstations can use
  # their sctmes-ops key before a mutable known_hosts entry has been created.
  programs.ssh.knownHosts."116-ed25519" = {
    hostNames = [
      "116"
      "bigdick"
      "192.168.0.116"
      "[8.sctmes.com]:20222"
    ];
    publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA0Mjbn/qCE7fB5tkAJO6+L5arETZ1QFw0JH3orqqB9g";
  };

  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (
        action.id == "org.freedesktop.NetworkManager.settings.modify.system" &&
        subject.isInGroup("wheel")
      ) {
        return polkit.Result.YES;
      }
    });

    polkit.addRule(function(action, subject) {
      if (
        subject.active &&
        subject.local &&
        subject.isInGroup("wheel") &&
        (
          action.id == "com.feralinteractive.GameMode.governor-helper" ||
          action.id == "com.feralinteractive.GameMode.procsys-helper"
        )
      ) {
        return polkit.Result.YES;
      }
    });
  '';
}
