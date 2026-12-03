# Brave Origin

Local version override of `pkgs.brave-origin` using `overrideAttrs`.

The existing nixpkgs packaging, dependencies, patches and wrappers are preserved.

## Update

### 1. Check the latest release

https://github.com/brave/brave-browser/releases/latest

### 2. Fetch the source hashes

Set the new stable version:

```sh
version=1.100.62
base="https://github.com/brave/brave-browser/releases/download/v${version}"

# x86_64-linux
nix store prefetch-file --json \
  "$base/brave-origin_${version}_amd64.deb" | jq -r '.hash'

# aarch64-linux
nix store prefetch-file --json \
  "$base/brave-origin_${version}_arm64.deb" | jq -r '.hash'

# aarch64-darwin
nix store prefetch-file --json \
  "$base/Brave-Origin-arm64.dmg" | jq -r '.hash'
```

### 3. Update package.nix

- Update `version`.
- Replace the three source hashes.
- Check the URLs if upstream changes the asset names.

### 4. Build and validate

```sh
nixfmt package.nix

nix-build -E 'with import <nixpkgs> {}; callPackage ./package.nix {}'

./result/bin/brave-origin --version
```

### 5. Apply the update

```sh
sudo nixos-rebuild switch
```

Restart Brave and verify the version at `brave://version`.

### 6. Clean up

```sh
rm -f result
sudo nix-collect-garbage
```

## NixOS integration

Add the local package to the `let` block in `configuration.nix`:

```nix
brave-origin =
  pkgs.callPackage /home/r1w1s1/projects/personal/nixpkgs-local/brave-origin/package.nix
    { };
```

Keep `brave-origin` in `environment.systemPackages`.

## Return to upstream

Once nixpkgs provides the same or a newer version, remove the local binding from the `let` block and rebuild the system.

## References

- [Brave releases](https://github.com/brave/brave-browser/releases)
- [Nixpkgs Brave packaging](https://github.com/NixOS/nixpkgs/tree/master/pkgs/applications/networking/browsers/brave)
