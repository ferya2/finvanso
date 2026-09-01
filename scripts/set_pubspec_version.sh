#!/usr/bin/env bash
set -euo pipefail

# Dipakai semantic-release (plugin @semantic-release/exec) saat prepare.
# Update pubspec.yaml: bagian semver (X.Y.Z) -> versi baru dari semantic-release,
# DAN build number (+N) dinaikkan 1 tiap rilis.
# pubspec.yaml = SATU-SATUNYA sumber versi: CI build langsung dari sini, jadi
# versionName & versionCode di Play ikut nilai ini (tidak ada override run_number).
#
#   ./scripts/set_pubspec_version.sh 1.2.3
#   version: 1.0.0+2  ->  version: 1.2.3+3

VERSION="${1:?Usage: set_pubspec_version.sh <X.Y.Z>}"

CURRENT_LINE="$(grep -E '^version:' pubspec.yaml | head -1)"   # "version: 1.0.0+2"
CURRENT_FULL="${CURRENT_LINE#version: }"                       # "1.0.0+2"
if [[ "$CURRENT_FULL" == *+* ]]; then
  CURRENT_BUILD="${CURRENT_FULL#*+}"          # "2"
  CURRENT_BUILD="${CURRENT_BUILD%%[^0-9]*}"   # buang sisa non-digit kalau ada
else
  CURRENT_BUILD=0
fi
NEXT_BUILD=$(( CURRENT_BUILD + 1 ))
NEWVER="${VERSION}+${NEXT_BUILD}"

if [[ "$OSTYPE" == darwin* ]]; then
  sed -i '' -E "s/^version: .*/version: ${NEWVER}/" pubspec.yaml
else
  sed -i -E "s/^version: .*/version: ${NEWVER}/" pubspec.yaml
fi

echo "pubspec.yaml -> version ${NEWVER}"
grep -E '^version:' pubspec.yaml
