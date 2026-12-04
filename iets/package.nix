{
  lib,
  pkgs,
  callPackage,
  fetchFromGitHub,
}:
let
  # PR #818 head, pinned on 2026-12-03; never replace native Nix with classic.
  src =
    (fetchFromGitHub {
      owner = "numtide";
      repo = "iets";
      rev = "7bdefc62fc17a9e692ca07d9967307e3c41d6d80";
      hash = "sha256-yv1rhW1RYyPKQL1ccno01hQxHDx5TMDYqcschjqAy+w=";
    }).overrideAttrs
      {
        # Derivation test fixtures contain store paths as data, not dependencies.
        unsafeDiscardReferences.out = true;
      };
  # Match upstream's locked Crane without importing its flake or CI inputs.
  craneSrc = fetchFromGitHub {
    owner = "ipetkov";
    repo = "crane";
    rev = "95e62def851e9d650f0eab63cb4f59a3306e20bd";
    hash = "sha256-zrweT2tXbcWiJMACOhOr2eYFJKVa6g59ouRaZ3BS5Do=";
  };
  craneLib = import craneSrc { inherit pkgs; };
in
callPackage (src + "/nix/iets.nix") {
  inherit craneLib;
  sources = callPackage (src + "/nix/sources.nix") { };
  commonArgs = {
    pname = "iets";
    version = "${lib.fileContents (src + "/VERSION")}-pr818-7bdefc62";
    strictDeps = true;
  };
}
