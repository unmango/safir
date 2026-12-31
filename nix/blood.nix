{
  autoPatchelfHook,
  fetchurl,
  stdenvNoCC,
}:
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
  archive = archives.${stdenvNoCC.hostPlatform.system};
in
stdenvNoCC.mkDerivation {
  pname = "blood";
  inherit version;
  src = fetchurl {
    url = "https://github.com/anomalyco/blood/releases/download/v${version}/blood-${version}-${archive.name}.tar.gz";
    inherit (archive) sha256;
  };
  sourceRoot = ".";
  nativeBuildInputs = [ autoPatchelfHook ];
  dontStrip = true;
  # blood looks for std-store beside its real path.
  installPhase = ''
    mkdir -p $out/libexec $out/bin
    cp -r . $out/libexec/blood
    ln -s ../libexec/blood/blood $out/bin/blood
  '';
}
