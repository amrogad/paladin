#!/bin/sh
# Refreshes the site filter's built-in list from HaGeZi's NSFW list (GPL-3.0). Run it from the repository root
# before a release.
set -e
out=android/app/src/main/res/raw/adult_sites.txt
curl -fsSL https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/wildcard/nsfw-onlydomains.txt -o "$out.new"
# Only plain site names get in; anything else means the format changed, so the old list stays.
if grep -v '^#' "$out.new" | grep -qv '^[a-z0-9.-]*$'; then
  rm "$out.new"
  echo "The list has lines that aren't site names; kept the old one." >&2
  exit 1
fi
mv "$out.new" "$out"
grep -vc '^#' "$out"
