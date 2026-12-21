{ config, pkgs, self, ... }:

{
  imports = [
    ./modules/defaults.nix
    ./modules/power.nix
    ./modules/dns.nix
  ];

  environment.systemPackages = [ pkgs.vim ];
  environment.systemPath = [ "${config.homebrew.prefix}/bin" ];

  nix.settings = {
    experimental-features = "nix-command flakes";
    # Prebuilt llm-agents.nix packages (claude-code, codex), as on NixOS
    extra-substituters = [ "https://cache.numtide.com" ];
    extra-trusted-public-keys = [ "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=" ];
  };

  # Set Git commit hash for darwin-version.
  system.configurationRevision = self.rev or self.dirtyRev or null;

  # Used for backwards compatibility, please read the changelog before changing.
  # $ darwin-rebuild changelog
  system.stateVersion = 6;

  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfree = true;

  system.primaryUser = "noobth";
  users.users.noobth.home = "/Users/noobth";

  # tailscaled as a launchd daemon; log in with `sudo tailscale up`
  services.tailscale.enable = true;
  launchd.daemons.tailscaled.serviceConfig.KeepAlive = true;

  # Same as nixos/modules/services.nix. Runs as a user launchd agent, so the data
  # lives in the home folder. nix-darwin has no ensureDatabases: create it once with
  # `createdb -U postgres mydatabase`.
  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_16;
    dataDir = "/Users/noobth/.local/share/postgresql/16";
    # The cluster superuser is "postgres", but local logins come from noobth:
    # trust the Unix socket only (single-user dev machine).
    authentication = "local all all trust";
  };

  # Installed into /Library/Fonts/Nix Fonts
  fonts.packages = [
    pkgs.nerd-fonts.jetbrains-mono
    pkgs.d2coding
  ];

  # Karabiner-Elements comes from Homebrew; its settings are linked by darwin/home.nix.
  # cleanup = "none" leaves brew packages that are not listed here alone.
  homebrew = {
    enable = true;
    onActivation.cleanup = "none";
    casks = [
      "karabiner-elements"
      # HiDPI scaling for the non-Retina 27" QHD monitors (e.g. 2048x1152 HiDPI)
      "betterdisplay"
      "linearmouse"
      # Needs its own system extension and daemon, so the official app over nixpkgs; ships warp-cli
      "cloudflare-warp"
      # nixpkgs builds Chromium for Linux only; the "chromium" cask is disabled (Gatekeeper). Crawlers need unpacked extensions.
      "ungoogled-chromium"
      "spotify"
      "raycast"
      "firefox"
      "discord"
      "element"
      "linear"
      "claude"
      "codex-app"
      "chatgpt"
    ];
    masApps = {
      KakaoTalk = 869223134;
      Slack = 803453959;
    };
  };
}
