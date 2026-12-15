## macOS (nix-darwin)

The Mac mini (`Seungyeopui-Macmini`, `aarch64-darwin`) uses the same flake through
nix-darwin and home-manager. Its inputs (`nixpkgs-darwin`, `nix-darwin`,
`home-manager`, `fenix`) are separate from the NixOS `nixpkgs` pin.

| Location | Owns |
| --- | --- |
| `darwin/configuration.nix` | System packages, fonts, Homebrew casks (Karabiner-Elements, BetterDisplay) |
| `darwin/modules/defaults.nix` | macOS preferences: key repeat, text correction, save panels, menu bar clock, screenshots |
| `darwin/home.nix` | User packages (Rust via fenix, kitty, helix, gh), zsh aliases, starship, config links |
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

### Everyday commands

| Alias | Command |
| --- | --- |
| `nrs` | `sudo darwin-rebuild switch --flake ~/dev/dotfiles` |
| `nrt` | `darwin-rebuild build --flake ~/dev/dotfiles` (build only, no activation) |
| `dots` | `cd ~/dev/dotfiles` |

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
