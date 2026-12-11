{
  lib,
  pi-coding-agent,
  fetchFromGitHub,
  fetchurl,
}:

pi-coding-agent.overrideAttrs (
  finalAttrs: oldAttrs: {
    version = "1.9.1";

    src = fetchFromGitHub {
      owner = "earendil-works";
      repo = "pi";
      tag = "v${finalAttrs.version}";
      hash = "sha256-5YdBrtbIxbu39/wpbaUir3T+KinU9EXUX0ITymLch8o=";
    };

    npmDepsHash = "sha256-aSBsiTHZvJSsQvSUkab/vhpJUoX+zodzHWwh2/CEMHg=";

    modelData = fetchurl {
      url = "https://registry.npmjs.org/@earendil-works/pi-ai/-/pi-ai-${finalAttrs.version}.tgz";
      hash = "sha256-g6nEUD3E9G5CdRO8gL57Y9APTB9/Rl+9nTB8YlN0XXU=";
    };

    # overrideAttrs does not recompute buildNpmPackage's dependency cache here.
    npmDeps = oldAttrs.npmDeps.overrideAttrs {
      name = "${finalAttrs.pname}-${finalAttrs.version}-npm-deps";
      src = finalAttrs.src;
      outputHash = finalAttrs.npmDepsHash;
    };
  }
)
