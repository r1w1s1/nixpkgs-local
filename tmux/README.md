# tmux: vi-mode mouse autoscroll fix

Local backport for nixpkgs' tmux 3.8, using `overrideAttrs`. The original
source, version, dependencies, build checks and metadata remain unchanged;
`fix-vi-mouse-autoscroll.patch` is appended to any existing patches.

## Bug and rationale

In vi copy mode, holding a mouse selection at the first or last text row should
continuously scroll and extend the selection without further mouse movement.
Tmux already has a 50 ms drag timer, but 3.8's vi-specific cursor anchoring moves
the selection cursor away from the edge, stopping the timer's scrolling.

The upstream fix skips that anchoring adjustment while a selection is being
dragged. It fixes both directions without changing vi keyboard bindings, mouse
ownership, clipboard handling or wheel scrolling. No plugins are needed.

This affects tmux-owned selections. Fullscreen Pi owns its own selection and
transcript scrolling; this patch does not change Pi's mouse handling.

## Upstream and patch verification

- [PR #5667](https://github.com/tmux/tmux/pull/5667)
- [Underlying report #5601](https://github.com/tmux/tmux/issues/5601)
- [Commit 4d2494dfeef802f3765add433a7c24ac84571137](https://github.com/tmux/tmux/commit/4d2494dfeef802f3765add433a7c24ac84571137)
- [Original commit patch](https://github.com/tmux/tmux/commit/4d2494dfeef802f3765add433a7c24ac84571137.patch)

The commit metadata and diff were checked against GitHub's commit API. The
original downloaded patch has SHA-256:

```text
b6f67bb4b4652b9accbc6a6994f5a4593dc38b74008568d683265f0f8f41cd60
```

The local backport omits only the OpenBSD revision-header hunk: upstream's
parent has revision 1.432, whereas the 3.8 release has 1.431. Both behavioral
hunks are unchanged; the patch summary is adjusted accordingly. It applies
without fuzz, with a one-line offset. The checksum above identifies the
original upstream download, not the adapted local file.

## Build and validate

Run from this directory, using the same nixpkgs as the NixOS configuration:

```sh
nixfmt --check package.nix
nix-build -E 'with import <nixpkgs> {}; callPackage ./package.nix {}'
./result/bin/tmux -V
```

The inherited package install check verifies version 3.8. To inspect the
behavior manually without touching existing sessions or the system clipboard:

```sh
socket_dir=$(mktemp -d /tmp/tmux-autoscroll.XXXXXX)
./result/bin/tmux -S "$socket_dir/socket" -f /dev/null \
  new-session -d -s autoscroll -x 80 -y 24 \
  'i=1; while [ "$i" -le 1000 ]; do printf "line-%04d\n" "$i"; i=$((i+1)); done; exec sleep 600'
./result/bin/tmux -S "$socket_dir/socket" set -g mouse on
./result/bin/tmux -S "$socket_dir/socket" set -w -g mode-keys vi
./result/bin/tmux -S "$socket_dir/socket" set -s set-clipboard off
./result/bin/tmux -S "$socket_dir/socket" set -s copy-command ''
./result/bin/tmux -S "$socket_dir/socket" attach-session -t autoscroll
```

Drag-select upward and hold the pointer on the first text row, keeping the
button pressed. Scrolling should continue while the pointer is stationary.
Repeat at the last text row after scrolling back into history. Do not hold the
pointer on the status bar or outside the pane. Detach with Ctrl+b d, then stop
only this isolated server:

```sh
./result/bin/tmux -S "$socket_dir/socket" kill-server
rmdir "$socket_dir"
```

Automated PTY regression checks against stock and patched 3.8 verified both
edges in vi mode. Over a 0.6-second interval without mouse events, stock scrolled
zero additional lines and the patched build scrolled 12 in each direction.
Mouse release also copied to a private test file and exited copy mode using
`copy-pipe-and-cancel`; the system clipboard was not modified.

## NixOS integration

Following the existing local-package convention, add this binding to the
`let` block in `/etc/nixos/configuration.nix`:

```nix
tmux = pkgs.callPackage /home/r1w1s1/projects/personal/nixpkgs-local/tmux/package.nix { };
```

Keep the existing `tmux` entry in `environment.systemPackages = with pkgs; [...]`.
The lexical binding selects this package without a global overlay.

```sh
sudo nixos-rebuild build
```

Inspect the build before separately approving activation. Building does not
replace an already-running tmux server. Even after activation, existing servers
continue using their original executable; do not kill them or assume attached
clients have upgraded the server. Keep using a separate socket for testing.

## Removal criteria

Remove this override only after the supplied nixpkgs tmux source or patches
include the fix (or an equivalent), and isolated tests pass at both edges with
`mode-keys vi`. A newer version number alone is not sufficient evidence.

Remove the local `tmux` binding from the NixOS configuration, leaving the system
package entry unchanged, then build and validate the stock package before
activation. Do not reapply this patch to a source that already contains it.
