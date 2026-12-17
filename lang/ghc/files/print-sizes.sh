#!/bin/sh
# Print PLIST SIZE lines for the selected GHC bootstrap tarballs.

set -eu

for file in "$@"; do
	[ -e "$file" ] || continue
	size=$(stat -f %z "$file")
	printf 'SIZE (ghc/%s) = %s\n' "$file" "$size"
done
