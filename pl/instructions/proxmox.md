# Proxmox VE & Kontenery

## Tworzenie kontenerów Proxmox

1. **Utwórz kontener Frigate skryptem**
   - `./creating/create_debian_privileged_lxc_1.sh`
     > [!IMPORTANT]
     > Sprawdź czy STORAGE w skrypcie zgadza się z konfiguracją Proxmox.
   - Sprawdź (i w razie potrzeby skonfiguruj) połączenie z siecią.

2. **Uruchom docker z frigate na utworzonym LXC:**
   - `./install_frigate_2.sh`

3. **Zainstaluj Home Assistant (HA)**
   - Skorzystaj z Proxmox Helper Scripts:
   - `https://community-scripts.github.io/ProxmoxVE/scripts?id=haos-vm`

---

[< Instrukcje](../instructions.md)
