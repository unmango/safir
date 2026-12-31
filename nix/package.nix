{
  lib,
  blood,
  bloodClang,
  cacert,
  fetchurl,
  fetchYarnDeps,
  git,
  llvm,
  makeBinaryWrapper,
  nodejs_24,
  stdenv,
  stdenvNoCC,
  yarnBuildHook,
  yarnConfigHook,
}:
let
  web = stdenv.mkDerivation (finalAttrs: {
    name = "safir-web";
    src = lib.fileset.toSource {
      root = ../web;
      fileset = lib.fileset.gitTracked ../web;
    };
    offlineCache = fetchYarnDeps {
      yarnLock = ../web/yarn.lock;
      hash = "sha256-SGp2+nIpqi3XWI+9zZLCO4j94ldLA73EgtLA/rhIdMQ=";
    };
    nativeBuildInputs = [
      nodejs_24
      yarnBuildHook
      yarnConfigHook
    ];
    installPhase = "cp -r dist $out";
  });

  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../package.blood
      ../package.lock
      ../src
    ];
  };

  # The AWS-LC archives that crypto.awslc's package.blood names, from the same
  # project's GitHub releases.
  awslcArchives = {
    x86_64-linux = {
      name = "linux-x64";
      sha256 = "eca8d3abe9fdde789e2a13c6585b7289cbd0a63378c9756216a3efc41cf80597";
    };
    aarch64-linux = {
      name = "linux-arm64";
      sha256 = "8d3902b923943a9a4cf76be7bf098371cb8715a414f749769859d94f01a56699";
    };
  };
  awslc = awslcArchives.${stdenv.hostPlatform.system};
  # Lays the archive out as blood's package cache does.
  addAwslc = ''
    export HOME=$TMPDIR BLOOD_PKG_CACHE=$TMPDIR/pkgs
    native=$BLOOD_PKG_CACHE/native/${awslc.sha256}
    mkdir -p $native
    tar -xzf ${
      fetchurl {
        url = "https://github.com/anomalyco/awslc/releases/download/v5.19.0-1/awslc-5.19.0-1-${awslc.name}.tar.gz";
        inherit (awslc) sha256;
      }
    } -C $native --strip-components=1
    printf %s ${awslc.sha256} > $native/.archive-sha256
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
    outputHash = "sha256-EptPjWvqkid2DO0s85IQ7pyDEku+ZZ5qyoyvuZe/Rwo=";
  };
in
stdenvNoCC.mkDerivation {
  name = "safir";
  inherit src;
  nativeBuildInputs = [
    blood
    bloodClang
    git
    makeBinaryWrapper
  ];
  env = {
    BLOOD_LIBLLVM = "${llvm.lib}/lib/libLLVM.so";
    # Blood targets AVX2 by default, which older cluster nodes lack.
    BLOOD_CPU = "generic";
  };
  buildPhase = ''
    ${addAwslc}
    cp -r --no-preserve=mode ${bloodDeps}/. $BLOOD_PKG_CACHE
    blood build --offline -o safir
  '';
  # The server serves web/dist from its working directory.
  installPhase = ''
    install -D safir $out/libexec/safir
    mkdir -p $out/share/safir/web
    cp -r ${web} $out/share/safir/web/dist
    makeBinaryWrapper $out/libexec/safir $out/bin/safir --chdir $out/share/safir
  '';
  meta.mainProgram = "safir";
}
