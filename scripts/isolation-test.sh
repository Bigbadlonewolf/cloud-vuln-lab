#!/usr/bin/env bash
# Proves the network isolation with real connections. Changes nothing.
# Needs the three test servers: terraform apply -var="isolation_test=true"
set -uo pipefail
[ -f "$HOME/lab.env" ] && . "$HOME/lab.env"
: "${LAB:?LAB is not set. Run: . ~/lab.env}"
ZONE="${ZONE:-us-central1-a}"
FAILS=0

ip() { gcloud compute instances describe "$1" --project="$LAB" --zone="$ZONE" --format="value(networkInterfaces[0].networkIP)"; }

# try FROM ADDRESS PORT -> OPEN, BLOCKED (no answer), REFUSED (reached, nothing listening) or ERROR
try() {
  local out
  out=$(gcloud compute ssh "$1" --project="$LAB" --zone="$ZONE" --tunnel-through-iap --quiet \
    --command="timeout 6 bash -c '</dev/tcp/$2/$3' 2>/dev/null; echo RC=\$?" 2>/dev/null </dev/null | grep -o 'RC=[0-9]*')
  case "$out" in
    RC=0) echo OPEN ;;
    RC=124) echo BLOCKED ;;
    RC=*) echo REFUSED ;;
    *) echo ERROR ;;
  esac
}

check() { # number, description, expected, actual
  local r=PASS
  [ "$3" = "$4" ] || { r=FAIL; FAILS=$((FAILS + 1)); }
  printf '%-5s %-2s %-44s expected %-8s got %s\n' "$r" "$1" "$2" "$3" "$4"
}

echo "Isolation test, lab simulation"
date -u
echo "project: $LAB"
S=$(ip test-scanner); A=$(ip test-target-a); B=$(ip test-target-b)
echo "scanner $S, target-a $A, target-b $B"
[ -n "$S" ] && [ -n "$A" ] && [ -n "$B" ] || { echo "STOP: test servers not found"; exit 1; }
echo

echo "Should work"
check 1 "scanner to target-a, SSH"            OPEN "$(try test-scanner "$A" 22)"
check 2 "scanner to target-a, other port 8080" OPEN "$(try test-scanner "$A" 8080)"
check 3 "scanner to target-b, SSH"            OPEN "$(try test-scanner "$B" 22)"
check 4 "scanner to internet"                 OPEN "$(try test-scanner 1.1.1.1 443)"
echo "Should be blocked"
check 5 "target-a to scanner, SSH"            BLOCKED "$(try test-target-a "$S" 22)"
check 6 "target-a to target-b, SSH"           BLOCKED "$(try test-target-a "$B" 22)"
check 7 "target-a to internet, HTTPS"         BLOCKED "$(try test-target-a 1.1.1.1 443)"
check 8 "target-a to internet, HTTP"          BLOCKED "$(try test-target-a 1.1.1.1 80)"

if EXT=$(gcloud compute instances list --project="$LAB" --format="value(networkInterfaces[].accessConfigs[].natIP)"); then
  EXT=$(printf '%s' "$EXT" | tr -d '[:space:]')
  check 9 "servers with an external IP" none "${EXT:-none}"
else
  check 9 "servers with an external IP" none ERROR
fi

echo
echo "Firewall log, blocked connections from target-a (can take a minute to appear)"
N=0
for _ in 1 2 3 4 5 6; do
  LOG=$(gcloud logging read "logName=\"projects/$LAB/logs/compute.googleapis.com%2Ffirewall\" AND jsonPayload.disposition=\"DENIED\" AND jsonPayload.connection.src_ip=\"$A\"" \
    --project="$LAB" --freshness=30m --limit=5 \
    --format="value(timestamp,jsonPayload.connection.dest_ip,jsonPayload.connection.dest_port,jsonPayload.rule_details.reference)" 2>/dev/null)
  [ -n "$LOG" ] && { N=1; break; }
  sleep 20
done
echo "${LOG:-no entries yet}"
check 10 "blocked attempts are logged" yes "$([ $N = 1 ] && echo yes || echo no)"

echo
[ "$FAILS" = 0 ] && echo "RESULT: all 10 checks passed" || { echo "RESULT: $FAILS failed. Do not install anything vulnerable."; exit 1; }
