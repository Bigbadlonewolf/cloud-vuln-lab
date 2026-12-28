setup_role() {
  pin '2:4.5.8+dfsg-1' samba samba-common samba-common-bin samba-libs samba-dsdb-modules samba-vfs-modules python-samba libwbclient0 libsmbclient smbclient
  pin '1.8.19p1-2.1' sudo
  debian9_sources
  get sudo
  get samba smbclient

  # F3: anyone can write here. F4: SMB signing off.
  mkdir -p /srv/public
  chmod 777 /srv/public
  echo 'Lab simulation. Fake file.' > /srv/public/readme-fake.txt
  cat > /etc/samba/smb.conf <<'C'
[global]
  workgroup = LAB
  server string = Lab file server
  map to guest = Bad User
  server signing = disabled
  log file = /var/log/samba/log.%m
[public]
  path = /srv/public
  browseable = yes
  guest ok = yes
  read only = no
C
  systemctl restart smbd nmbd
}

check_role() {
  sleep 3
  result F1 "Samba 4.5.8+dfsg-1, CVE-2017-7494" is_version samba '2:4.5.8+dfsg-1'
  result F2 "sudo 1.8.19p1-2.1, CVE-2021-3156" is_version sudo '1.8.19p1-2.1'
  result F3 "guest can write to the share" sh -c "echo test > /tmp/lab-write.txt; smbclient -N //localhost/public -c 'put /tmp/lab-write.txt lab-write.txt; del lab-write.txt'"
  result F4 "SMB signing off" sh -c "testparm -s 2>/dev/null | grep -qiE 'server signing = (No|disabled)'"
  result F4b "SMB listening on the network" listening 445
}
