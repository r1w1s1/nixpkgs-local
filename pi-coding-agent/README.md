# Pi coding agent

Local package for Pi 1.8.0 from [earendil-works/pi](https://github.com/earendil-works/pi).

`package.nix` uses `buildNpmPackage` with the coding-agent workspace. It restores
provider model data from the matching `@earendil-works/pi-ai` npm archive and
runs `npm run build:offline`. Runtime workspace dependencies are copied into
the output. The `pi` wrapper adds ripgrep and fd to PATH and defaults
`PI_SKIP_VERSION_CHECK=1` and `PI_TELEMETRY=0` (environment overrides are allowed).
An install check runs `pi --version`.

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
