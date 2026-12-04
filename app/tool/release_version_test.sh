#!/bin/sh
set -eu
script=$(dirname "$0")/release_version.sh

expect() {
  actual=$(sh "$script" "$1") || { echo "FAIL $1 ditolak"; exit 1; }
  [ "$actual" = "$2" ] || { echo "FAIL $1: '$actual' bukan '$2'"; exit 1; }
}
reject() {
  if sh "$script" "$1" >/dev/null 2>&1; then echo "FAIL $1 diterima"; exit 1; fi
}

expect v1.0.0 "1.0.0 10000"
expect v1.2.3 "1.2.3 10203"
expect v0.1.9 "0.1.9 109"
expect v2.99.99 "2.99.99 29999"
for bad in 1.0.0 v1.0 v1.0.0-beta v1.100.0 v1.0.100 v01.0.0 v1.08.0 v0.0.0 'v1.0.0; id' ''; do
  reject "$bad"
done
echo OK
