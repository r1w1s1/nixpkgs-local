# iets — pinned PR #818 package

Local recipe for [numtide/iets PR #818](https://github.com/numtide/iets/pull/818),
which adds GitHub/GitLab references to `builtins.getFlake`.

- **Pinned commit:** `7bdefc62fc17a9e692ca07d9967307e3c41d6d80`
- **Source NAR hash:** `sha256-yv1rhW1RYyPKQL1ccno01hQxHDx5TMDYqcschjqAy+w=`
- Reuses upstream's build expressions and pinned Crane dependency.
- No patches required. The source fetch discards references because upstream's
  derivation test fixtures contain literal store paths as data.
- Store package version: `0.3.0-pr818-7bdefc62`; the binary reports `iets 0.3.0`.
- Not installed in the active NixOS system. Native Nix remains the default.

## Build and run

```sh
cd ~/projects/personal/nixpkgs-local/iets
nix-build -E 'with import <nixpkgs> {}; callPackage ./package.nix {}'
./result/bin/iets --version
IETS_NIX_FALLBACK=never IETS_CACHE=0 ./result/bin/iets nix eval --json --expr '1 + 2'
```

Building creates a `result` symlink but does not install the package or replace
native Nix. The recipe does not install the upstream classic-mode wrapper.
Upstream's package expression disables the full test suite; the validation below
consists of successful builds and runtime/equivalence checks.

## Benchmark summary — 2026-12-03

Compared Nix **2.35.6** with the pinned iets build using hyperfine **2.0.0**,
**1 warmup + 5 measured runs**, identical inputs, disabled evaluation caching,
and `IETS_NIX_FALLBACK=never IETS_CACHE=0`. Filesystem and download caches were
warm. Extended synthetic workloads also disabled import-from-derivation.
Peak RSS was measured once separately per command with GNU `time`.

Pinned nixpkgs:
`/nix/store/6qda61dna23b4867ml4k4r6vb2wfn1wi-nixos/nixos`.

| Evaluation workload | Nix mean ± SD (s) | iets mean ± SD (s) | Speedup | Peak RSS Nix / iets (MiB) |
|---|---:|---:|---:|---:|
| Six package derivation paths | 0.535 ± 0.005 | 0.098 ± 0.004 | 5.43× | 205.8 / 225.6 |
| 100 package derivation paths | 1.648 ± 0.042 | 0.217 ± 0.005 | 7.61× | 426.5 / 434.3 |
| Minimal NixOS | 2.500 ± 0.050 | 0.414 ± 0.010 | 6.03× | 649.7 / 671.4 |
| Plasma NixOS | 3.492 ± 0.045 | 0.617 ± 0.048 | 5.66× | 678.5 / 790.5 |
| Actual NixOS configuration | 5.232 ± 0.049 | 0.848 ± 0.014 | 6.17× | 977.0 / 1034.9 |

All outputs were identical, including the actual system derivation path, with
fallback disabled. The actual configuration exercised a remote ai-memory flake;
the original failing `github:numtide/iets/v0.3.0` reference also resolved
identically to Nix. The actual configuration evaluated **6.17× faster**, with
about **5.9% more peak RSS**.

Previous iets 0.3.0 speedups were 5.55× (six packages), 7.47× (100 packages),
6.00× (minimal), and 7.04× (Plasma); the actual configuration was incompatible.
The pinned build's iets times changed by −2.3%, −3.7%, −10.3%, and +10.8%,
respectively. Cross-session variation on a live machine prevents attributing
these changes solely to the PR; the actual configuration had also changed.
These are evaluation results, not build-speed measurements.

Raw benchmark artifacts were intentionally removed after this summary was
recorded. The recipe remains available for future builds.
