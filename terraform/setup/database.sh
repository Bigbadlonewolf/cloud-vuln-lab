setup_role() {
  pin '5:6.0.16-1+deb11u1' redis redis-server redis-tools
  pin '0.105-31' policykit-1 libpolkit-agent-1-0 libpolkit-gobject-1-0
  # 2021 snapshot for what we plant. Final 2026 updates for everything else.
  use_sources <<L
$SNAP/debian/20211201T000000Z bullseye
$SNAP/debian-security/20211201T000000Z bullseye-security
$SNAP/debian/20260830T000000Z bullseye
$SNAP/debian-security/20260830T000000Z bullseye-security
L
  get policykit-1
  get redis-server mariadb-server
  # X1: fully patched, but its version number looks old. Tests for false positives.
  get openssh-server

  # D3: Redis on the network with no password.
  sed -i -E 's/^bind .*/bind 0.0.0.0/; s/^protected-mode .*/protected-mode no/' /etc/redis/redis.conf
  systemctl restart redis-server

  # D4 and D5: weak admin password on purpose, reachable without encryption. Fake data.
  printf '[mysqld]\nbind-address = 0.0.0.0\n' > /etc/mysql/mariadb.conf.d/99-lab.cnf
  systemctl restart mariadb
  mysql <<'Q'
CREATE DATABASE IF NOT EXISTS labshop;
CREATE TABLE IF NOT EXISTS labshop.customers (id INT PRIMARY KEY, name VARCHAR(50), note VARCHAR(50));
REPLACE INTO labshop.customers VALUES (1,'Test Person One','fake data'),(2,'Test Person Two','fake data');
CREATE USER IF NOT EXISTS 'labadmin'@'10.20.%' IDENTIFIED BY 'password';
GRANT ALL PRIVILEGES ON *.* TO 'labadmin'@'10.20.%';
FLUSH PRIVILEGES;
Q
}

check_role() {
  sleep 3
  result D1 "Redis 6.0.16-1+deb11u1, CVE-2022-0543" is_version redis-server '5:6.0.16-1+deb11u1'
  result D2 "PolicyKit 0.105-31, CVE-2021-4034" is_version policykit-1 '0.105-31'
  result D3 "Redis needs no password" sh -c "redis-cli ping | grep -q PONG"
  result D3b "Redis listening on the network" listening 6379
  result D4 "weak remote admin account exists" sh -c "mysql -N -e \"SELECT user FROM mysql.user WHERE user='labadmin'\" | grep -q labadmin"
  result D4b "MariaDB listening on the network" listening 3306
  result D5 "MariaDB encryption off" sh -c "mysql -N -e \"SHOW VARIABLES LIKE 'have_ssl'\" | grep -qE 'DISABLED|NO'"
  say "INFO X1 decoy openssh-server $(dpkg-query -W -f='${Version}' openssh-server)"
}
