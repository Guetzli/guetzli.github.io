#!/usr/bin/env bash
# Unlocks .secrets/ via git-crypt. Run once per clone; asks for the age passphrase.
set -euo pipefail
cd "$(dirname "$0")/.."
command -v git-crypt >/dev/null || { echo "git-crypt fehlt: sudo apt install git-crypt"; exit 1; }
command -v age >/dev/null || { echo "age fehlt: sudo apt install age"; exit 1; }
[ -f git-crypt-key.age ] || { echo "git-crypt-key.age fehlt, zuerst git pull"; exit 1; }
# Already unlocked when the git-crypt key exists in this clone
if [ -f "$(git rev-parse --git-dir)/git-crypt/keys/default" ]; then echo "Bereits entsperrt."; exit 0; fi
keytmp=$(mktemp)
trap 'rm -f "$keytmp"' EXIT
age -d -o "$keytmp" git-crypt-key.age
git-crypt unlock "$keytmp"
echo "Entsperrt."
