#!/usr/bin/env bash
# Finds exact image names and pins them, so every rebuild starts the same. Changes nothing in the cloud.
set -euo pipefail
TF="$(cd "$(dirname "$0")/../terraform" && pwd)"
pick() { gcloud compute images list --project="$1" --no-standard-images --show-deprecated \
  --filter="$2" --sort-by=~creationTimestamp --limit=1 --format="value(name)"; }
D9=$(pick debian-cloud "name~^debian-9-stretch-v")
D11=$(pick debian-cloud "name~^debian-11-bullseye-v")
# The newest Windows image from before the January 2020 update.
WIN=$(pick windows-cloud "name~^windows-server-2019-dc-v AND creationTimestamp<2020-01-01")
[ -n "$D9" ] && [ -n "$D11" ] && [ -n "$WIN" ] || { echo "STOP: image not found. Debian 9: '$D9' Debian 11: '$D11' Windows: '$WIN'"; exit 1; }
printf 'debian9_image  = "%s"\ndebian11_image = "%s"\nwindows_image  = "%s"\n' "$D9" "$D11" "$WIN" > "$TF/images.auto.tfvars"
cat "$TF/images.auto.tfvars"
