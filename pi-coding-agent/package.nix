{
  lib,
  pi-coding-agent,
  fetchFromGitHub,
  fetchurl,
}:

pi-coding-agent.overrideAttrs (
  finalAttrs: oldAttrs: {
    version = "1.9.0";

    src = fetchFromGitHub {
      owner = "earendil-works";
      repo = "pi";
      tag = "v${finalAttrs.version}";
      hash = "sha256-TXIHwgGwwzD1bA2OSquy9t3pR2bqOX5+lBshIEy+HQw=";
    };

    npmDepsHash = "sha256-O2hN8C6Db/EQZAv2pvgjjsdFQFpcgbSy0CSlDWkkagw=";

    modelData = fetchurl {
      url = "https://registry.npmjs.org/@earendil-works/pi-ai/-/pi-ai-${finalAttrs.version}.tgz";
      hash = "sha256-3JxL64Utm5fMmaU8mVDW99NT4wyyvFXehpAYCvZrC1w=";
    };

    # overrideAttrs does not recompute buildNpmPackage's dependency cache here.
    npmDeps = oldAttrs.npmDeps.overrideAttrs {
      name = "${finalAttrs.pname}-${finalAttrs.version}-npm-deps";
      src = finalAttrs.src;
      outputHash = finalAttrs.npmDepsHash;
    };
  }
)
