# Scanners are normal, fully updated Ubuntu servers. Nothing vulnerable goes on them.
MD=http://metadata.google.internal/computeMetadata/v1

prepare_apt() { # replaces the version used for the old target servers
  local _
  for _ in $(seq 60); do pgrep -x 'apt|apt-get|dpkg' >/dev/null || break; sleep 5; done
  apt-get update
  get ca-certificates curl jq
}

read_secret() { # NAME -> prints this scanner's own admin password
  local project token pw _
  project=$(curl -sf -H 'Metadata-Flavor: Google' "$MD/project/project-id")
  for _ in $(seq 20); do
    token=$(curl -sf -H 'Metadata-Flavor: Google' "$MD/instance/service-accounts/default/token" | jq -r .access_token)
    pw=$(curl -sf -H "Authorization: Bearer $token" "https://secretmanager.googleapis.com/v1/projects/$project/secrets/$1/versions/latest:access" | jq -r .payload.data | base64 -d)
    [ -n "$pw" ] && { printf '%s' "$pw"; return 0; }
    sleep 15
  done
  return 1
}

wait_port() { # PORT TRIES -> waits up to TRIES x 10 seconds
  local _
  for _ in $(seq "$2"); do listening "$1" && return 0; sleep 10; done
  return 1
}
