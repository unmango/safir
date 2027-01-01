{
  description = "A media management suite";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    nix2container = {
      url = "github:nlewo/nix2container";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      flake.herculesCI.ciSystems = [ "x86_64-linux" ];

      perSystem =
        {
          inputs',
          lib,
          pkgs,
          self',
          ...
        }:
        let
          blood = pkgs.callPackage ./nix/blood.nix { };
          bloodClang = pkgs.callPackage ./nix/clang.nix { };
        in
        {
          packages = {
            default = pkgs.callPackage ./nix/package.nix { inherit blood bloodClang; };

            image = inputs'.nix2container.packages.nix2container.buildImage {
              name = "ghcr.io/unmango/safir";
              copyToRoot = pkgs.dockerTools.caCertificates;
              config = {
                Entrypoint = [ (lib.getExe self'.packages.default) ];
                ExposedPorts."8080/tcp" = { };
                Labels."org.opencontainers.image.source" = "https://github.com/unmango/safir";
                User = "65534:65534";
              };
            };
          };

          devShells.default = pkgs.mkShellNoCC {
            packages = [
              blood
              bloodClang
              pkgs.curl
              pkgs.git
              pkgs.gnumake
              pkgs.kind
              pkgs.kubectl
              pkgs.kubernetes-helm
              pkgs.nodejs_26
              pkgs.postgresql_18
              pkgs.yarn
            ];

            # Otherwise blood loads a libLLVM from /usr, which links another glibc.
            BLOOD_LIBLLVM = "${pkgs.llvm.lib}/lib/libLLVM.so";
          };
        };
    };
}
