{ pkgs, ... }:
let
  engine = pkgs.stdenvNoCC.mkDerivation {
    pname = "llama-cpp-macos";
    version = "b10964"; # Stable v0.4.1's fixed native release.
    src = pkgs.fetchurl {
      url = "https://github.com/ggml-org/llama.cpp/releases/download/b10964/llama-b10964-bin-macos-arm64.tar.gz";
      sha256 = "033c845c1df9bf945ff37bb193238b40910b2244be3e1e637b2ceb5878f1a6f5";
    };
    dontUnpack = true;
    dontFixup = true; # Preserve the official bundle's relative dylib paths.
    installPhase = ''
      mkdir -p $out
      tar -xzf $src -C $out --strip-components=1
    '';
    meta.platforms = [ "aarch64-darwin" ];
  };
  model = pkgs.fetchurl {
    name = "Qwen3.8-27B-GSQ-RCO-IQ3_XXS.gguf";
    url = "https://modelscope.cn/models/ISTA-DASLab/Qwen3.8-27B-GSQ-RCO-GGUF/resolve/e63afeedeea517a8af4949b84fe77ac22499b452/Qwen3.8-27B-GSQ-RCO-IQ3_XXS.gguf";
    sha256 = "fdfcb6a29b11188956dfbfd904223588a6c1b77eb250c3e8a36e1bd269df91f7";
  };
in
{
  launchd.daemons.local-llm = {
    serviceConfig = {
      ProgramArguments = [
        "${engine}/llama-server"
        "--model"
        "${model}"
        "--alias"
        "local-llm"
        "--host"
        "127.0.0.1"
        "--port"
        "8080"
        "--api-key-file"
        "/var/lib/local-llm/api-key"
        "--ctx-size"
        "16384"
        "--parallel"
        "1"
        "--n-gpu-layers"
        "99"
        "--flash-attn"
        "on"
        "--cache-type-k"
        "q8_0"
        "--cache-type-v"
        "q8_0"
        "--cache-ram"
        "512"
        "--jinja"
        "--reasoning"
        "on"
        "--reasoning-effort"
        "xhigh"
        "--temp"
        "1.0"
        "--top-p"
        "0.95"
        "--top-k"
        "20"
        "--min-p"
        "0.0"
      ];
      UserName = "ysun";
      RunAtLoad = true;
      KeepAlive = true;
      ThrottleInterval = 30;
      StandardOutPath = "/Users/ysun/Library/Logs/local-llm.log";
      StandardErrorPath = "/Users/ysun/Library/Logs/local-llm-error.log";
    };
  };
}
