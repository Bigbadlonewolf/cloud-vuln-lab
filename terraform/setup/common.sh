#!/bin/bash
# LAB SIMULATION. Installs old software on purpose. Never use on a real network.
export DEBIAN_FRONTEND=noninteractive LC_ALL=C
LAB_DONE=/var/lib/lab-setup.done
SNAP=http://snapshot.debian.org/archive
ARC=http://archive.debian.org
LAB_FAILS=0
say() { echo "LAB: $*"; } # read these lines with: scripts/lab.sh check

wait_for_internet() {
  local _
  for _ in $(seq 40); do curl -s -m 10 -o /dev/null http://archive.debian.org/ && return 0; sleep 15; done
  say "FAIL no internet. Was patch_window true?"; return 1
}

prepare_apt() {
  # Automatic updates would quietly remove what we plant.
  systemctl disable --now unattended-upgrades apt-daily.timer apt-daily-upgrade.timer 2>/dev/null
  local _
  for _ in $(seq 60); do pgrep -x 'apt|apt-get|dpkg' >/dev/null || break; sleep 5; done
  mkdir -p /root/old-sources
  mv /etc/apt/sources.list /etc/apt/sources.list.d/* /root/old-sources/ 2>/dev/null
  printf 'Acquire::Check-Valid-Until "false";\nAcquire::Retries "5";\n' > /etc/apt/apt.conf.d/99lab
  rm -f /etc/apt/preferences.d/lab
}

# Reads "URL SUITE" lines. Tries signed first. Old keys have expired, so it may fall back to unsigned.
use_sources() {
  local lines out; lines=$(cat)
  echo "$lines" | sed 's/^/deb /; s/$/ main/' > /etc/apt/sources.list
  out=$(apt-get update 2>&1); echo "$out"
  if echo "$out" | grep -qE 'EXPKEYSIG|KEYEXPIRED|NO_PUBKEY|not signed|signatures were invalid|signatures couldn'; then
    say "NOTE archive keys have expired, using it without signature checks"
    echo "$lines" | sed 's/^/deb [trusted=yes] /; s/$/ main/' > /etc/apt/sources.list
    apt-get update
  fi
}

pin() { # VERSION PACKAGE...
  local v=$1; shift
  printf 'Package: %s\nPin: version %s\nPin-Priority: 1001\n\n' "$*" "$v" >> /etc/apt/preferences.d/lab
}

get() { apt-get install -y --no-install-recommends --allow-downgrades "$@" || say "NOTE install error: $*"; }

result() { # ID TEXT COMMAND... -> PASS if the command succeeds
  local id=$1 text=$2; shift 2
  if "$@" >/dev/null 2>&1; then say "PASS $id $text"; else say "FAIL $id $text"; LAB_FAILS=$((LAB_FAILS + 1)); fi
}
is_version() { [ "$(dpkg-query -W -f='${db:Status-Abbrev}${Version}' "$1" 2>/dev/null | sed -n 's/^ii *//p')" = "$2" ]; }
listening() { ss -ltn | awk '{print $4}' | grep -qE "^(0\.0\.0\.0|\*|\[::\]|::):$1\$"; }

debian9_sources() {
  # The image already has the last security updates, so their archive must be listed too.
  # Without it, new packages cannot match the libraries already installed.
  use_sources <<L
$ARC/debian stretch
$ARC/debian-security stretch/updates
$SNAP/debian/20170515T000000Z stretch
$SNAP/debian/20170620T000000Z stretch
$SNAP/debian-security/20180301T000000Z stretch/updates
L
}
