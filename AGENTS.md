# NixOS Dotfiles

## Critical Non-Obvious Behaviors

### Rime Input Method Data (`rime-sync/nixos-ysun/`)

These files are auto-generated and may change while the user is typing. Treat
Rime changes as local user data, not as a maintenance signal.

- Never create or push a Rime-only commit merely to unblock remote maintenance,
  `maint-switch`, rebases, pulls, or final status checks.
- If a user-requested non-Rime change is already being committed from the same
  worktree and pre-existing Rime dirtiness would otherwise block that commit,
  include the Rime files once as-is without mentioning them in the commit
  message.
- For remote machines, do not advance `main` with that host's Rime-only state.
  Use a clean checkout/worktree, a temporary stash, or stop and ask before
  publishing Rime-only data.
- Do not chase new Rime-only changes created during rebuilds, remote switches,
  or final status checks.

### Upstream / Downstream Boundary

This repo is the reusable upstream base for personal machines and downstream
consumers such as `/home/ysun/github.com/sctmes/dotfiles`. Preserve that
abstraction when changing shared modules, profiles, or flake outputs.

- Expose reusable behavior through stable flake outputs such as
  `nixosModules`, `homeManagerModules`, `profiles`, `overlays`, and `packages`.
- Do not make downstream repos import internal paths from this repo.
- Keep shared profiles user-agnostic: do not hardcode `ysun`, company users,
  company hosts, secrets, LAN addresses, or business services.
- Keep GUI, desktop, input-method, audio, and personal Home Manager behavior in
  personal host modules unless it is intentionally exported as a reusable module.
- Keep company-specific host assembly, `116` disk layout, `/data1`, `jarvis*`,
  Docker service definitions, and company secrets in `sctmes/dotfiles`.
- The `ai-serving` profile must remain host GPU/container support only:
  NVIDIA driver/runtime and Docker GPU plumbing are acceptable; CUDA userspace,
  model runtimes, vLLM, PyTorch, Whisper, SearXNG, and model-service containers
  belong downstream.
- Before editing exported profiles, consider whether the change would surprise a
  downstream consumer. If it would, put the behavior behind a separate exported
  module or leave it in the concrete host.

## Key Constraints

For Mac mini environment, inference, service deployment, or power policy,
read `hosts/mac-mini/AGENTS.md`.

### Personal Workstation Lock Screen

For `homePC` and `linglong`, retain hyprlock. Do not replace it with Noctalia's
built-in lock screen or add idle auto-lock or lock-before-suspend integration
unless the user explicitly requests it. Preserve existing protections during
maintenance.

### Package Sources

- Prefer stable releases that meet the required behavior. When refreshing the
  package set, inventory explicit applications, services, and key desktop
  components; leave transitive dependencies to the package set.
- Compare the main nixpkgs with maintained community and upstream sources.
  Use an independent source when it offers a concrete version, maintenance,
  or cache benefit; otherwise use the main nixpkgs. Preserve an upstream lock
  graph when changing it would lose the intended substitutes.
- If the newest release is uncached, prefer a newer cached release that meets
  the need. Required features or fixes can justify compilation. Cache metadata
  alone does not prove the full closure builds or runs on a host.

### Lightweight CI

- Keep routine CI to configuration evaluation and the existing small checks.
  Full system builds and activation belong to explicit host maintenance.
- Use Nix's native cache priorities and allow normal compilation when no
  substitute is available. See `docs/maintenance.md` for the on-demand workflow
  and first-adoption daemon trust boundary.
- Before adding CI work, identify the decision it supports and check its
  evaluation/build/request cost. Broader diagnostics need a concrete task requirement.

### Repository Workflow

- For user-authorized changes, open a PR, follow the existing required checks,
  and merge automatically once they pass; no extra user click-through review is
  needed. Preserve main protection and required checks, and report enforced
  approval or permission blockers instead of bypassing them. See the CI section
  in `docs/maintenance.md`.
- The repo's shell workflow is Nushell-first. Prefer Nushell syntax when writing or updating repo commands and examples.
- When executing Nushell snippets through Codex tools, do not rely on the tool's shell selection alone. Invoke Nushell explicitly as `nu -c '...'`, otherwise the command may still be interpreted by `/bin/sh`.
- Leave Maintenance Gate evaluation and its existing small builds to CI. For an explicitly requested local full flake check, use `env NIXPKGS_ALLOW_UNFREE=1 nix flake check --impure --allow-import-from-derivation`; a plain check failing on `mudfish` is an unfree-policy failure, not a code regression.
- Proxy boundary is a hard contract: `dotfiles.nixNetwork.proxy` may only feed `nix-daemon` and `/etc/dotfiles/nix-network.json` for `maint-*`; build/fetch before `sudo`, activate with `nixos-rebuild --no-reexec ... --store-path`, and never reintroduce `networking.proxy.default`, desktop/session proxy exports, or `sudo --preserve-env` proxy tunneling.
- Renovate is disabled. Update selected flake inputs on demand; see `docs/maintenance.md`.
- Changes to `renovate.json` require manual review.
- Diagnose network failures by fetch path: Nix substituters, GitHub release/direct fetches, npm registry or node-gyp, Cargo registries, and runtime proxies are separate paths and should not be collapsed into one generic proxy fix.
- Secrets must go through sops-nix. See `docs/secret-management.md`.
- Repo-local skills live at `.agents/skills`. Externally vendored skills are synced with `nix run .#sync-vendored-skills` and checked by `.#checks.x86_64-linux.repo-local-skills`.
- When changing Codex skill integration, review all three surfaces: upstream source, generated repo-local files under `.agents/skills`, and Home Manager installed skill sources from `home.programs.codex`. `quick_validate.py` only checks skill shape; it does not prove Codex semantics are adapted. Grep for stale host-agent wording such as `/codebase-design`, `/grilling`, `/domain-modeling`, `/improve-codebase-architecture`, `Agent tool`, `subagent_type`, and automatic GUI-open instructions.
- The repo currently exposes `homePC` and `linglong` as maintained host configurations.
- CI configuration checks, full system builds, and user verification after rebuild are separate acceptance steps.
- System rebuild command:
  ```nushell
  maint-switch
  ```

## Documentation

Detailed guides live in `docs/`. Reference them instead of duplicating:

- Installation / deployment
- Daily usage / keybindings
- Secret management
- Recovery procedures
