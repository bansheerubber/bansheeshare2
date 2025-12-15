{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };
        libraries = with pkgs; [
          openssl_3_5
          stdenv.cc.cc.lib
        ];
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = libraries;

          nativeBuildInputs = [
            pkgs.pkg-config
          ];

          LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath libraries;
        };

        packages.default = pkgs.rustPlatform.buildRustPackage {
          pname = "bansheeshare2";
          version = "0.1.0";

          buildInputs = libraries;

          nativeBuildInputs = [
            pkgs.pkg-config
          ];

          postFixup =
            let
              libPath = with pkgs; lib.makeLibraryPath libraries;
            in
            ''
              patchelf --set-rpath "${libPath}" "$out/bin/bansheeshare2"

							cp ./niri-screenshot.sh $out/bin/bansheeshare2-niri-screenshot
							chmod +x $out/bin/bansheeshare2-niri-screenshot
            '';

					src = pkgs.symlinkJoin {
						name = "source-with-script";
						paths = [
							./.
							./scripts
						];
					};

          cargoLock.lockFile = ./Cargo.lock;
        };
      }
    );
}
