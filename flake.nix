{
  description = "Advent of Code 2026, day 1 — Zig toolchain";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      devShells.${system}.default = pkgs.mkShell {
        packages = [ pkgs.zig pkgs.zls ];
        shellHook = ''
          echo "zig $(zig version)"
        '';
      };
    };
}
