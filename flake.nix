{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = {
    self,
    nixpkgs,
    flake-utils,
    ...
  }:
    flake-utils.lib.eachDefaultSystem (system: let
      pkgs = nixpkgs.legacyPackages.${system};
      lib = nixpkgs.lib;

      libs = with pkgs; [btrfs-progs.lib btrfs-progs.dev];

      btrfs-asdf = pkgs.sbcl.buildASDFSystem {
        pname = "cl-btrfs";
        version = "0.0.1";

        src = ./.;

        systems = ["cl-btrfs"];

        lispLibs = with pkgs.sbcl.pkgs; [
          cffi
          cffi-grovel
          cffi-toolchain
        ];

        nativeBuildInputs = with pkgs; [btrfs-progs.dev];

        nativeLibs = with pkgs; [btrfs-progs.lib];
      };

      sbcl' = (pkgs.sbcl.withOverrides (self: super: {"cl-btrfs" = btrfs-asdf;}))
        .withPackages (ps: [
        ps."cl-btrfs"
      ]);
    in {
      devShells.default = pkgs.mkShell {
        packages = with pkgs; [
          btrfs-progs
          sbcl'
          # sbcl
        ];

        shellHook = ''
          export LD_LIBRARY_PATH=${pkgs.lib.makeLibraryPath libs}:$LD_LIBRARY_PATH
        '';
      };

      packages = rec {
        cl-btrfs = btrfs-asdf;

        default = cl-btrfs;
      };
    });
}
