#!/bin/sh
# Sign dist/bcalc.bnr and add it to the catalog, if it differs from the newest published release.
# Needs AUT_KEY (author) and CAT_KEY (catalog) in the environment, and `binaric project build --all` done.
set -eu

name=binaric-calc
keys="${KEYS_DIR:-keys}"
bnr=dist/bcalc.bnr

latest=$(ls catalog-src/by-name/*/"$name"/* 2>/dev/null | awk -F/ '{print $NF, $0}' | sort -n | tail -1)
seq=${latest%% *}
file=${latest#* }

# Signing does not change the bundle id, so sign first and read the id back.
id=$(binaric bundle sign "$bnr" --key env:AUT_KEY |
  python3 -I -c 'import json,sys; print(json.load(sys.stdin)["bundle_id"])')

if [ -n "$latest" ] && [ "$(cat "$file")" = "$id" ]; then
  echo "bundle $id is already published as $name@$seq; nothing to do"
  exit 0
fi
next=$(( ${seq:-0} + 1 ))

binaric pkg record "$bnr" --key env:AUT_KEY --name "$name" --seq "$next" \
  --summary "Classic four-function calculator drawn with Copper" -o dist/bcalc.pkg.json
binaric pkg catalog-add catalog-src --record dist/bcalc.pkg.json --bundle "$bnr" \
  --catalog-key env:CAT_KEY --author-trust "$keys/author.bpub.json"
rm -rf docs
binaric pkg catalog-export catalog-src -o docs
touch docs/.nojekyll

# Install it from the exported mirror with only the public keys, so a wrong secret fails here.
fp=$(ls catalog-src/by-name)
check=$(mktemp -d)
binaric pkg get "$fp/$name@$next" --index "file://$PWD/docs" --store "$check/store" \
  --trust "$keys/author.bpub.json" --catalog-trust "$keys/catalog.bpub.json"
rm -rf "$check"
echo "published $name@$next ($id)"
