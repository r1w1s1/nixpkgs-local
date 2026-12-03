{
  lib,
  stdenv,
  fetchurl,
  brave-origin,
}:

let
  version = "1.100.62";
  archives = {
    aarch64-linux = {
      url = "https://github.com/brave/brave-browser/releases/download/v${version}/brave-origin_${version}_arm64.deb";
      hash = "sha256-bHelFzXF3qJ/4HKpI29BDp6h8Aw8y7KjuI8F2tbvY9Q=";
    };
    x86_64-linux = {
      url = "https://github.com/brave/brave-browser/releases/download/v${version}/brave-origin_${version}_amd64.deb";
      hash = "sha256-hs7qTvVEJ+PIVDyhsN/XWYdPAunZrzGL+sHabE8zMDs=";
    };
    aarch64-darwin = {
      url = "https://github.com/brave/brave-browser/releases/download/v${version}/Brave-Origin-arm64.dmg";
      hash = "sha256-aaflQNnTo9cY2e4mf7Je94oF7TiBvcOqC+tS7e6M8pI=";
    };
  };
in
brave-origin.overrideAttrs (oldAttrs: {
  inherit version;
  src = fetchurl archives.${stdenv.hostPlatform.system};
  meta = oldAttrs.meta // {
    changelog = "https://github.com/brave/brave-browser/blob/master/CHANGELOG_DESKTOP_ORIGIN.md#${
      lib.replaceStrings [ "." ] [ "" ] version
    }";
  };
})
