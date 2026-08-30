{
  description = "A reproducible Bun development environment with modern tooling.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    let
      # Granular builder helper for consumer flakes (Way A)
      mkBunShell =
        {
          pkgs,
          extraPackages ? [ ],
          env ? { },
          shellHook ? "",
        }:
        let
          baseShell = pkgs.mkShell {
            packages =
              [
                pkgs.bun
              ]
              ++ extraPackages;
            shellHook = ''
              echo "Entering Bun development environment..."
              echo "Tools: bun"
            '';
          };
        in
        baseShell.overrideAttrs (oldAttrs: {
          env = oldAttrs.env or { } // env;
          shellHook = (oldAttrs.shellHook or "") + "\n" + shellHook;
        });
    in
    {
      # Granular Library helper functions for consumer flakes
      lib = {
        inherit mkBunShell;
      };

      # Scaffolding templates for 'nix flake init' (Way B)
      templates = {
        default = {
          path = ./.;
          description = "A reproducible Bun development environment with modern tooling";
        };
      };
    }
    // flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        defaultShell = mkBunShell { inherit pkgs; };
      in
      {
        devShells = {
          default = defaultShell;
        };

        checks = {
          default = defaultShell;
        };

        apps = {
          default = flake-utils.lib.mkApp {
            drv = pkgs.writeShellScriptBin "bun-env-info" ''
              echo "=== Bun Nix Development Environment ==="
              ${pkgs.bun}/bin/bun --version
            '';
          };
        };

        formatter = pkgs.nixfmt-rfc-style;
      }
    );
}
