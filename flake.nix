{
  description = "Basalt's official Linux release, packaged for Nix";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      # CUDA's libraries are unfree. Allow those and nothing else.
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfreePredicate =
          p: nixpkgs.lib.toList p.meta.license == [ nixpkgs.lib.licenses.nvidiaCudaRedist ];
      };
    in
    {
      packages.${system} = {
        basalt = pkgs.callPackage ./package.nix { };
        default = self.packages.${system}.basalt;
      };

      apps.${system}.default = {
        type = "app";
        program = nixpkgs.lib.getExe self.packages.${system}.basalt;
      };

      # Adds `pkgs.basalt`. Your nixpkgs has to allow CUDA's unfree libraries.
      overlays.default = final: _prev: { basalt = final.callPackage ./package.nix { }; };

      nixosModules.default = {
        nixpkgs.overlays = [ self.overlays.default ];
      };

      # See tests/run.nix. No GPU needed.
      checks.${system}.run = import ./tests/run.nix {
        inherit pkgs;
        inherit (self.packages.${system}) basalt;
      };
    };
}
