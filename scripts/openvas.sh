#!/usr/bin/env bash
# Runs the final OpenVAS scan from the command line. Use: openvas.sh start|status|results
set -uo pipefail
. "$HOME/lab.env"; E=$HOME/evidence/phase-9; mkdir -p "$E"
NAME="${SCAN_NAME:-06 OpenVAS - final Linux}"
HOSTS="${SCAN_HOSTS:-10.20.2.4,10.20.2.5,10.20.2.6,10.20.2.7,10.20.2.9,10.20.2.10}"

COMMON=$(cat <<'C'
F=/opt/greenbone/compose.yaml
q() { sudo docker compose -f $F exec -T -u postgres pg-gvm psql gvmd -tAc "$1" 2>/dev/null < /dev/null; }
gmp() { sudo docker compose -f $F run --rm --no-deps -T gvm-tools gvm-cli --gmp-username admin --gmp-password "$P" socket --xml "$1" 2>&1 < /dev/null; }
id_of() { grep -oE ' id="[0-9a-f-]{36}"' | head -1 | cut -d'"' -f2; }
state() { case "$1" in 1) echo Done;; 2) echo New;; 3) echo Requested;; 4) echo Running;; 10|11) echo Stopping;; 12) echo Stopped;; 13) echo Interrupted;; *) echo "state $1";; esac; }
C
)
START=$(cat <<'S'
if [ -n "$(q "select 1 from tasks where name = '$NAME' and run_status in (3, 4)")" ]; then echo "Already running."; exit 0; fi
for t in $(q "select uuid from tasks where run_status in (3, 4)"); do
  echo "Stopping: $(q "select name from tasks where uuid = '$t'")"; gmp "<stop_task task_id=\"$t\"/>" >/dev/null
done
for i in $(seq 24); do [ -z "$(q "select 1 from tasks where run_status in (3, 4, 10, 11)")" ] && break; sleep 5; done
CRED=$(q "select uuid from credentials where name = 'scansvc' order by id desc limit 1")
PORTS=$(q "select uuid from port_lists where name = 'All TCP and Nmap top 100 UDP' limit 1")
[ -n "$CRED" ] && [ -n "$PORTS" ] || { echo "STOP. The scan login or port list was not found."; exit 1; }
R=$(gmp "<create_target><name>$NAME $(date +%H%M%S)</name><hosts>$HOSTS</hosts><port_list id=\"$PORTS\"/><ssh_credential id=\"$CRED\"><port>22</port></ssh_credential><smb_credential id=\"$CRED\"/><alive_tests>Consider Alive</alive_tests></create_target>")
T=$(echo "$R" | id_of); [ -n "$T" ] || { echo "STOP. Target not created: $(echo "$R" | tail -2 | cut -c1-300)"; exit 1; }
R=$(gmp "<create_task><name>$NAME</name><config id=\"daba56c8-73ec-11df-a475-002264764cea\"/><target id=\"$T\"/><scanner id=\"08b69003-5fc2-4037-a479-93b440211c73\"/></create_task>")
K=$(echo "$R" | id_of); [ -n "$K" ] || { echo "STOP. Scan not created: $(echo "$R" | tail -2 | cut -c1-300)"; exit 1; }
R=$(gmp "<start_task task_id=\"$K\"/>"); echo "$R" | grep -q 'status="202"' || { echo "STOP. Scan did not start: $(echo "$R" | tail -2 | cut -c1-300)"; exit 1; }
echo "Started: $NAME"; echo "Servers: $HOSTS"
S
)
STATUS=$(cat <<'S'
date
q "select run_status, name from tasks order by id" | while IFS='|' read -r s n; do echo "$(state "$s"): $n"; done
R="(select max(r.id) from reports r join tasks t on r.task = t.id where t.name = '$NAME')"
echo "Servers finished: $(q "select count(*) from report_hosts where report = $R and end_time > 0") of $(echo "$HOSTS" | tr ',' '\n' | wc -l)"
echo "Logins that worked: $(q "select string_agg(distinct host, ' ') from results where report = $R and description ilike 'It was possible to log%'")"
S
)
RESULTS=$(cat <<'S'
R="(select max(r.id) from reports r join tasks t on r.task = t.id where t.name = '$NAME')"
SEV="case when severity >= 9 then '1 Critical' when severity >= 7 then '2 High' when severity >= 4 then '3 Medium' else '4 Low' end"
echo "SCAN $NAME: $(state "$(q "select run_status from tasks where name = '$NAME' order by id desc limit 1")")"
echo "--- confidence 70 and up (server | level | count)"
q "select host, $SEV, count(*) from results where report = $R and severity > 0 and qod >= 70 group by 1, 2 order by 1, 2"
echo "--- planted flaws still reported, any confidence"
q "select distinct r.host, r.qod, left(n.name, 90) from results r join nvts n on n.oid = r.nvt where r.report = $R and r.severity > 0 and n.cve ~ 'CVE-(2017-7494|2019-10149|2018-7600|2021-3156|2022-0543|2021-4034|2021-34527|2020-0601)' order by 1, 2"
echo "--- everything at confidence 70 and up"
q "select distinct r.host, r.port, r.severity, r.qod, left(n.name, 100) from results r join nvts n on n.oid = r.nvt where r.report = $R and r.severity > 0 and r.qod >= 70 order by 1, 3 desc"
echo "--- count under confidence 70"
q "select host, count(*) from results where report = $R and severity > 0 and qod < 70 group by 1 order by 1"
echo "--- end"
S
)
run() { # sends the script on standard input, so nothing secret is on a command line here
  { printf 'P=%q NAME=%q HOSTS=%q\n' "$1" "$NAME" "$HOSTS"; printf '%s\n%s\n' "$COMMON" "$2"; } |
    gcloud compute ssh scanner-1 --project="$LAB" --zone=us-central1-a --tunnel-through-iap --quiet --command='umask 077; X=$(mktemp); cat > $X; bash $X; rm -f $X' 2>/dev/null
}
case "${1:-}" in
  start)   run "$(gcloud secrets versions access latest --secret=openvas-admin --project="$LAB" 2>/dev/null)" "$START" | tee "$E/openvas-start.txt" ;;
  status)  run none "$STATUS" ;;
  results) run none "$RESULTS" | tee "$E/openvas-results-$(date +%H%M).txt" ;;
  *) echo "Use: openvas.sh start|status|results" ;;
esac
