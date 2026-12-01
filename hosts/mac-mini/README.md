# Mac mini

This is the recovered reference configuration, not a new deployment.
Review the generated system and verify the service on the Mac before switching
generations. The host uses nix-darwin and Home Manager. To keep SSH and
debugging available on AC power, the computer idle-sleep timer is disabled;
the display still sleeps after ten minutes. This does not override manual
sleep or power loss.

## Local LLM API

`llm.nix` declares the native macOS service, including the engine and model
downloads with fixed hashes. It uses llama.cpp b10964 (the native release
selected by stable v0.4.1, source commit
`b29c606e28a01b1bc8c1351026a0fa6e616bf6c4`) and
`ISTA-DASLab/Qwen3.8-27B-GSQ-RCO-GGUF`'s IQ3_XXS artifact.

The model's Hugging Face revision is
`d562806dbafae37109975e970aae91b43e73b440`. Its ModelScope file revision is
`e63afeedeea517a8af4949b84fe77ac22499b452`. The pinned weight SHA-256 is
`fdfcb6a29b11188956dfbfd904223588a6c1b77eb250c3e8a36e1bd269df91f7`.
Nix verifies the downloaded bytes. The engine is an official binary deployment;
this configuration does not rebuild its source.

The API listens on Mac loopback port 8080, with model name `local-llm`, one
execution slot, 16K context and a 512 MiB history cache cap. Requests share the model; the service does not
load a second model for concurrent clients. System sleep is disabled and display
sleep remains enabled. Thinking is enabled with the model's xhigh effort. The
server reads its API key from `/var/lib/local-llm/api-key`. This runtime file is
provisioned outside Nix and is not stored in Git, the Nix store, launchd plist,
or process arguments. It must be readable by `ysun`; use mode `0400`.

Provision or replace the key from a trusted local file, then rebuild or restart
the service:

```nushell
sudo install -d -m 0755 -o root -g wheel /var/lib/local-llm
sudo install -m 0400 -o ysun -g staff /path/to/api-key /var/lib/local-llm/api-key
```

From another machine, keep an SSH forward open (replace `MAC_HOST` with the
Mac's SSH host):

```nushell
ssh -N -L 18080:127.0.0.1:8080 ysun@MAC_HOST
curl -H $"Authorization: Bearer ($env.LOCAL_LLM_API_KEY)" \
  http://127.0.0.1:18080/v1/models
```

Use `http://127.0.0.1:18080/v1` as the client's base URL and `local-llm` as its
model. Store the same value as a Cloudflare Worker Secret rather than deploying
an Age identity to the Worker. The API remains bound to loopback; a future
public endpoint must terminate HTTPS in front of it because an API key alone
does not encrypt requests. Logs are in `~/Library/Logs/local-llm*.log` on the
Mac.

For a Wrangler-managed Worker, create the binding from the Worker project:

```nushell
wrangler secret put LOCAL_LLM_API_KEY
```

Activate the repository's Darwin configuration with:

```nushell
nix build path:.#darwinConfigurations.macMini.system --no-update-lock-file
sudo darwin-rebuild switch --flake path:.#macMini
```

Deployment acceptance consists of service startup, Metal offload, and basic API
requests. Business quality is assessed in the eventual skill/tool workflow;
the stopped comparative experiment matrix is not a deployment prerequisite.
The prior research and selection history is in
[issue #178](https://github.com/bioinformatist/dotfiles/issues/178).
