#!/usr/bin/env bash
# One command each: start, stop, status, check, wait, snapshot, destroy.
set -uo pipefail
[ -f "$HOME/lab.env" ] && . "$HOME/lab.env"
: "${LAB:?LAB is not set. Run: . ~/lab.env}"
ZONE="${ZONE:-us-central1-a}"
TF="$(cd "$(dirname "$0")/../terraform" && pwd)"
G=(--project="$LAB" --zone="$ZONE")
names() { gcloud compute instances list --project="$LAB" --filter="${1:-name:*}" --format="value(name)"; }

results() { # shows only the lines since the last START
  echo "=== $1"
  gcloud compute instances get-serial-port-output "$1" "${G[@]}" 2>/dev/null | tr -d '\r' | grep -oE '(LAB: .*|scansvc: .*)' |
    awk '/LAB: START/ {n=0; delete l} {l[++n]=$0} END {for (i=1;i<=n;i++) if (!seen[l[i]]++) print l[i]}'
}

pick() { # turns "targets", "scanners", names or nothing into a list of servers in the given state
  local state=$1; shift
  [ $# -gt 0 ] || set -- targets scanners
  local w
  for w in "$@"; do
    case "$w" in
      targets)  names "tags.items=target AND status=$state" ;;
      scanners) names "tags.items=scanner AND status=$state" ;;
      *)        names "name=$w AND status=$state" ;;
    esac
  done
}

case "${1:-}" in
  start)  shift; mapfile -t v < <(pick TERMINATED "$@"); if [ ${#v[@]} -gt 0 ]; then gcloud compute instances start "${v[@]}" "${G[@]}"; else echo "Nothing to start"; fi ;;
  stop)   shift; mapfile -t v < <(pick RUNNING "$@"); if [ ${#v[@]} -gt 0 ]; then gcloud compute instances stop "${v[@]}" "${G[@]}"; else echo "Nothing to stop"; fi ;;
  status) gcloud compute instances list --project="$LAB" --format="table(name,status,networkInterfaces[0].networkIP:label=INTERNAL_IP,machineType.basename())" ;;
  check)  # reads the latest setup results from each server's console log
    shift; mapfile -t v < <(pick RUNNING "$@")
    for n in "${v[@]}"; do results "$n"; done ;;
  wait)   # waits up to 20 minutes for the named servers to finish setup
    shift
    for n in "$@"; do
      for _ in $(seq 60); do
        gcloud auth print-access-token >/dev/null 2>&1 || { echo "STOP: Cloud Shell lost its sign-in. The servers carry on. Restart Cloud Shell, then run: lab.sh check"; exit 1; }
        R=$(results "$n")
        grep -qE "LAB: (RESULT|FAIL no internet)" <<<"$R" && grep -q "scansvc: " <<<"$R" && break
        sleep 20
      done
      echo "$R"
    done ;;
  snapshot) # clean copies, taken with the servers stopped
    mapfile -t v < <(names "tags.items=target")
    [ -z "$(names "tags.items=target AND status=RUNNING")" ] || { echo "Stop the servers first: scripts/lab.sh stop"; exit 1; }
    for n in "${v[@]}"; do gcloud compute snapshots create "clean-$n" --source-disk="$n" --source-disk-zone="$ZONE" --project="$LAB" --storage-location=us-central1; done ;;
  destroy) # Terraform asks you to type yes
    (cd "$TF" && terraform destroy) || exit 1
    mapfile -t s < <(gcloud compute snapshots list --project="$LAB" --filter="name~^clean-" --format="value(name)")
    [ ${#s[@]} -gt 0 ] && gcloud compute snapshots delete "${s[@]}" --project="$LAB"
    echo "Servers left:"; names; echo "The state bucket stays until you delete the project." ;;
  *) echo "Use: lab.sh start|stop|check [targets|scanners|NAME], status, wait NAME, snapshot, destroy"; exit 1 ;;
esac
