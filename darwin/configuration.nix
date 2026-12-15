{ pkgs, self, ... }:

{
  imports = [ ./modules/defaults.nix ];

  environment.systemPackages = [ pkgs.vim ];

  nix.settings.experimental-features = "nix-command flakes";

  # Set Git commit hash for darwin-version.
  system.configurationRevision = self.rev or self.dirtyRev or null;

  # Used for backwards compatibility, please read the changelog before changing.
  # $ darwin-rebuild changelog
  system.stateVersion = 6;

  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfree = true;

  system.primaryUser = "noobth";
  users.users.noobth.home = "/Users/noobth";

  # Installed into /Library/Fonts/Nix Fonts
  fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

  # Karabiner-Elements comes from Homebrew; its settings are linked by darwin/home.nix.
  # cleanup = "none" leaves brew packages that are not listed here alone.
  homebrew = {
    enable = true;
    onActivation.cleanup = "none";
    casks = [
      "karabiner-elements"
      # HiDPI scaling for the non-Retina 27" QHD monitors (e.g. 2048x1152 HiDPI)
      "betterdisplay"
    ];
  };
}
