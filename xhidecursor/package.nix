{
  lib,
  stdenv,
  fetchFromGitHub,
  libx11,
  libxfixes,
  libxi,
  pkg-config,
}:

stdenv.mkDerivation {
  pname = "xhidecursor";
  version = "1.1.1";

  src = fetchFromGitHub {
    owner = "astier";
    repo = "xhidecursor";
    tag = "1.1.1";
    hash = "sha256-RYabrv/PLN66HL10j0TjUue+rcH5dP7OgTHdsmSQpyc=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    libx11
    libxfixes
    libxi
  ];

  makeFlags = [
    "PREFIX=$(out)"
  ];

  meta = {
    description = "Hide the mouse cursor while typing";
    homepage = "https://github.com/astier/xhidecursor";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ r1w1s1 ];
    mainProgram = "xhidecursor";
    platforms = lib.platforms.linux;
  };
}
