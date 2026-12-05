{
  description = "Personal website generator (Hakyll)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    # Lets the plain `nix-build` / `nix-shell` wrappers keep working.
    flake-compat = {
      url = "github:edolstra/flake-compat";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        hlib = pkgs.haskell.lib;

        # Default package set (tracks Stackage LTS, so hakyll is cached
        # by Hydra). hjsmin and language-javascript are unmaintained and
        # may be flagged broken in nixpkgs; they still build fine.
        haskellPackages = pkgs.haskellPackages.override {
          overrides = hfinal: hprev: {
            hjsmin = hlib.markUnbroken (hlib.doJailbreak
              (hprev.hjsmin or (hprev.callHackage "hjsmin" "0.2.1" { })));
            language-javascript = hlib.markUnbroken
              (hprev.language-javascript
                or (hprev.callHackage "language-javascript" "0.7.1.0" { }));
          };
        };
      in
      {
        packages = rec {
          website = haskellPackages.callCabal2nix "website" ./website { };
          default = website;
        };

        devShells.default = pkgs.mkShell {
          packages = [
            haskellPackages.ghc
            pkgs.cabal-install
            pkgs.stack
            pkgs.haskell-language-server
          ];
        };
      });
}
