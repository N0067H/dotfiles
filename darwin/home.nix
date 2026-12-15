{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  dotfiles = "${config.home.homeDirectory}/dev/dotfiles";
  # Link straight to the checkout, like setup.sh does on NixOS: edits apply without a rebuild.
  link = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";

  fenix = inputs.fenix.packages.${pkgs.stdenv.hostPlatform.system};

  # helix has no per-OS config: add the macOS debugger to the shared languages.toml.
  # lldb-dap ships with Apple's developer tools and is not on PATH.
  toml = pkgs.formats.toml { };
  sharedLanguages = builtins.fromTOML (builtins.readFile ../helix/languages.toml);
  macDebugger = {
    name = "lldb-dap";
    transport = "stdio";
    command = "/usr/bin/xcrun";
    args = [ "lldb-dap" ];
    templates = [
      {
        name = "binary";
        request = "launch";
        completion = [
          {
            name = "binary";
            completion = "filename";
          }
        ];
        args = {
          console = "internalConsole";
          program = "{0}";
        };
      }
      {
        name = "attach";
        request = "attach";
        completion = [ "pid" ];
        args = {
          console = "internalConsole";
          pid = "{0}";
        };
      }
    ];
  };
  helixLanguages = sharedLanguages // {
    language = map (
      language: if language.name == "rust" then language // { debugger = macDebugger; } else language
    ) sharedLanguages.language;
  };
in
{
  home.stateVersion = "25.11";

  home.packages = with pkgs; [
    # Rust
    fenix.stable.completeToolchain
    cargo-edit
    cargo-watch
    cargo-expand
    cargo-audit
    cargo-deny
    cargo-outdated

    # Agent skills scripts need Python 3.11+ (macOS ships 3.9)
    python3

    # Terminal / editor / CLI
    kitty
    helix
    gh
  ];

  home.sessionVariables.EDITOR = "hx";

  programs.zsh = {
    enable = true;
    shellAliases = {
      # macOS counterparts of the NixOS nrs / nrt aliases
      nrs = "sudo darwin-rebuild switch --flake ${dotfiles}";
      nrt = "darwin-rebuild build --flake ${dotfiles}";
      dots = "cd ${dotfiles}";
    };
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
  };

  # Shared with NixOS. kitty.conf includes kitty/macos.conf on macOS.
  xdg.configFile = {
    "starship.toml".source = link "starship/starship.toml";
    "kitty".source = link "kitty";
    "helix/config.toml".source = link "helix/config.toml";
    "helix/themes/ayu_mirage_bright.toml".source = link "helix/themes/ayu_mirage_bright.toml";
    "helix/languages.toml".source = toml.generate "languages.toml" helixLanguages;
    "karabiner".source = link "karabiner";
  };

  assertions = [
    {
      assertion = lib.any (language: language.name == "rust") sharedLanguages.language;
      message = "helix/languages.toml must define the rust language";
    }
  ];
}
