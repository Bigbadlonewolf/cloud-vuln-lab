#!/usr/bin/env bash
# Opens all scanner pages through IAP. Leave it running. Ctrl + C closes everything.
. "$HOME/lab.env"
command -v socat >/dev/null || sudo apt-get install -y socat >/dev/null 2>&1
trap 'trap - EXIT; kill 0' EXIT INT TERM
open_one() { # SERVER REMOTE_PORT PREVIEW_PORT
  while true; do
    gcloud compute start-iap-tunnel "$1" "$2" --local-host-port="localhost:$2" --zone=us-central1-a --project="$LAB" >/dev/null 2>&1
    sleep 5
  done &
  socat "TCP-LISTEN:$3,fork,reuseaddr" "OPENSSL:localhost:$2,verify=0" 2>/dev/null &
}
open_one scanner-1 8834 8080
open_one scanner-2 3780 8081
open_one scanner-1 9392 8082
sleep 8
echo "Open. Leave this tab alone. Use Web Preview with these ports:"
echo "  8080 Nessus    8081 Rapid7    8082 OpenVAS"
wait
