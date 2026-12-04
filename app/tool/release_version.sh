#!/bin/sh
# Turns a release tag into "<versionName> <versionCode> <folder in R2>".
# v1.2.3 is a real release; test-v1.2.3 publishes to a separate test folder.
set -eu

case $1 in
  v*) name=${1#v}; folder=releases/anidraw ;;
  test-v*) name=${1#test-v}; folder=releases/anidraw-test ;;
  *) name=; folder= ;;
esac
if ! printf '%s' "$name" | grep -Eq '^(0|[1-9][0-9]{0,3})\.(0|[1-9][0-9]?)\.(0|[1-9][0-9]?)$'; then
  echo "Tag harus berbentuk vMAJOR.MINOR.PATCH (minor dan patch 0-99), bukan: $1" >&2
  exit 1
fi

IFS=. read -r major minor patch <<VERSION
$name
VERSION
code=$((major * 10000 + minor * 100 + patch))
if [ "$code" -eq 0 ]; then
  echo "Versi 0.0.0 tidak bisa dirilis" >&2
  exit 1
fi
echo "$name $code $folder"
