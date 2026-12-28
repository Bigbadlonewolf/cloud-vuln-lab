#!/usr/bin/env bash
# Run once. Creates the private state bucket and writes the two local settings files.
# Creates no servers and no network.
set -euo pipefail
[ -f "$HOME/lab.env" ] && . "$HOME/lab.env"
: "${LAB:?LAB is not set. Run: . ~/lab.env}"

ADMIN=$(gcloud config get-value account 2>/dev/null)
case "$ADMIN" in
  *@bigbadlonewolf.com) ;;
  *) echo "STOP: signed in as the wrong account. Use the bigbadlonewolf.com account."; exit 1 ;;
esac

BUCKET="${LAB}-tfstate"
TF="$(cd "$(dirname "$0")/../terraform" && pwd)"

gcloud services enable storage.googleapis.com cloudresourcemanager.googleapis.com --project="$LAB"

if gcloud storage buckets describe "gs://$BUCKET" --project="$LAB" >/dev/null 2>&1; then
  echo "Bucket already exists"
else
  gcloud storage buckets create "gs://$BUCKET" --project="$LAB" --location=us-central1 \
    --uniform-bucket-level-access --public-access-prevention
fi
gcloud storage buckets update "gs://$BUCKET" --versioning

printf 'project_id  = "%s"\nadmin_email = "%s"\n' "$LAB" "$ADMIN" > "$TF/terraform.tfvars"
printf 'bucket = "%s"\n' "$BUCKET" > "$TF/backend.hcl"

echo "--- bucket settings"
gcloud storage buckets describe "gs://$BUCKET" \
  --format="yaml(name,location,public_access_prevention,uniform_bucket_level_access,versioning_enabled)"
echo "--- people with access to this project"
gcloud projects get-iam-policy "$LAB" --flatten="bindings[].members" \
  --filter="bindings.members:user" --format="value(bindings.role,bindings.members)"
echo "--- done"
