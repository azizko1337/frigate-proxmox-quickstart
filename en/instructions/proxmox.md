# Proxmox VE & Containers

## Creating Proxmox Containers

1. **Create a Frigate container using the script**
   - `./creating/create_debian_privileged_lxc_1.sh`
     > [!IMPORTANT]
     > Verify that STORAGE in the script matches your Proxmox configuration.
   - Check (and configure if necessary) the network connection.

2. **Run Docker with Frigate on the created LXC:**
   - `./install_frigate_2.sh`

3. **Install Home Assistant (HA)**
   - Use the Proxmox Helper Scripts:
   - `https://community-scripts.github.io/ProxmoxVE/scripts?id=haos-vm`

---

[< Instructions](../instructions.md)
