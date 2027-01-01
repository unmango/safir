{
  lib,
  awslc,
  blood,
  cacert,
  fetchYarnDeps,
  git,
  makeBinaryWrapper,
  nodejs_26,
  runCommand,
  stdenv,
  stdenvNoCC,
  yarnBuildHook,
  yarnConfigHook,
}:
let
  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../package.blood
      ../package.lock
      ../src
    ];
  };

  addAwslc = ''
    export HOME=$TMPDIR BLOOD_PKG_CACHE=$TMPDIR/pkgs
    ${awslc.shellHook}
  '';

  bloodDeps = stdenvNoCC.mkDerivation {
    name = "safir-blood-deps";
    inherit src;
    nativeBuildInputs = [
      blood
      cacert
      git
    ];
    buildPhase = ''
      ${addAwslc}
      blood pkg fetch
    '';
    # The git mirror differs on every fetch, and the archive on every platform.
    installPhase = ''
      rm -r $BLOOD_PKG_CACHE/{git,native}
      cp -r $BLOOD_PKG_CACHE $out
    '';
    dontFixup = true;
    outputHashMode = "recursive";
    outputHash = "sha256-zQikkk3xgc0V80h/hhgipOccuQaVhxD4QYqEWFoYCuc=";
  };

  server = stdenvNoCC.mkDerivation {
    name = "safir-server";
    inherit src;
    nativeBuildInputs = [
      blood
      git
    ];
    env = {
      # Blood targets AVX2 by default, which older cluster nodes lack.
      BLOOD_CPU = "generic";
    };
    buildPhase = ''
      ${addAwslc}
      cp -r --no-preserve=mode ${bloodDeps}/. $BLOOD_PKG_CACHE
      blood build --offline -o safir
    '';
    installPhase = "install -D safir $out";
  };

  web = stdenv.mkDerivation (finalAttrs: {
    name = "safir-web";
    src = lib.fileset.toSource {
      root = ../web;
      fileset = lib.fileset.gitTracked ../web;
    };
    offlineCache = fetchYarnDeps {
      yarnLock = ../web/yarn.lock;
      hash = "sha256-YdUI9aAQIkubHGgxP+MWhFOl/nXatig9WR5x4wjZfUA=";
    };
    nativeBuildInputs = [
      nodejs_26
      yarnBuildHook
      yarnConfigHook
    ];
    preBuild = ''
      ${server} openapi > openapi.json
      yarn --offline openapi-ts -i openapi.json -o src/api
    '';
    installPhase = "cp -r dist $out";
  });
in
# The server serves web/dist from its working directory.
runCommand "safir"
  {
    nativeBuildInputs = [ makeBinaryWrapper ];
    meta.mainProgram = "safir";
  }
  ''
    mkdir -p $out/share/safir/web
    cp -r ${web} $out/share/safir/web/dist
    makeBinaryWrapper ${server} $out/bin/safir --chdir $out/share/safir
  ''
