# Local Nix packages

Personal collection of local Nix packages and version overrides.

- [Brave Origin](brave-origin/): version override of nixpkgs' Brave Origin browser.
- [Pi coding agent](pi-coding-agent/): npm-based coding agent CLI with an offline build and bundled provider model catalog.
- [sxbar](sxbar/): Xorg status bar with its default configuration path adjusted for the Nix store.
- [xhidecursor](xhidecursor/): X11 utility that hides the mouse cursor while typing.

Each directory documents its sources, update procedure, build commands and
NixOS integration. Run package commands from the corresponding directory.
These expressions use the supplied nixpkgs (by default `<nixpkgs>`); this
repository does not pin a nixpkgs revision.
