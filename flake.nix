{
  description = "Patched haproxy for OCI layer";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        final = pkgs;
        haproxy = final.haproxy.overrideAttrs (attrs: {
          patches = (if (attrs ? "patches") then attrs.patches else [ ]) ++ [
            ./haproxy_race.patch
          ];
        });
        haproxy_patched = final.runCommand "haproxy-patched-dir"
          {
            closureInfo = final.closureInfo {
              rootPaths = [ haproxy ];
            };
          }
          ''
            mkdir -p layer

            # Copy entire closure preserving nix store paths
            haproxy_path=""
            while read path; do
              mkdir -p "layer/$(dirname "$path")"
              cp -rL "$path" "layer/$path"
              if [[ -f "$path/bin/haproxy" ]]; then
                haproxy_path="$path/bin/haproxy"
              fi
            done < $closureInfo/store-paths

            # Create standard /bin/haproxy symlink
            mkdir -p layer/bin
            ln -s "$haproxy_path" layer/bin/haproxy

            # Fix the file order, times and owners, so the same closure always
            # gives the same bytes. The release job skips a layer that matches
            # the latest release.
            mkdir -p $out
            tar --sort=name --mtime=@1 --owner=0 --group=0 --numeric-owner \
              --format=gnu -cf - -C layer . | gzip -9n >$out/haproxy-layer.tar.gz
          '';
      in
      {
        packages = {
          default = haproxy_patched;
          haproxy-layer = haproxy_patched;
          inherit haproxy;
        };

        apps = {
          default = {
            type = "app";
            program = "${haproxy_patched}/haproxy-layer.tar.gz";
          };
        };
      });
}
