setup_role() {
  local f=Rapid7Setup-Linux64.bin u=https://download2.rapid7.com/download/InsightVM pw
  get locales
  locale-gen en_US.UTF-8 && update-locale LANG=en_US.UTF-8
  mkdir -p /opt/lab-downloads && cd /opt/lab-downloads || return 1
  curl -fsSLO "$u/$f" && curl -fsSLO "$u/$f.sha512sum" || { say "NOTE Rapid7 download failed"; return 1; }
  sha512sum -c "$f.sha512sum" || { say "FAIL Rapid7 checksum does not match. Not installed"; return 1; }
  say "INFO Rapid7 checksum matches"
  chmod +x "$f"
  pw=$(read_secret rapid7-admin) || { say "NOTE could not read the Rapid7 password"; return 1; }
  # Options from Rapid7's own quick install script.
  "./$f" -q -overwrite -Vfirstname=Lab -Vlastname=Simulation -Vcompany=Lab-Simulation \
    -Vusername=labadmin "-Vpassword1=$pw" "-Vpassword2=$pw" \
    '-Vsys.component.typical$Boolean=true' '-Vsys.component.engine$Boolean=false' \
    '-VcommunicationDirectionChoice$Integer=1' '-VrequirePasswordChange$Boolean=false' \
    '-VinitService$Boolean=true' || say "NOTE Rapid7 installer reported an error"
  systemctl enable --now nexposeconsole.service
}

check_role() {
  result R1 "Rapid7 installed" test -d /opt/rapid7/nexpose/nsc
  result R2 "Rapid7 service running" systemctl is-active nexposeconsole.service
  say "INFO waiting for Rapid7's first start, up to 40 minutes"
  wait_port 3780 240
  result R3 "Rapid7 web page listening on 3780" listening 3780
}
