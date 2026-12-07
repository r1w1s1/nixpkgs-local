# Microfetch CPU model normalization

Override of nixpkgs' microfetch to 1.2.3 using the version, source hash, and
cargoHash from [nixpkgs PR #598383](https://github.com/NixOS/nixpkgs/pull/598383).
The allocation-free patch removes embedded
`(R)`, `(TM)`, and `(tm)` markers without changing frequency detection or formatting.
Version 1.2.3 already removes the embedded clock when a replacement frequency is
available; the patch preserves that behavior and the original-clock fallback.

The override retains existing patches and runs the library regression tests.
The version override also works with the system channel's microfetch 1.2.0.

Build only microfetch using the actual system channel:

```sh
nix-build -E 'let pkgs = import <nixpkgs> {}; in pkgs.callPackage ./package.nix {}'
./result/bin/microfetch
```

No NixOS configuration change or rebuild is required. The patch includes tests
for Intel markers, AMD names, embedded-clock handling, and other parentheses.
