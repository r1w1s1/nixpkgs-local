# tmux 3.8 — Mouse Autoscroll Fixes

Two source patches for tmux-owned mouse selection in copy mode. The Nix recipe
extends the existing package's patch list; it does not pin the tmux version.

## Bugs and patch order

Apply these patches to tmux 3.8 in this order, as listed in `package.nix`:

1. `fix-vi-mouse-autoscroll.patch` — [upstream #5667](https://github.com/tmux/tmux/pull/5667).
   Vi-mode scrolling anchors the cursor to its history line, disrupting edge
   selection and autoscroll. Skip that adjustment while dragging.
2. `fix-mouse-drag-autoscroll.patch` — [upstream #5982](https://github.com/tmux/tmux/pull/5982).
   Horizontal edge motion can cancel an active scroll timer without rearming it.
   Preserve the pending timer and its deadline without changing when scrolling starts.

## NixOS

Use a nixpkgs revision providing tmux 3.8. Keep this directory as `./tmux` beside
your NixOS configuration and merge the following into it:

```nix
environment.systemPackages = [ (pkgs.callPackage ./tmux/package.nix {}) ];
```

Build separately from this directory before integrating or activating:

```sh
nix-build -E 'with import <nixpkgs> {}; callPackage ./package.nix {}'
./result/bin/tmux -V
```

Use `sudo nixos-rebuild build`, then review before `sudo nixos-rebuild switch`.
Existing tmux servers keep their old binary; preserve work before replacing them.

## Other systems

From an unpacked tmux 3.8 release tree, with its build dependencies installed:

```sh
patch -p1 < /path/to/patches/fix-vi-mouse-autoscroll.patch
patch -p1 < /path/to/patches/fix-mouse-drag-autoscroll.patch
./configure && make
```

## Manual reproduction and validation

From a terminal outside tmux, start an isolated server using the built binary:

```sh
TMUX_BIN=./result/bin/tmux # Use ./tmux for the non-Nix build.
tmp=$(mktemp -d)
t() { TMUX_TMPDIR="$tmp" "$TMUX_BIN" -L mouse-debug -f /dev/null "$@"; }
t new-session -d -s autoscroll
t set -g mouse on
t set -g status off
t set -w mode-keys vi
t attach -t autoscroll
```

Inside it, run `awk 'BEGIN { for (i=1; i<=2000; i++) printf "%04d %070d\n", i, 0 }'`.
Drag upward to the first text row and hold: scrolling should continue. While
holding the button, move horizontally along that row within the printed text,
then stop moving: scrolling should continue until the history boundary.
Use `Ctrl+b [` and Page Up to enter history; repeat at the last row. Release stops scrolling.
Repeat in emacs mode (`Ctrl+b :`, then `set-window-option mode-keys emacs`).
Short lines can mask the horizontal-motion bug.
Detach with Ctrl+b d, then run `t kill-server; rm -r "$tmp"` in the original shell.

## Verified results and removal

The unchanged upstream regression fails before the timer fix and passes after it
(three focused runs); the existing selection-scroll control also passes.
The edge/mode/line-length matrix passed 24/24 trials; the 3.8 backport was manually
validated. The earlier full suite recorded 370 passes and 10 failures per build;
follow-up checks identified harness, missing-PNG-support and shell-title issues.
Custom emacs release bindings retaining copy mode may keep autoscrolling.

### tmux 3.8a release check

Neither fix is included in the upstream 3.8a release tarball. Both patches pass
`patch --dry-run --batch --forward -p1` against its unchanged source, with only
line offsets. This is a source/applicability check, not a build or runtime test.
Evidence: `/home/r1w1s1/projects/pi-projects/tmux-3.8a-patch-check/`
contains the release archive and extracted source. Release:
https://github.com/tmux/tmux/releases/tag/3.8a.

Keep both patches. Before moving this override to nixpkgs providing 3.8a, build
it and repeat the manual edge/mode checks above.

Remove each patch once an equivalent fix is packaged; drop the override once both
are included. Verify both edges/modes; a newer version number alone is insufficient.
