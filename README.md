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

- Dependabot bumps `flake.lock` each week. nixpkgs stays on the release branch that `flake.nix` names. This brings in security fixes for haproxy and its closure.
- Each pull request builds the layer and runs `haproxy -vv` from it.
- Each push to `main` that changes `flake.lock`, `flake.nix`, or a `*.patch` file makes a GitHub release with the layer attached. A manual run of the workflow on `main` also makes a release.
- Tags are `v<haproxy version>-<n>`, for example `v3.3.17-1`. `n` starts at 1 for each haproxy version and goes up by one for each new build of that version. A bare `v<haproxy version>` tag from before this scheme counts as `n = 0`.

To move to a new nixpkgs release branch, change `inputs.nixpkgs.url` in `flake.nix` and run `nix flake update nixpkgs`.

Renovate in the consuming repo tracks these releases. It reads the tag as a version with a build number, so `v3.3.17-2` is newer than `v3.3.17-1`.
