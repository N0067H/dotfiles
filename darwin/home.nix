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
  skills = "${config.home.homeDirectory}/dev/skills";
  link = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";

  llmAgents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};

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
    ) sharedLanguages.language
    ++ [
      {
        name = "zig";
        debugger = macDebugger;
      }
    ];
  };
  helixConfig = builtins.fromTOML (builtins.readFile ../helix/config.toml) // {
    theme = "graphite";
  };
in
{
  home.stateVersion = "25.11";

  home.packages = with pkgs; [
    # Rust
    rustup
    cargo-edit
    cargo-watch
    cargo-expand
    cargo-audit
    cargo-deny
    cargo-outdated

    # Zig
    zig
    zls

    # Utils
    cmake
    ninja
    sccache
    mosh
    ripgrep
    fd
    btop
    procps
    
    # Coding agents (same source as NixOS: llm-agents.nix)
    llmAgents.claude-code
    llmAgents.codex

    # Agent skills scripts need Python 3.11+ (macOS ships 3.9)
    python3
    uv
    ruff
    ty

    # Terminal / editor / CLI
    kitty
    helix
    glow
    just

    # Containers: Docker runs inside a colima VM on macOS (see launchd.agents.colima)
    docker-client
    colima

    # Kubernetes (same set as nixos/modules/kubernetes.nix)
    kubectl
    kubernetes-helm
    kind
    k9s
    kubectx # Includes kubens.
    kustomize
    skaffold
    stern
    kubeconform

    # Infra (from nixos/modules/packages.nix)
    awscli2
    teleport
    openbao
    headscale
    k6
    qemu
    protobuf

  ];

  # Start the Docker VM at login, like docker.enableOnBoot on NixOS.
  launchd.agents.screenshot-clipboard = {
    enable = true;
    config = {
      ProgramArguments = [
        "/bin/sh"
        "-c"
        ''
          latest=$(/bin/ls -t "$HOME"/Pictures/Screenshots/*.png 2>/dev/null | /usr/bin/head -1)
          [ -n "$latest" ] || exit 0
          /usr/bin/osascript -e "set the clipboard to (read (POSIX file \"$latest\") as «class PNGf»)"
        ''
      ];
      WatchPaths = [ "${config.home.homeDirectory}/Pictures/Screenshots" ];
    };
  };

  launchd.agents.colima = {
    enable = true;
    config = {
      ProgramArguments = [
        "${pkgs.colima}/bin/colima"
        "start"
      ];
      EnvironmentVariables.PATH = "${pkgs.docker-client}/bin:/usr/bin:/bin:/usr/sbin:/sbin";
      RunAtLoad = true;
      StandardOutPath = "${config.home.homeDirectory}/Library/Logs/colima.log";
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/colima.log";
    };
  };

  launchd.agents.discord = {
    enable = true;
    config = {
      ProgramArguments = [
        "/usr/bin/open"
        "-a"
        "Discord"
        "--args"
        "--disable-gpu"
      ];
      RunAtLoad = true;
    };
  };

  home.sessionVariables = {
    EDITOR = "hx";
    RUSTC_WRAPPER = "${pkgs.sccache}/bin/sccache";
    SCCACHE_CACHE_SIZE = "10G";
  };

  programs.tmux = {
    enable = true;
    historyLimit = 10000;
    mouse = true;
  };

  programs.zsh = {
    enable = true;
    # Same as nixos/modules/shell.nix
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    shellAliases = {
      # macOS counterparts of the NixOS nrs / nrt aliases
      nrs = "sudo /run/current-system/sw/bin/darwin-rebuild switch --flake ${dotfiles}";
      nrt = "/run/current-system/sw/bin/darwin-rebuild build --flake ${dotfiles}";
      dots = "cd ${dotfiles}";
      discord = "/usr/bin/open -a Discord --args --disable-gpu";

      # Kubernetes (same as zsh/.zshrc)
      k = "kubectl";
      kctx = "kubectx";
      kns = "kubens";
    };
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
  };

  # Shared with NixOS. kitty.conf includes kitty/macos.conf on macOS.
  xdg.configFile = {
    "starship.toml".source = link "starship/macos.toml";
    "kitty".source = link "kitty";
    "helix/config.toml".source = toml.generate "config.toml" helixConfig;
    "helix/themes/graphite.toml".source = link "helix/themes/graphite.toml";
    "helix/languages.toml".source = toml.generate "languages.toml" helixLanguages;
    "karabiner".source = link "karabiner";
    "linearmouse".source = link "linearmouse";
  };

  home.file = {
    ".claude/CLAUDE.md".source = config.lib.file.mkOutOfStoreSymlink "${skills}/CLAUDE.md";
    ".codex/AGENTS.md".source = config.lib.file.mkOutOfStoreSymlink "${skills}/AGENTS.md";
  };

  programs.git = {
    enable = true;
    settings.user = {
      name = "Seungyeop Ryu";
      email = "n006h3417h@gmail.com";
    };
  };

  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
  };

  home.activation = {
    screenshotsDir = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run mkdir -p "$HOME/Pictures/Screenshots"
    '';

    linkSkills = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      if [ ! -d ${skills} ]; then
        run ${pkgs.git}/bin/git clone https://github.com/N0067H/skills.git ${skills}
      fi
      run ${pkgs.bash}/bin/bash ${skills}/install.sh --claude
      run ${pkgs.bash}/bin/bash ${skills}/install.sh --codex
    '';

    firefoxUserJs = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      for profile in "$HOME/Library/Application Support/Firefox/Profiles"/*/; do
        [ -d "$profile" ] && run ln -sf ${dotfiles}/firefox/user.js "$profile/user.js"
      done
    '';

    wallpaper = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      store="$HOME/Library/Application Support/com.apple.wallpaper/Store/Index.plist"
      if ! /usr/bin/plutil -convert xml1 -o - "$store" | /usr/bin/cmp -s - ${./wallpaper.plist}; then
        run /usr/bin/plutil -convert binary1 -o "$store" ${./wallpaper.plist}
        run /usr/bin/killall WallpaperAgent || true
      fi
    '';

    rustupComponents = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if ! ${pkgs.rustup}/bin/rustup default >/dev/null 2>&1; then
        run ${pkgs.rustup}/bin/rustup default stable
      fi
      run ${pkgs.rustup}/bin/rustup component add rust-analyzer rust-src
    '';

    inputSourceHotKey = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run /usr/bin/defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 60 \
        '<dict><key>enabled</key><true/><key>value</key><dict><key>parameters</key><array><integer>65535</integer><integer>79</integer><integer>8388608</integer></array><key>type</key><string>standard</string></dict></dict>'
      run /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
    '';
  };

  assertions = [
    {
      assertion = lib.any (language: language.name == "rust") sharedLanguages.language;
      message = "helix/languages.toml must define the rust language";
    }
  ];
}
