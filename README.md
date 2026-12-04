# Local Nix packages

Personal collection of local Nix packages and version overrides.

- [Brave Origin](brave-origin/): version override of nixpkgs' Brave Origin browser.
- [iets](iets/): pinned PR #818 build using upstream expressions and pinned Crane; does not replace native Nix.
- [Pi coding agent](pi-coding-agent/): nixpkgs override with a pinned version and matching offline dependencies and provider model catalog.
- [sxbar](sxbar/): Xorg status bar with its default configuration path adjusted for the Nix store.
- [tmux](tmux/): nixpkgs override with a vi-mode mouse-autoscroll backport.
- [xhidecursor](xhidecursor/): X11 utility that hides the mouse cursor while typing.

Each directory documents its sources, update procedure, build commands and
NixOS integration. Run package commands from the corresponding directory.
These expressions use the supplied nixpkgs (by default `<nixpkgs>`); this
repository does not pin a nixpkgs revision.
