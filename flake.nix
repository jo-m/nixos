{
  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.11"; # Hint: Don't forget to bump lanzaboote as well.
    unstable.url = "nixpkgs/nixos-unstable";
    lanzaboote = {
      # https://github.com/nix-community/lanzaboote
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # https://github.com/yuezk/GlobalProtect-openconnect#nixos
    globalprotect-openconnect = {
      url = "github:yuezk/GlobalProtect-openconnect";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    unstable,
    lanzaboote,
    globalprotect-openconnect,
    ...
  }: let
    system = "x86_64-linux";
    hostname = "nixbox";
    unstablePkgs = import unstable {
      inherit system;
      config.allowUnfree = true;
    };
  in {
    nixosConfigurations.${hostname} = nixpkgs.lib.nixosSystem {
      inherit system;
      modules = [
        lanzaboote.nixosModules.lanzaboote
        globalprotect-openconnect.nixosModules.default

        ./configuration.nix

        (_: {
          networking.hostName = hostname;
          system.configurationRevision = self.rev or self.dirtyRev or "dirty";
        })
      ];
      specialArgs = {
        inherit unstablePkgs;
      };
    };

    formatter.${system} = nixpkgs.legacyPackages.${system}.alejandra;

    devShells.${system}.default = let
      pkgs = nixpkgs.legacyPackages.${system};
      scripts = import ./scripts.nix {inherit pkgs;};
    in
      pkgs.mkShell {
        packages = [scripts];
      };
  };
}
