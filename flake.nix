{
  description = "noobth NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    bootvine = {
      url = "git+https://codeberg.org/wvhulle/bootvine";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Keep upstream's nixpkgs pin for compatibility and binary cache hits.
    llm-agents.url = "github:numtide/llm-agents.nix";

    # Keep upstream's nixpkgs pin: the app is patched against it and the
    # prebuilt outputs come from danielbodart.cachix.org.
    claude-desktop.url = "github:danielbodart/claude-desktop";
    codex-desktop.url = "github:ilysenko/codex-desktop-linux";
    driftwm.url = "github:malbiruk/driftwm";
    noctalia.url = "github:noctalia-dev/noctalia/v5.4.1";

    # macOS (nix-darwin + home-manager)
    nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
  };

  outputs = inputs@{ self, nixpkgs, nixpkgs-darwin, bootvine, llm-agents, claude-desktop, codex-desktop, driftwm, noctalia, nix-darwin, home-manager, ... }:
    let
      system = "x86_64-linux";
    in {
      packages.${system}.picora = nixpkgs.legacyPackages.${system}.callPackage ./nixos/packages/picora.nix { };

      devShells.${system}.default = let
        pkgs = nixpkgs.legacyPackages.${system};
      in pkgs.mkShell {
        buildInputs = with pkgs; [
          openssl
        ];
      };

      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        inherit system;

        specialArgs = {
          inherit codex-desktop noctalia;
        };

        modules = [
          ./nixos/configuration.nix
          bootvine.nixosModules.default
          claude-desktop.nixosModules.default
          driftwm.nixosModules.default

          ({ pkgs, ... }: {
            nix.settings = {
              extra-substituters = [
                "https://cache.numtide.com"
                "https://danielbodart.cachix.org"
              ];
              extra-trusted-public-keys = [
                "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
                "danielbodart.cachix.org-1:751qv4GxLFJCThWMEw1WL6kUqY0DpF6oqPqsLKnnEwU="
              ];
            };

            programs.claude-desktop.enable = true;

            environment.systemPackages = [
              codex-desktop.packages.${system}.default
              llm-agents.packages.${system}.default
              llm-agents.packages.${system}.dsh
              nixpkgs-darwin.legacyPackages.${system}.zig
              nixpkgs-darwin.legacyPackages.${system}.zls
            ];
          })
        ];
      };

      # Mac mini: nrs (= sudo darwin-rebuild switch --flake ~/dev/dotfiles)
      darwinConfigurations."Seungyeopui-Macmini" = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit inputs self; };
        modules = [
          ./darwin/configuration.nix
          home-manager.darwinModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "before-hm";
              extraSpecialArgs = { inherit inputs; };
              users.noobth = import ./darwin/home.nix;
            };
          }
        ];
      };
    };
}
