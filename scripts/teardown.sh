#!/usr/bin/env bash
# Ends the lab. Use:
#   teardown.sh bundle   pack the code and evidence into one file to download first
#   teardown.sh destroy  delete everything, after you type DELETE
#   teardown.sh prove    show what is left
#   teardown.sh project  delete the whole Google Cloud project, after you type its name
set -uo pipefail
. "$HOME/lab.env"; Z=us-central1-a; E=$HOME/evidence/phase-10; mkdir -p "$E"
prove() {
  date -u
  local k n
  for k in "servers|compute instances list" "disks|compute disks list" "snapshots|compute snapshots list" "networks|compute networks list" "firewall rules|compute firewall-rules list" "addresses|compute addresses list" "routers|compute routers list" "secrets|secrets list"; do
    n=$(gcloud ${k#*|} --project="$LAB" --format="value(name)" 2>/dev/null) || { echo "${k%%|*}: could not read"; continue; }
    echo "${k%%|*}: $(printf '%s' "$n" | grep -c .)$( [ -n "$n" ] && echo " ($(echo $n))")"
  done
}
case "${1:-}" in
bundle)
  cd "$HOME" && tar --exclude='.terraform' --exclude='*.tfstate*' --exclude='*.tfvars' --exclude='*.tfplan' --exclude='backend.hcl' -czf lab-bundle.tgz evidence cloud-vuln-lab/terraform cloud-vuln-lab/scripts &&
    echo "Packed: $(tar -tzf lab-bundle.tgz | wc -l) files, $(du -h lab-bundle.tgz | cut -f1)"
  cloudshell download "$HOME/lab-bundle.tgz" 2>/dev/null || echo "Download it from the three-dot menu: lab-bundle.tgz" ;;
destroy)
  [ -s "$HOME/lab-bundle.tgz" ] || { echo "STOP. Run teardown.sh bundle first."; exit 1; }
  { echo "BEFORE"; prove; } | tee "$E/01-before.txt"
  cd "$HOME/cloud-vuln-lab/terraform" || exit 1; L=$E/02-destroy.txt
  for i in 1 2 3 4 5; do terraform plan -destroy -no-color -out=d.tfplan > "$L" 2>&1 && break; echo "Connection dropped, trying again ($i of 5)"; sleep 20; done
  grep -E "^Plan:|Error:" "$L"; grep -q "^Plan: 0 to add, 0 to change," "$L" || { echo "STOP. Nothing was deleted."; exit 1; }
  read -r -p "Type DELETE to delete all of this for good: " a; [ "$a" = DELETE ] || { echo "Nothing was deleted."; exit 1; }
  terraform apply -no-color d.tfplan 2>&1 | tee -a "$L" | grep -E "Apply complete|Error"
  for s in $(gcloud compute snapshots list --project="$LAB" --format="value(name)" 2>/dev/null); do gcloud compute snapshots delete "$s" --project="$LAB" --quiet 2>&1 | grep -i error; done
  for s in $(gcloud secrets list --project="$LAB" --format="value(name.basename())" 2>/dev/null); do gcloud secrets delete "$s" --project="$LAB" --quiet 2>&1 | grep -i error; done
  { echo "AFTER"; prove; } | tee "$E/03-after.txt" ;;
prove) prove | tee "$E/04-proof.txt" ;;
project)
  read -r -p "Type the project name ($LAB) to delete it: " a; [ "$a" = "$LAB" ] || { echo "Nothing was deleted."; exit 1; }
  gcloud projects delete "$LAB" --quiet 2>&1 | tail -3
  echo "Project state: $(gcloud projects describe "$LAB" --format='value(lifecycleState)' 2>/dev/null)" | tee "$E/05-project.txt" ;;
*) echo "Use: teardown.sh bundle|destroy|prove|project" ;;
esac
