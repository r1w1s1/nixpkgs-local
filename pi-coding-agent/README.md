# Pi coding agent

Local package for Pi 1.8.0 from [earendil-works/pi](https://github.com/earendil-works/pi).

`package.nix` inherits `pkgs.pi-coding-agent` through `overrideAttrs` instead of
copying its full build definition. The supplied nixpkgs provides dependencies,
offline model-data extraction and build hooks, runtime workspace installation,
install checks, metadata and the update script. An install check runs
`pi --version`.

## Local overrides

- Pin version **1.8.0**, its GitHub source hash and its npm dependency hash.
- Supply provider model data from the matching `@earendil-works/pi-ai` npm archive.
- Refresh the inherited `npmDeps` derivation's name, source and output hash.
  In the audited nixpkgs revision, changing `npmDepsHash` with `overrideAttrs`
  alone leaves this precomputed cache on Pi 1.7.0.

Both `postPatch` and `postFixup` are inherited directly. The Jiti hook's source
substitution still matches Pi 1.8.0 and selects a persistent cache under
`$XDG_CACHE_HOME/pi/jiti` (or `~/.cache/pi/jiti`); `JITI_FS_CACHE=false` disables
it. The inherited wrapper adds ripgrep and fd to PATH and defaults
`PI_SKIP_VERSION_CHECK=1`, allowing environment overrides.

There is no local telemetry customization. Pi removed install/update reporting,
its setting and `PI_TELEMETRY` in [1.7.0](https://github.com/earendil-works/pi/releases/tag/v1.7.0);
1.8.0 retains that removal. The separate telemetry libraries used for tracing
are not the removed install/update reporting feature.

## Compatibility with nixpkgs updates

This repository does not pin nixpkgs. The override was compared against revision
`c555305170f8bdcc9d420912c04cdf3d6d61d08c`, which packages Pi 1.7.0. Inherited
packaging changes are not guaranteed to support the locally pinned Pi 1.8.0.
When changing nixpkgs, review its Pi recipe, particularly Node/npm dependencies,
workspace-copy lists, model-data layout and offline build commands.

Review inherited `postPatch` and `postFixup` changes as well as the dependency
cache: confirm `npmDeps` uses the local source and hash, and compatible patch
hooks. The Jiti substitution uses `--replace-fail`, so source changes require
review rather than silently skipping the patch. Build and smoke-test after
nixpkgs updates; successful evaluation alone does not establish compatibility.

## Manual update

Run the commands from this directory. Nix and a working `<nixpkgs>` are required.

1. Choose a version from [upstream releases](https://github.com/earendil-works/pi/releases)
   and set `version` in `package.nix` (without the `v` prefix).
2. Fetch the two archive hashes, using the same version:

   ```sh
   version=1.8.0
   nix store prefetch-file --json --unpack \
     "https://github.com/earendil-works/pi/archive/refs/tags/v${version}.tar.gz"
   nix store prefetch-file --json \
     "https://registry.npmjs.org/@earendil-works/pi-ai/-/pi-ai-${version}.tgz"
   ```

3. Copy the `hash` field from each JSON result into `package.nix`:
   - First command → `src.hash` (unpacked source tree).
   - Second command → `modelData.hash` (archive file, without unpacking).
4. Temporarily set `npmDepsHash = lib.fakeHash;` and run:

   ```sh
   nix-build -E 'with import <nixpkgs> {}; callPackage ./package.nix {}'
   ```

   A hash mismatch for `pi-coding-agent-<version>-npm-deps` is expected.
   Copy its `got: sha256-...` value into `npmDepsHash` as a quoted string,
   replacing `lib.fakeHash`. Other errors must be investigated, not treated
   as hash updates.
5. Run the build and validation commands below again with the real hash.
   Update the version examples in this README too. Review upstream workspace,
   model-data and build-script changes if the existing recipe stops working.

## Build and validate

Run from this directory:

```sh
nix-build -E 'with import <nixpkgs> {}; callPackage ./package.nix {}'
./result/bin/pi --version
```

Launch `./result/bin/pi` for an interactive smoke test; model access may require
provider credentials. Do not store credentials in this repository.

## NixOS integration

Add the local package to `environment.systemPackages` in `configuration.nix`:

```nix
environment.systemPackages = [
  (pkgs.callPackage /home/r1w1s1/projects/personal/nixpkgs-local/pi-coding-agent/package.nix { })
];
```

Merge this with the existing package list. Apply through your usual NixOS
rebuild workflow. To return to upstream, replace the local expression with
`pkgs.pi-coding-agent` when its version and packaging meet your needs.
