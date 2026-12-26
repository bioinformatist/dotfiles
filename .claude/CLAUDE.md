# NixOS Dotfiles

## Critical Non-Obvious Behaviors

### Personal Input Method Data

Never commit private Rime learning data. Follow the input-method data boundary in root `AGENTS.md`.

## Key Constraints

- Shell is Nushell — all commands must use Nushell syntax (not bash)
- Secrets must go through sops-nix (see `docs/secret-management.md`)
- Changes are verified manually by the user after rebuild
- System rebuild command:
  ```nushell
  maint-switch
  ```

## Documentation

Detailed guides in `docs/` — reference them instead of duplicating:
- Installation / deployment
- Daily usage / keybindings
- Secret management
- Recovery procedures
