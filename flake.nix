{
  description = "Quarto CLI Development Environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };

        # Define the plugin derivation
        denoDomPlugin = pkgs.fetchurl {
          url = "https://github.com/b-fuze/deno-dom/releases/download/v0.1.41-alpha-artifacts/libplugin.so";
          sha256 = "sha256-OIXo1kQ5Vb328rJjDb1LDX4NX+8lWiO6408dJvV33sU=";
        };
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            deno
            pandoc
            esbuild
            dart-sass
            typst
            nodejs
            (python3.withPackages (ps: with ps; [ pyyaml jupyter ipython ]))
            # Build tools
            git
            curl
            unzip
          ];

          # Environment variables to tell configure.sh to use system binaries
          shellHook = ''
            export QUARTO_VENDOR_BINARIES=false
            
            # Point to system binaries
            export DENO_BIN_PATH=${pkgs.deno}/bin/deno
            export QUARTO_DENO=${pkgs.deno}/bin/deno
            export PANDOC=${pkgs.pandoc}/bin/pandoc
            export DENO_DOM_PLUGIN=${denoDomPlugin}
            export ESBUILD=${pkgs.esbuild}/bin/esbuild
            export DARTSASS=${pkgs.dart-sass}/bin/sass
            export TYPST=${pkgs.typst}/bin/typst
            
            # Create bin/quarto symlink for convenience
            rm -rf bin
            mkdir -p bin
            ln -sf $PWD/package/dist/bin/quarto bin/quarto

            # Create tools directory and symlink binaries
            mkdir -p package/dist/bin/tools/x86_64
            
            rm -f package/dist/bin/tools/x86_64/pandoc
            ln -sf ${pkgs.pandoc}/bin/pandoc package/dist/bin/tools/x86_64/pandoc
            
            rm -f package/dist/bin/tools/x86_64/esbuild
            ln -sf ${pkgs.esbuild}/bin/esbuild package/dist/bin/tools/x86_64/esbuild
            
            # Dart Sass expects a directory
            rm -rf package/dist/bin/tools/x86_64/dart-sass
            mkdir -p package/dist/bin/tools/x86_64/dart-sass
            ln -sf ${pkgs.dart-sass}/bin/sass package/dist/bin/tools/x86_64/dart-sass/sass
            
            rm -f package/dist/bin/tools/x86_64/typst
            ln -sf ${pkgs.typst}/bin/typst package/dist/bin/tools/x86_64/typst
            
            # Quarto also looks for deno in tools
            rm -f package/dist/bin/tools/x86_64/deno
            ln -sf ${pkgs.deno}/bin/deno package/dist/bin/tools/x86_64/deno

            # Tell user what to do
            echo "Environment ready for Quarto development."
            echo "Run './configure.sh' to bootstrap the project."
            echo "Then run 'bin/quarto check' to verify."
          '';
        };
      }
    );
}
