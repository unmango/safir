{
  description = "A media management suite";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      # Keep in step with `toolchain` in package.blood.
      version = "0.0.28";
      archives = {
        x86_64-linux = {
          name = "linux-x86_64";
          sha256 = "6722f48ec0407017595c0539682077132385607710f1657e3766884a6483365b";
        };
        aarch64-linux = {
          name = "linux-arm64";
          sha256 = "657610f36a2c0b04148a651f2f1308f58ef304e11f2991a4b7e0ad2207db1bce";
        };
      };
    in
    {
      devShells = builtins.mapAttrs (
        system: archive:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          blood = pkgs.stdenvNoCC.mkDerivation {
            pname = "blood";
            inherit version;
            src = pkgs.fetchurl {
              url = "https://github.com/anomalyco/blood/releases/download/v${version}/blood-${version}-${archive.name}.tar.gz";
              inherit (archive) sha256;
            };
            sourceRoot = ".";
            nativeBuildInputs = [ pkgs.autoPatchelfHook ];
            dontStrip = true;
            # blood looks for std-store beside its real path.
            installPhase = ''
              mkdir -p $out/libexec $out/bin
              cp -r . $out/libexec/blood
              ln -s ../libexec/blood/blood $out/bin/blood
            '';
          };
          # blood refuses C headers outside /usr and the compiler's prefix, so
          # this prefix holds libc's headers.
          clang = pkgs.runCommand "blood-clang" { nativeBuildInputs = [ pkgs.makeWrapper ]; } ''
            mkdir -p $out/lib
            cp -rL ${pkgs.glibc.dev}/include $out/include
            ln -s ${pkgs.clang.cc.lib}/lib/clang $out/lib/clang
            makeWrapper ${pkgs.clang}/bin/clang $out/bin/clang --add-flags "-isystem ${pkgs.clang}/resource-root/include -isystem $out/include"
          '';
        in
        {
          default = pkgs.mkShellNoCC {
            packages = [
              blood
              clang
              pkgs.curl
              pkgs.git
              pkgs.gnumake
              pkgs.kind
              pkgs.kubectl
              pkgs.kubernetes-helm
              pkgs.nodejs_24
              pkgs.postgresql_18
              pkgs.yarn
            ];

            # Otherwise blood loads a libLLVM from /usr, which links another glibc.
            BLOOD_LIBLLVM = "${pkgs.llvm.lib}/lib/libLLVM.so";
          };
        }
      ) archives;
    };
}
