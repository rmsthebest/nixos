{
  description = "StarBook Mk VI NixOS configuration";

  # Rolling setup: everything follows its development branch. What you actually
  # get is pinned in flake.lock, and only moves when you run `nix flake update`.
  # (Flake inputs must be literal strings, so these URLs can't use a variable.)
  # To go back to a stable release, change all three together, e.g. to 26.11:
  #   nixpkgs:      github:NixOS/nixpkgs/nixos-26.11
  #   home-manager: github:nix-community/home-manager/release-26.11
  #   stylix:       github:nix-community/stylix/release-26.11
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Theming: one colour scheme + fonts applied to most apps
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Spotify + Spicetify
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ nixpkgs, home-manager, stylix, ... }:
    let
      # The latest RELEASED NixOS version at the time of your first install.
      # Set it once and never change it, not even when you update. It tells
      # NixOS and Home Manager which old defaults your existing data expects.
      # It is not the version you're running, so it does not move with the inputs.
      stateVersion = "26.11";
    in
    {
      nixosConfigurations.starbook = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs stateVersion; };
        modules = [
          ./hosts/starbook/configuration.nix
          stylix.nixosModules.stylix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs stateVersion; };
            home-manager.users.tony = import ./home/home.nix;
          }
        ];
      };
    };
}
