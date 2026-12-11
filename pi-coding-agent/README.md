# Update Pi

Local package based on nixpkgs' `pi-coding-agent`. This manual workflow updates
only the local recipe; it does not install Pi or activate a NixOS generation.

## What must change

Update **the version and three hashes** in `package.nix`:

| Field | Content verified | How to obtain the hash |
| --- | --- | --- |
| `src.hash` | Pi source tree | Prefetch with `--unpack` |
| `npmDepsHash` | npm dependency cache | Build with `lib.fakeHash`, then use `got:` |
| `modelData.hash` | `pi-ai` npm archive | Prefetch without `--unpack` |

The hashes verify different content and are not interchangeable. Updating
`version` changes both download URLs, but does not recalculate any hashes.
The `outputHash` in the `npmDeps` override references `npmDepsHash`; it is not
a fourth hash to calculate. Leave that override in place.

## 1. Choose the version

Run all commands below from this directory, in the same shell:

```sh
cd ~/projects/personal/nixpkgs-local/pi-coding-agent
version=1.9.1
```

Replace `1.9.1` with the desired release, without the leading `v`.
This shell variable is only for the download commands: it does **not** edit
`package.nix`.

## 2. Update the version in the recipe

Open `package.nix`, change its version, and save it:

```nix
version = "1.9.1";
```

Use the same version you chose in step 1. The source tag and model data URL
already reference `finalAttrs.version`; do not hardcode a separate version there.

## 3. Obtain and update the first hash: `src.hash`

Download and hash the unpacked source tree:

```sh
nix store prefetch-file --json --unpack \
  "https://github.com/earendil-works/pi/archive/refs/tags/v${version}.tar.gz"
```

Find the `hash` field in the JSON output. Copy its complete `sha256-...` value
into the `hash` field **inside `src = fetchFromGitHub { ... };`**, keeping the
quotes, and save the file. Do not copy `storePath`.

`--unpack` is needed because this source fetcher hashes the unpacked tree,
not the downloaded archive itself.

## 4. Prepare the second hash: `npmDepsHash`

Replace the old `npmDepsHash` value with this temporary placeholder and save:

```nix
npmDepsHash = lib.fakeHash;
```

Do not put quotes around `lib.fakeHash`. Keep `lib,` in the function arguments
at the top of `package.nix`. The name is `lib.fakeHash`, not `lib.hash`.

Do not build yet. First prepare the third hash below, so both downloads refer
to the chosen release before Nix generates the npm dependency cache.

## 5. Obtain and update the third hash: `modelData.hash`

Download and hash the npm archive as a file:

```sh
nix store prefetch-file --json \
  "https://registry.npmjs.org/@earendil-works/pi-ai/-/pi-ai-${version}.tgz"
```

Copy this command's `hash` value into the `hash` field **inside
`modelData = fetchurl { ... };`**, keeping the quotes, and save the file.
Do not use `--unpack`: `fetchurl` verifies the archive's bytes.

The recipe has now been prepared in file order: `version`, `src.hash`,
`npmDepsHash` (placeholder), then `modelData.hash`.

## 6. Build to replace the temporary npm hash

Build the local recipe:

```sh
nix-build -E 'with import <nixpkgs> {}; callPackage ./package.nix {}'
```

At this step, a hash mismatch for **`pi-coding-agent-<version>-npm-deps`** is
expected. Nix generates the dependency cache, then rejects it because the
placeholder does not match. Look for:

```text
specified: sha256-...
   got:    sha256-...
```

- `specified`: the expected hash declared by the recipe (here, the placeholder).
- `got`: the hash Nix calculated for the generated dependency cache.

Replace `lib.fakeHash` in **`npmDepsHash`** with the complete value from `got:`,
this time in quotes, and save. The final assignment must have this form,
using the actual hash rather than the abbreviated example:

```nix
npmDepsHash = "sha256-...";
```

Only use the `got:` value from the `npm-deps` mismatch for this field. If a
different derivation fails, identify it using the troubleshooting table below.

## 7. Build again and verify

Run the same build command again:

```sh
nix-build -E 'with import <nixpkgs> {}; callPackage ./package.nix {}'
```

After it succeeds, check the executable:

```sh
./result/bin/pi --version
```

The reported version must match the chosen release. Review your changes:

```sh
git diff -- package.nix
git diff --check
```

Confirm that the version and all three hashes were reviewed, no `lib.fakeHash`
placeholder remains, and unrelated recipe settings were preserved. A successful
prefetch is not a successful build; a version check is not an interactive test.

## Reading hash errors

Identify the failing derivation **before** deciding which field to investigate:

| Name in the error | Field to investigate |
| --- | --- |
| `…-source.drv` | Usually `src.hash`; confirm it belongs to Pi's source fetcher |
| `pi-ai-<version>.tgz.drv` | `modelData.hash` |
| `pi-coding-agent-<version>-npm-deps.drv` | `npmDepsHash` |

A hash mismatch means the actual content differs from the declared hash.
Before accepting a new hash, confirm that the URL, release, and downloaded
content are the intended ones. Do not change unrelated hashes or treat
compilation, network, or test failures as hash problems.

`Cannot build ... Reason: 1 dependency failed` is a consequence; find the
preceding error naming the dependency that failed.

If `specified` shows an old hash even though you already saved the new value,
check that you are reading a fresh build log and building this exact local
recipe, not another copy or a previously evaluated derivation.

## Installation and validation status

Building does not install the package system-wide. If your NixOS configuration
already uses this `package.nix`, apply it through your usual rebuild workflow
only after validation.

Previously validated: version 1.9.0 built successfully and passed the `--version`
check. This does not validate later updates. Interactive use has not been tested.
