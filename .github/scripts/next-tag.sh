#!/usr/bin/env bash
#
# Print the next release tag for a haproxy version: v<version>-<n>.
#
# A nixpkgs bump can change the closure (openssl, pcre2, lua) and keep the
# haproxy version. The -<n> suffix gives each such build its own tag. A bare
# v<version> tag from before this scheme counts as build 0.

set -euo pipefail

version=${1:?usage: next-tag.sh <haproxy version>}

last=0
while read -r tag; do
	[[ -z $tag ]] && continue
	build=${tag#"v$version"}
	build=${build#-}
	build=${build:-0}
	[[ $build =~ ^[0-9]+$ ]] || continue
	((build > last)) && last=$build
done < <(git tag -l "v$version" "v$version-*")

echo "v$version-$((last + 1))"
