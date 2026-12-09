# Update Pi

Local package based on nixpkgs' `pi-coding-agent`.

1. Enter the directory and choose a version (without `v`):

   ```sh
   cd ~/projects/personal/nixpkgs-local/pi-coding-agent
   version=1.9.0
   ```

2. Fetch the hashes:

   ```sh
   nix store prefetch-file --json --unpack \
     "https://github.com/earendil-works/pi/archive/refs/tags/v${version}.tar.gz"
   nix store prefetch-file --json \
     "https://registry.npmjs.org/@earendil-works/pi-ai/-/pi-ai-${version}.tgz"
   ```

3. Edit `package.nix`:
   - `version`: the chosen version.
   - `src.hash`: the first command's `hash` field.
   - `modelData.hash`: the second command's `hash` field.
   - `npmDepsHash`: temporarily use `lib.fakeHash` (without quotes).
     Keep `lib,` in the arguments at the top of the file.

4. Build:

   ```sh
   nix-build -E 'with import <nixpkgs> {}; callPackage ./package.nix {}'
   ```

   A hash mismatch for `pi-coding-agent-<version>-npm-deps` is expected.
   Replace `lib.fakeHash` with the `sha256-...` value from the `got:` line,
   in quotes. Run the same command again. Investigate other errors instead
   of changing hashes.

5. Verify:

   ```sh
   ./result/bin/pi --version
   ```

Building does not install the package system-wide. If your NixOS configuration
already uses this `package.nix`, apply it through your usual rebuild workflow.

Validated: version 1.9.0 builds successfully and passes the `--version` check.
Interactive use has not been tested.
