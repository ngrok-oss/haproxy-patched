# haproxy-patched
Produces a patched haproxy using nix for consuption as an oci layer.

This patch was submitted to the haproxy mailing list here: www.mail-archive.com/haproxy@formilux.org/msg44503.html mirroring the following commit: https://github.com/jrobsonchase/haproxy/commit/0f040d79ef61b1a3ccf59f4fc123678fcf5c6e32

## Build

```sh
nix build
# result/haproxy-layer.tar.gz
```

The layer holds the full nix closure of haproxy (openssl, pcre2, lua, zlib, glibc) and a `/bin/haproxy` symlink.

## Updates and releases

- nixpkgs follows `nixos-unstable`, so haproxy and its closure roll forward to new versions and security fixes. Hydra moves this branch only after its tests pass.
- Dependabot bumps `flake.lock` each week.
- Each pull request builds the layer and runs `haproxy -vv` from it.
- The layer is reproducible: the same flake inputs give the same bytes. `nix build --rebuild` checks this.
- Each push to `main` that changes `flake.lock`, `flake.nix`, or a `*.patch` file builds the layer. A manual run of the workflow on `main` does the same. The workflow makes a GitHub release with the layer attached only if the layer's sha256 differs from the latest release's layer. So an input bump that does not change haproxy or its closure makes no release.
- Tags are `v<haproxy version>-<n>`, for example `v3.3.17-1`. `n` starts at 1 for each haproxy version and goes up by one for each new build of that version. A bare `v<haproxy version>` tag from before this scheme counts as `n = 0`.

To hold haproxy on one nixpkgs release, set `inputs.nixpkgs.url` in `flake.nix` to a release branch, such as `github:nixos/nixpkgs/release-26.05`, and run `nix flake update nixpkgs`.

Renovate in the consuming repo tracks these releases. It reads the tag as a version with a build number, so `v3.3.17-2` is newer than `v3.3.17-1`.
