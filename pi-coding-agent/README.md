# Pi coding agent

Local package for Pi 1.7.0 from [earendil-works/pi](https://github.com/earendil-works/pi).

`package.nix` uses `buildNpmPackage` with the coding-agent workspace. It restores
provider model data from the matching `@earendil-works/pi-ai` npm archive and
runs `npm run build:offline`. Runtime workspace dependencies are copied into
the output. The `pi` wrapper adds ripgrep and fd to PATH and defaults
`PI_SKIP_VERSION_CHECK=1` and `PI_TELEMETRY=0` (environment overrides are allowed).
An install check runs `pi --version`.

## Update

1. Check [upstream releases](https://github.com/earendil-works/pi/releases).
2. Update `version` and fetch the new source and model-data hashes:

   ```sh
   version=1.7.0
   nix store prefetch-file --json --unpack \
     "https://github.com/earendil-works/pi/archive/refs/tags/v${version}.tar.gz"
   nix store prefetch-file --json \
     "https://registry.npmjs.org/@earendil-works/pi-ai/-/pi-ai-${version}.tgz"
   ```

3. Set `src.hash` to the unpacked hash and `modelData.hash` to the flat file
   hash. Set `npmDepsHash` to `lib.fakeHash`, build once, and replace it with
   the reported actual dependency hash. Rebuild with the real hash.
4. Review upstream changes to workspaces, model data and build scripts.
   The expression also exposes `nix-update-script` with `--custom-dep modelData`.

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
