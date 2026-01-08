{
  description = "Ballerina development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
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
        pkgs = nixpkgs.legacyPackages.${system};

        ballerina = pkgs.stdenv.mkDerivation rec {
          pname = "ballerina";
          version = "2201.13.1";
          codeName = "swan-lake";

          src = pkgs.fetchzip {
            url = "https://dist.ballerina.io/downloads/${version}/ballerina-${version}-${codeName}.zip";
            hash = "sha256-WSiWE5AZ8Bkh1qvKJIPC4jIpGWRUchBPA+/pRCMEzCI=";
          };

          nativeBuildInputs = [ pkgs.makeWrapper ];

          installPhase = ''
            runHook preInstall
            cp -rv distributions/ballerina-${version} $out
            runHook postInstall
          '';

          preFixup = ''
            wrapProgram $out/bin/bal --set JAVA_HOME ${pkgs.openjdk21_headless}
          '';

          meta = with pkgs.lib; {
            description = "Open-source programming language for the cloud";
            homepage = "https://ballerina.io/";
            mainProgram = "bal";
            license = licenses.asl20;
            platforms = pkgs.openjdk21_headless.meta.platforms;
            sourceProvenance = with sourceTypes; [ binaryBytecode ];
          };
        };
      in
      {
        packages = {
          inherit ballerina;
          default = ballerina;
        };

        devShells.default = pkgs.mkShell {
          buildInputs = [
            ballerina
            pkgs.openjdk21_headless
          ];

          shellHook = ''
            echo "Ballerina ${ballerina.version} development environment"
            echo "Run 'bal version' to verify installation"
          '';
        };
      }
    );
}
