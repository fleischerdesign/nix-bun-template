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
    {
      templates.default = {
        path = ./.;
        description = "A reproducible Bun development environment with modern tooling";
      };
    }
    // flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.bun
            pkgs.nodePackages.typescript
          ];
          shellHook = ''
            echo "Entering Bun development environment..."
            echo "Tools: bun (${pkgs.bun.version}), typescript"
          '';
        };

        formatter = pkgs.nixfmt-rfc-style;
      }
    );
}
