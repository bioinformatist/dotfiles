# Stable overlay outputs for personal hosts and downstream consumers.
{ inputs, ... }:
{
  additions = final: _prev: import ../pkgs final.pkgs;

  modifications =
    final: prev:
    let
      chromeSecurityVersion = "158.0.8127.107";
    in
    prev.lib.optionalAttrs (prev.stdenv.hostPlatform.system == "x86_64-linux") {
      # Remove when the locked nixpkgs supplies this security version or newer.
      google-chrome =
        if prev.lib.versionOlder prev.google-chrome.version chromeSecurityVersion then
          prev.google-chrome.overrideAttrs (_: {
            version = chromeSecurityVersion;
            src = final.fetchurl {
              url = "https://dl.google.com/linux/chrome/deb/pool/main/g/google-chrome-stable/google-chrome-stable_${chromeSecurityVersion}-1_amd64.deb";
              hash = "sha256-+tgkZAzyLDDQEHlS5PpyXaMH4knjQB/85nEG6SKdbHg=";
            };
          })
        else
          prev.google-chrome;
    };
}
