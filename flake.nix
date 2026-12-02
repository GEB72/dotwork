{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs@{ self, nix-darwin, nixpkgs }:
  let
    configuration = { pkgs, ... }: {
      nix.settings.experimental-features = "nix-command flakes";

      nixpkgs.hostPlatform = "aarch64-darwin";

      environment.systemPackages = with pkgs; [
        devenv
        gopls
        nixd
        pyright
      ];

      homebrew = {
        enable = true;

        casks = [
          "docker-desktop"
          "firefox"
          "karabiner-elements"
          "kitty"
          "postman"
          "spotify"
        ];

        brews = [
          "ansible"
          "cassandra"
          "docker"
          "docker-compose"
          "exiftool"
          "flyway"
          "gh"
          "jdtls"
          "kanata"
          "lazygit"
          "make"
          "maven"
          "neovim"
          "openssl"
          "plantuml"
          "posting"
          "python@3.10"
          "ripgrep"
          "stow"
          "tmux"
          "uv"
        ];
      };

      system.primaryUser = "jakubmikulski";
      system.configurationRevision = self.rev or self.dirtyRev or null;
      system.stateVersion = 6;
    };
  in
  {
    darwinConfigurations.work = nix-darwin.lib.darwinSystem {
      modules = [ configuration ];
    };
  };
}
