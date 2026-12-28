#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
target="$root/hiddify-core/hiddify-sing-box"
patch="$root/patches/aexva-core/0001-mieru-mtu-multiplexing-off.patch"
expected=ab6fea6500d0a37d49c090830e2a487c9cd98986
actual="$(git -C "$target" rev-parse HEAD)"
[[ "$actual" == "$expected" ]] || { echo "Unexpected sing-box revision: $actual" >&2; exit 1; }
if git -C "$target" apply --reverse --check "$patch" >/dev/null 2>&1; then
  echo 'AEXVA Mieru patch already applied'
else
  git -C "$target" apply --check "$patch"
  git -C "$target" apply "$patch"
  echo 'AEXVA Mieru patch applied'
fi
