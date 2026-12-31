{
  description = "A Nix-flake-based Haskell development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = {
    self,
    nixpkgs,
  }: let
    supportedSystems = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];

    forEachSupportedSystem = f:
      nixpkgs.lib.genAttrs supportedSystems (
        system:
          f {
            inherit system;
            pkgs = import nixpkgs {inherit system;};
          }
      );
  in {
    devShells = forEachSupportedSystem (
      {pkgs, ...}: {
        default = pkgs.mkShellNoCC {
          packages = with pkgs; [
            (haskellPackages.ghcWithPackages (hpkgs: [
              #hpkgs.xmonad
              #hpkgs.xmonad-contrib
              hpkgs.hmatrix
            ]))
            cabal-install
            haskell-language-server
            hlint
            ormolu
          ];
        };
      }
    );
  };
}
