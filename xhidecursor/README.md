# xhidecursor

Local package for [astier/xhidecursor](https://github.com/astier/xhidecursor)
1.1.1, an X11 utility that hides the mouse cursor while typing.

`package.nix` builds tag `1.1.1` with Make, pkg-config, X11, Xfixes and Xi,
setting the installation prefix to the Nix output. `default.nix` is a small
`callPackage` entry point that accepts `pkgs` and defaults to `<nixpkgs>`.

## Update

1. Check [upstream tags](https://github.com/astier/xhidecursor/tags).
2. Update both `version` and the separate `src.tag` value.
3. Fetch the unpacked source hash and replace `src.hash`:

   ```sh
   version=1.1.1
   nix store prefetch-file --json --unpack \
     "https://github.com/astier/xhidecursor/archive/refs/tags/${version}.tar.gz"
   ```

4. Review upstream build changes and rebuild.

## Build and validate

Run from this directory:

```sh
nix-build
```

Equivalently, build the recipe directly:

```sh
nix-build -E 'with import <nixpkgs> {}; callPackage ./package.nix {}'
```

Run `./result/bin/xhidecursor` in an X11 session and check cursor behavior
while typing and moving the mouse. This runtime check requires a display.

## NixOS integration

Add the local package to `environment.systemPackages` in `configuration.nix`:

```nix
environment.systemPackages = [
  (pkgs.callPackage /home/r1w1s1/projects/personal/nixpkgs-local/xhidecursor/package.nix { })
];
```

Merge this with the existing package list and apply through your usual NixOS
rebuild workflow. Installation does not start the utility; launch it from your
existing X11 session or window-manager startup configuration.
