{
  description = "sudosubin/pirogramming-24th-deployment";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable-small";
  };

  outputs =
    { self, nixpkgs }:
    let
      inherit (nixpkgs.lib) genAttrs platforms;
      forAllSystems = f: genAttrs platforms.unix (system: f (import nixpkgs { inherit system; }));

    in
    {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          PYTHONWARNINGS = "ignore::SyntaxWarning";

          buildInputs = with pkgs; [
            bashInteractive
            postgresql
            uv
          ];
        };
      });
    };
}
