GB=/opt/greenbone

install_nessus() {
  dpkg -s nessus >/dev/null 2>&1 && return 0
  local api=https://www.tenable.com/downloads/api/v2/pages/nessus b name sum
  mkdir -p /opt/lab-downloads && cd /opt/lab-downloads || return 1
  for b in ubuntu1604 debian10; do
    curl -fsSL -OJ "$api/files/Nessus-latest-${b}_amd64.deb" && break
  done
  name=$(ls -t -- *.deb 2>/dev/null | head -1)
  [ -n "$name" ] || { say "NOTE Nessus download failed"; return 1; }
  # Compare with the checksum Tenable publishes, when it lists one for this file.
  sum=$(curl -fsSL "$api" | jq -r --arg n "$name" '[.. | objects | select(.file? == $n) | .sha256? // empty] | first // empty')
  if [ -n "$sum" ]; then
    echo "$sum  $name" | sha256sum -c - || { say "FAIL Nessus checksum does not match. Not installed"; return 1; }
    say "INFO Nessus checksum matches ($name)"
  else
    say "NOTE no published checksum found for $name"
  fi
  dpkg -i "$name" && systemctl enable --now nessusd
}

install_openvas() {
  # Greenbone's own containers, with their own compose file.
  get docker.io docker-compose-v2
  systemctl enable --now docker
  mkdir -p "$GB"
  curl -fsSL https://greenbone.github.io/docs/latest/_static/compose.yaml -o "$GB/compose.yaml" || { say "NOTE OpenVAS compose file download failed"; return 1; }
  # The web page listens inside the lab too, so the IAP tunnel can reach it. The firewall allows IAP only.
  sed -i 's/127\.0\.0\.1:9392:9392/9392:9392/' "$GB/compose.yaml"
  for _ in $(seq 10); do
    COMPOSE_PARALLEL_LIMIT=1 docker compose -f "$GB/compose.yaml" pull -q && break
    say "NOTE OpenVAS download interrupted, trying again"; sleep 15
  done
  for _ in 1 2 3 4 5; do # the first start can trip over itself while its folders are being created
    docker compose -f "$GB/compose.yaml" up -d && break
    sleep 15
  done
  # Replace the default admin/admin login before anything else.
  local pw _
  pw=$(read_secret openvas-admin) || { say "NOTE could not read the OpenVAS password"; return 1; }
  for _ in $(seq 60); do
    docker compose -f "$GB/compose.yaml" exec -T -u gvmd gvmd gvmd --user=admin --new-password="$pw" >/dev/null 2>&1 && { touch "$GB/password-set"; break; }
    sleep 10
  done
}

setup_role() {
  install_nessus
  install_openvas
  get ansible python3-winrm
}

check_role() {
  wait_port 8834 30
  result N1 "Nessus installed" dpkg -s nessus
  result N2 "Nessus web page listening on 8834" listening 8834
  wait_port 9392 30
  result O1 "OpenVAS manager container running" sh -c "docker compose -f $GB/compose.yaml ps --status running --services | grep -qx gvmd"
  result O2 "OpenVAS web page listening on 9392" listening 9392
  result O3 "OpenVAS default password replaced" test -e "$GB/password-set"
  result A1 "Ansible installed" env LC_ALL=C.UTF-8 ansible --version
  say "INFO $(dpkg-query -W -f='Nessus ${Version}' nessus 2>/dev/null), $(LC_ALL=C.UTF-8 ansible --version 2>/dev/null | head -1)"
}

# On every later start, bring OpenVAS back up.
[ -e "$LAB_DONE" ] && docker compose -f "$GB/compose.yaml" up -d
