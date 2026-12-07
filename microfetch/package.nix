{ microfetch, fetchFromGitHub }:

microfetch.overrideAttrs (finalAttrs: oldAttrs: {
  version = "1.2.3";

  src = fetchFromGitHub {
    owner = "NotAShelf";
    repo = "microfetch";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6HinqqKWiZaM5MHVYn2ifFMfgUgWL2/7FF6bMaedLbo=";
  };

  cargoHash = "sha256-kJ8W9CBrVKPOhbefpYXnSyb9OVAAFY16WAwFhzp5J2A=";

  patches = (oldAttrs.patches or [ ]) ++ [ ./normalize-cpu-model.patch ];
  cargoTestFlags = (oldAttrs.cargoTestFlags or [ ]) ++ [ "-p" "microfetch-lib" ];
})
