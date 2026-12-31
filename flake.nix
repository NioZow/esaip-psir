{
  description = "Mémoire PFE — Synacktiv post-quantique (Typst)";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = {
    self,
    nixpkgs,
    flake-utils,
  }:
    flake-utils.lib.eachDefaultSystem (
      system: let
        pkgs = nixpkgs.legacyPackages.${system};
      in {
        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            typst
            typst-live
            typstyle
            just
            dejavu_fonts
          ];
          shellHook = ''
            export name="psir"
            export TYPST_FONT_PATHS="$PWD/assets:${pkgs.dejavu_fonts}/share/fonts/truetype"
          '';
        };
      }
    );
}
