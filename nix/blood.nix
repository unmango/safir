{
  autoPatchelfHook,
  fetchurl,
  stdenvNoCC,
}:
let
  # Keep in step with `toolchain` in package.blood.
  version = "0.0.30";
  archives = {
    x86_64-linux = {
      name = "linux-x86_64";
      sha256 = "634709a5df3dcea0b6922ad6d48c426cfe92987f1457c4a13e678ab4915cf1ab";
    };
    aarch64-linux = {
      name = "linux-arm64";
      sha256 = "db755c912a1de54152ba1cb7bebcc0cf7266356416df4f29e650df3bae96a387";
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
