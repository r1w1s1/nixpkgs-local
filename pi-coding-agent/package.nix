{
  pi-coding-agent,
  fetchFromGitHub,
  fetchurl,
}:

pi-coding-agent.overrideAttrs (
  finalAttrs: oldAttrs: {
    version = "1.8.0";

    src = fetchFromGitHub {
      owner = "earendil-works";
      repo = "pi";
      tag = "v${finalAttrs.version}";
      hash = "sha256-2ED0qTKjbaIRfHq5Y8Rj72gGQHsTWwtDz3/cT5MwHc0=";
    };

    npmDepsHash = "sha256-Sl3iRL7kaEJZ7zOJV1iZarUYyw0wqAD+VrmXWK0mmC8=";

    modelData = fetchurl {
      url = "https://registry.npmjs.org/@earendil-works/pi-ai/-/pi-ai-${finalAttrs.version}.tgz";
      hash = "sha256-X4sAL/Djj9e21GN8S8BmC6XQuDNQIBMmOCf9n0COvLw=";
    };

    # overrideAttrs does not recompute buildNpmPackage's dependency cache here.
    npmDeps = oldAttrs.npmDeps.overrideAttrs {
      name = "${finalAttrs.pname}-${finalAttrs.version}-npm-deps";
      src = finalAttrs.src;
      outputHash = finalAttrs.npmDepsHash;
    };
  }
)
