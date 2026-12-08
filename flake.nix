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

      btrfs-tests-asdf = btrfs-asdf.overrideLispAttrs (old: {
        pname = "cl-btrfs-tests";
        systems = ["cl-btrfs" "cl-btrfs/tests"];
        lispLibs =
          old.lispLibs
          ++ (with pkgs.sbcl.pkgs; [
            com_dot_inuoe_dot_jzon
            fiveam
          ]);
      });

      sbcl' =
        (pkgs.sbcl.withOverrides (self: super: {
          "cl-btrfs" = btrfs-asdf;
        }))
        .withPackages (ps: [
          ps."cl-btrfs"
        ]);

      sbcl-tests =
        (pkgs.sbcl.withOverrides (self: super: {
          "cl-btrfs/tests" = btrfs-tests-asdf;
        }))
          .withPackages (ps: [ps."cl-btrfs/tests"]);
    in {
      devShells.default = pkgs.mkShell {
        packages = with pkgs; [
          btrfs-progs
          # sbcl'
          # sbcl-tests
          sbcl
        ];

        shellHook = ''
          export LD_LIBRARY_PATH=${pkgs.lib.makeLibraryPath libs}:$LD_LIBRARY_PATH
        '';
      };

      packages = rec {
        cl-btrfs = btrfs-asdf;

        default = cl-btrfs;
      };

      checks.cl-btrfs-tests = pkgs.vmTools.runInLinuxVM (pkgs.runCommand "cl-btrfs-tests" {
          nativeBuildInputs = [sbcl-tests];
        } ''
          sbcl --noinform --non-interactive \
            --eval '(load (sb-ext:posix-getenv "ASDF"))' \
            --eval '(asdf:load-system :cl-btrfs/tests)' \
            --eval '(unless (fiveam:run! :cl-btrfs) (uiop:quit 1))'
          touch "$out"
        '');
    });
}
