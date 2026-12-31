{
  clang,
  glibc,
  makeWrapper,
  runCommand,
}:
# blood refuses C headers outside /usr and the compiler's prefix, so
# this prefix holds libc's headers.
runCommand "blood-clang" { nativeBuildInputs = [ makeWrapper ]; } ''
  mkdir -p $out/lib
  cp -rL ${glibc.dev}/include $out/include
  ln -s ${clang.cc.lib}/lib/clang $out/lib/clang
  makeWrapper ${clang}/bin/clang $out/bin/clang --add-flags "-isystem ${clang}/resource-root/include -isystem $out/include"
''
