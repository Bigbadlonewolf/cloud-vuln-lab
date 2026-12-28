setup_role() {
  pin '7.52-2' drupal7
  pin '1.8.19p1-2.1' sudo
  debian9_sources
  get sudo
  echo 'drupal7 drupal7/dbconfig-install boolean false' | debconf-set-selections
  get apache2 libapache2-mod-php php-sqlite3 php-gd php-xml php-mbstring ssl-cert nullmailer
  get drupal7

  # A small working Drupal site on SQLite, no real content.
  local site=/etc/drupal/7/sites/default db=/var/lib/drupal7/db
  mkdir -p "$db"
  rm -f "$db/lab.sqlite"
  grep -q lab.sqlite "$site/settings.php" || echo "\$databases['default']['default'] = array('driver' => 'sqlite', 'database' => '$db/lab.sqlite', 'prefix' => '');" >> "$site/settings.php"
  local pw; pw=$(openssl rand -hex 16) # throwaway admin password, not kept
  cat > /root/drupal-install.php <<P
<?php
define('DRUPAL_ROOT', '/usr/share/drupal7');
define('MAINTENANCE_MODE', 'install');
chdir(DRUPAL_ROOT);
require_once DRUPAL_ROOT . '/includes/install.core.inc';
install_drupal(array(
  'parameters' => array('profile' => 'minimal', 'locale' => 'en'),
  'forms' => array(
    'install_configure_form' => array(
      'site_name' => 'Lab simulation',
      'site_mail' => 'web@lab.bigbadlonewolf.com',
      'account' => array('name' => 'labadmin', 'mail' => 'web@lab.bigbadlonewolf.com',
        'pass' => array('pass1' => '$pw', 'pass2' => '$pw')),
      'update_status_module' => array(), 'site_default_country' => '', 'date_default_timezone' => 'America/New_York',
      'clean_url' => FALSE,
    ),
  ),
));
P
  php /root/drupal-install.php || say "NOTE Drupal site install reported an error"
  rm -f /root/drupal-install.php
  chown -R www-data:www-data "$db"
  chmod 644 "$site/settings.php"

  # W3: fake file in an open listing. Server status open to everyone.
  mkdir -p /srv/backup
  echo 'Lab simulation. Fake backup file.' > /srv/backup/backup-fake.txt
  cat > /etc/apache2/lab-site.inc <<'C'
DocumentRoot /usr/share/drupal7
<Directory /usr/share/drupal7>
  Options FollowSymLinks
  AllowOverride None
  Require all granted
</Directory>
Alias /backup/ /srv/backup/
<Directory /srv/backup>
  Options Indexes
  Require all granted
</Directory>
<Location /server-status>
  SetHandler server-status
  Require all granted
</Location>
C
  # W4: TLS 1.0 allowed.
  cat > /etc/apache2/sites-available/lab.conf <<'C'
<VirtualHost *:80>
  Include /etc/apache2/lab-site.inc
</VirtualHost>
<VirtualHost *:443>
  Include /etc/apache2/lab-site.inc
  SSLEngine on
  SSLProtocol all -SSLv3
  SSLCertificateFile /etc/ssl/certs/ssl-cert-snakeoil.pem
  SSLCertificateKeyFile /etc/ssl/private/ssl-cert-snakeoil.key
</VirtualHost>
C
  a2enmod ssl status autoindex alias
  a2dissite 000-default
  a2disconf drupal7 2>/dev/null
  a2ensite lab
  systemctl restart apache2
}

check_role() {
  sleep 3
  result W1 "Drupal 7.52-2, CVE-2018-7600" is_version drupal7 '7.52-2'
  result W1b "Drupal site answers" sh -c "curl -sf -m 20 'http://localhost/?q=user/register' | grep -q user-register-form"
  result W2 "sudo 1.8.19p1-2.1, CVE-2021-3156" is_version sudo '1.8.19p1-2.1'
  result W3 "directory listing open" sh -c "curl -s http://localhost/backup/ | grep -q backup-fake.txt"
  result W3b "server status open" sh -c "curl -s http://localhost/server-status | grep -q 'Apache Server Status'"
  result W4 "TLS 1.0 accepted" sh -c "echo | openssl s_client -connect localhost:443 -tls1 2>/dev/null | grep -qE 'Protocol *: TLSv1\$'"
}
