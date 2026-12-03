# sxbar

Local package for [uint23/sxbar](https://github.com/uint23/sxbar) 1.0, a status
bar for Xorg.

`package.nix` builds tag `v1.0` with Make, pkg-config, X11, Xinerama, Xft,
FreeType and Fontconfig. It sets the installation prefix to the Nix output
and replaces `/usr/local/share/sxbarc` in `src/parser.c` with
`$out/share/sxbarc`, so the default configuration is located in the Nix store.

## Update

1. Check [upstream tags](https://github.com/uint23/sxbar/tags).
2. Update `version` and the separate `src.tag` value (currently `v1.0`).
3. Fetch the unpacked source hash and replace `src.hash`:

   ```sh
   version=1.0
   nix store prefetch-file --json --unpack \
     "https://github.com/uint23/sxbar/archive/refs/tags/v${version}.tar.gz"
   ```

4. Build again. Review the configuration-path substitution and dependencies
   against the new source; `--replace-fail` rejects a missing old path.

## Build and validate

Run from this directory:

```sh
nix-build -E 'with import <nixpkgs> {}; callPackage ./package.nix {}'
```

Test `./result/bin/sxbar` in an X11 session using your normal bar configuration.
A successful build alone does not validate display or configuration behavior.

## NixOS integration

Add the local package to `environment.systemPackages` in `configuration.nix`:

```nix
environment.systemPackages = [
  (pkgs.callPackage /home/r1w1s1/projects/personal/nixpkgs-local/sxbar/package.nix { })
];
```

Merge this with the existing package list and apply through your usual NixOS
rebuild workflow. Installation does not start the bar; keep its launch command
in your existing X11 session or window-manager startup configuration.
