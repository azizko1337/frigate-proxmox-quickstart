#!/bin/bash
set -e

VMID=1050
HOSTNAME="frigate"
STORAGE="local-zfs"
MEMORY=4096
CORES=4
BRIDGE="vmbr0"
PASSWORD="@iue123456"

echo "Aktualizacja listy template..."
pveam update

echo "Sprawdzam, czy template Debian 12 istnieje..."
TEMPLATE=$(pveam available | grep debian-12-standard_12.12-1_amd64.tar.zst | awk '{print $2}')

if [ -z "$TEMPLATE" ]; then
    echo "Nie znaleziono template Debian 12 w repozytorium Proxmoxa!"
    exit 1
fi

echo "Pobieram: $TEMPLATE"
pveam download local $TEMPLATE

TEMPLATE_PATH="/var/lib/vz/template/cache/${TEMPLATE##*/}"

echo "Tworzenie PRZYWILEJOWANEGO kontenera LXC pod Docker/Frigate..."
pct create $VMID $TEMPLATE_PATH \
    -hostname $HOSTNAME \
    -storage $STORAGE \
    -memory $MEMORY \
    -cores $CORES \
    -net0 name=eth0,bridge=$BRIDGE,ip=dhcp \
    -password $PASSWORD \
    -features nesting=1,keyctl=1 \
    -unprivileged 0

# Poluzowanie zabezpieczeń dla Dockera w LXC (dopisz do configu CT)
CONFIG="/etc/pve/lxc/${VMID}.conf"
echo "Aktualizuję $CONFIG"
add_conf() {
  local line="$1"
  grep -qF -- "$line" "$CONFIG" || echo "$line" >> "$CONFIG"
}
#loosen security settings
add_conf "lxc.cap.drop:"
add_conf "lxc.cgroup2.devices.allow: a"
#bug fix for issue: https://github.com/opencontainers/runc/issues/4968#issuecomment-3503030152
add_conf "lxc.apparmor.profile: unconfined" 
add_conf "lxc.mount.entry: /dev/null sys/module/apparmor/parameters/enabled none bind 0 0"

pct start $VMID
echo "Gotowe! Kontener Debian 12 uruchomiony."
