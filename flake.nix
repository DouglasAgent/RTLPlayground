{
  description = "RTLPlayground firmware build environment";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: rec {
        sdcc = pkgs.callPackage ./nix/sdcc.nix { };
        default = sdcc;
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [
            self.packages.${pkgs.stdenv.hostPlatform.system}.sdcc
            pkgs.gnumake
            pkgs.pkg-config
            pkgs.zlib
            pkgs.jq
            pkgs.python3
            pkgs.unixtools.xxd
            pkgs.git
            pkgs.binutils # objcopy
          ];

          # Use the nix-built SDCC instead of letting the Makefile download
          # and build its own copy into toolchain/.
          shellHook = ''
            export CC=sdcc
            export ASM=sdas8051
            echo "RTLPlayground dev shell: $(sdcc --version 2>&1 | head -n 1)"
            echo "Build with: make MACHINE=<name>   (see machine/machines.json)"
          '';
        };
      });
    };
}
