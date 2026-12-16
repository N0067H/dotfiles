## macOS (nix-darwin)

The Mac mini (`Seungyeopui-Macmini`, `aarch64-darwin`) uses the same flake through
nix-darwin and home-manager. Its inputs (`nixpkgs-darwin`, `nix-darwin`,
`home-manager`, `fenix`) are separate from the NixOS `nixpkgs` pin.

| Location | Owns |
| --- | --- |
| `darwin/configuration.nix` | System packages, fonts, Tailscale daemon, PostgreSQL 16, Homebrew casks (GUI only: Karabiner-Elements, BetterDisplay, Cloudflare WARP) |
| `darwin/modules/defaults.nix` | macOS preferences: key repeat, text correction, save panels, menu bar clock, screenshots |
| `darwin/home.nix` | User packages (Rust via fenix, Claude Code and Codex via llm-agents, kitty, helix, gh, Docker/colima, Kubernetes and infra CLIs), colima login agent, zsh, starship, config links |

CLI tools come from Nix; Homebrew is only for GUI apps that Nix cannot install
properly (system extensions, drivers).

### Containers, Kubernetes, PostgreSQL

macOS cannot run the Docker daemon directly, so `colima` starts a small Linux
VM at login and the `docker` CLI talks to it (log: `~/Library/Logs/colima.log`).
The `just k8s-*` recipes and `kubernetes/kind.yaml` work unchanged on top of it.

PostgreSQL 16 runs as a user launchd agent with its data in
`~/.local/share/postgresql/16`. nix-darwin does not support `ensureDatabases`,
so create the database once: `createdb -U postgres mydatabase`.
| `karabiner/karabiner.json` | HHKB key mappings (Karabiner-Elements writes to this file too) |
| `kitty/macos.conf` | macOS overrides for the shared `kitty.conf` (title bar, font size, opacity) |

App settings are linked straight to this checkout with `mkOutOfStoreSymlink`,
like `setup.sh` does on NixOS, so edits to `kitty/`, `helix/`, `starship/`, and
`karabiner/` apply without a rebuild. The helix `languages.toml` is the
exception: it is generated from the shared file plus the macOS `lldb-dap`
debugger (`xcrun lldb-dap`), so rebuild after changing it.

### First setup on a new Mac

```sh
git clone https://github.com/N0067H/dotfiles.git ~/dev/dotfiles
cd ~/dev/dotfiles
sudo nix run nix-darwin -- switch --flake .#Seungyeopui-Macmini
```

The switch also clones `N0067H/skills` into `~/dev/skills` and links the skills,
`~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, `~/.claude/settings.json`, and
Firefox `user.js` (open Firefox once first so a profile exists).

Not stored here, do these by hand once:

- Sign in: `gh auth login`, `tailscale up`, WARP, Claude Code, Codex.
- `sudo tailscale set --accept-dns=false` (WARP keeps DNS).
- Lock the screen immediately: `sysadminctl -screenLock immediate -password -`.
- `createdb -U postgres mydatabase`.
- Company DNS (`/etc/resolver/*`) and WARP split-tunnel IPs: keep them out of this public repo.
- Karabiner-Elements and BetterDisplay need their macOS permissions granted.

### Everyday commands

| Alias | Command |
| --- | --- |
| `nrs` | `sudo darwin-rebuild switch --flake ~/dev/dotfiles` |
| `nrt` | `darwin-rebuild build --flake ~/dev/dotfiles` (build only, no activation) |
| `dots` | `cd ~/dev/dotfiles` |
| `k` / `kctx` / `kns` | kubectl / kubectx / kubens |

To add a CLI tool, put its nixpkgs name in `home.packages` in `darwin/home.nix`
(find it with `nix search nixpkgs <name>`), then run `nrs`. A GUI app that Nix
cannot install goes in `homebrew.casks` in `darwin/configuration.nix`.

Update only the macOS inputs with
`nix flake update nixpkgs-darwin nix-darwin home-manager fenix`.

### HHKB (Karabiner)

The Win/Ctrl keys are swapped outside terminals so shortcuts feel like Windows.
With the DIP switches in HHKB mode (SW1/SW2 off) the ◇ keys send
`japanese_pc_nfer` / `japanese_pc_xfer`, which are mapped to the same role.

| Key | Action |
| --- | --- |
| Win+Space | Spotlight |
| Win+Q | Quit app (Ctrl+Q does nothing outside terminals) |
| Win+T | Open kitty |
| Alt+Tab | App switcher (Cmd+Tab) |
| Right Alt | Korean/English input |
| `` ` `` | Types `` ` `` instead of ₩ in Korean input |
