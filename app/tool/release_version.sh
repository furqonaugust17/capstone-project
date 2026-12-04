#!/bin/sh
# Turns a release tag (v1.2.3) into "<versionName> <versionCode>".
set -eu

name=${1#v}
case $1 in v*) ;; *) name= ;; esac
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
echo "$name $code"
