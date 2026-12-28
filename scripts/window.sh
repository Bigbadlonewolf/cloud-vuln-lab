#!/usr/bin/env bash
# Opens or closes web access for the weak servers. Use: window.sh open|close
set -uo pipefail
. "$HOME/lab.env"; cd "$HOME/cloud-vuln-lab/terraform" || exit 1
case "${1:-}" in
  open)  V=true;  WANT="Plan: 2 to add, 0 to change, 0 to destroy" ;;
  close) V=false; WANT="Plan: 0 to add, 0 to change, 2 to destroy" ;;
  *) echo "Use: window.sh open|close"; exit 1 ;;
esac
E=$HOME/evidence/phase-8; mkdir -p "$E"; L=$E/window-$1-$(date +%H%M).txt
for i in 1 2 3 4 5; do terraform plan -no-color -var patch_window=$V -out=w.tfplan > "$L" 2>&1 && break; echo "Connection dropped, trying again ($i of 5)"; sleep 20; done
grep -E "will be (created|destroyed)|^Plan:|No changes|Error:" "$L"
if grep -q "^$WANT" "$L"; then terraform apply -no-color w.tfplan 2>&1 | tee -a "$L" | grep -E "Apply complete|Error:"
elif grep -q "No changes" "$L"; then echo "Already $1."
else echo "STOP. Nothing was changed. Expected: $WANT"; fi
