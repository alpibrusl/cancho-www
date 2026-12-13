#!/bin/sh
# The site says what works, and it is the current release. A line saying that something is missing goes stale the day it is built, so it fails here.
#   sh scripts/check_message.sh
set -eu
cd "$(dirname "$0")/.."
if jq -r '.. | strings' data/ecosystem.json | grep -niE 'not yet|not built|nothing is built|never run|still on paper|no benchmark'; then
  echo "check_message: data/ecosystem.json says what is missing (above); say what works, or leave it out" >&2; exit 1
fi
said=$(jq -r .release data/ecosystem.json)
# anonymous, as a visitor sees it; with no network it is a warning, as in check_public.py
tags=$(git ls-remote --tags --refs https://github.com/alpibrusl/cancho 'v[0-9]*' 2>/dev/null) || { echo "warning: could not ask for the latest release"; exit 0; }
last=$(printf '%s\n' "$tags" | sed 's|.*refs/tags/v||' | sort -t. -k1,1n -k2,2n -k3,3n | tail -n 1)
[ "$said" = "$last" ] || { echo "check_message: the site says release $said; the latest is $last" >&2; exit 1; }
echo "check_message: ok, release $said"
