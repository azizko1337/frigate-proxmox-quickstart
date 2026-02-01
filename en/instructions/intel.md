# Intel Integrated Graphics Configuration (iGPU)

## 1. Hardware Verification on Host (Proxmox)

1. **Check if GPU is detected:**

   ```bash
   lspci -nnv | grep VGA
   ```

2. **Check rendering devices:**

   ```bash
   ls -l /dev/dri
   ```

   _You should see devices like `card0` and `renderD128`._

   > **Note the Major and Minor numbers** for these devices.
   > They usually look like: `crw-rw---- 1 root video 226, 0` (226 is Major, 0 is Minor).
   > For example, `card0` is `226:0`, and `renderD128` is `226:128`.

## 2. Permissions (Udev Rules)

For the container to access the device, we need to grant appropriate permissions. The simplest and most effective method is to set `666` privileges for the rendering device.

1. **Temporary change (works until reboot):**

   ```bash
   chmod 666 /dev/dri/renderD128
   ```

2. **Permanent configuration (Udev):**
   Create file `/etc/udev/rules.d/99-intel-chmod666.rules`:
   ```bash
   KERNEL=="renderD128", MODE="0666"
   ```
   _This will automatically restore permissions after a reboot._

## 3. Container Configuration (LXC Config)

We need to "pass through" devices from the Host to the Container by editing the LXC configuration file.

1. **Find your container ID.**
2. **Edit the configuration file:**
   ```bash
   nano /etc/pve/lxc/<CONTAINER_ID>.conf
   ```
3. **Add the following lines at the end of the file:**
   _(Make sure the numbers 226:0 and 226:128 match those from step 1)_

   ```properties
   # Allow access to devices (Major:Minor)
   lxc.cgroup2.devices.allow: c 226:0 rwm
   lxc.cgroup2.devices.allow: c 226:128 rwm

   # Perform bind mounts
   lxc.mount.entry: /dev/dri/renderD128 dev/dri/renderD128 none bind,optional,create=file 0, 0
   lxc.mount.entry: /dev/dri dev/dri none bind,optional,create=dir
   ```

## 4. Driver Verification (Optional)

If you want to confirm that drivers are present on the Host (although for passthrough, drivers inside the container/docker are key, the host only needs to see the device):

```bash
apt install vainfo
vainfo
```

_You should see a list of supported video codec profiles._

---

**Source:** [Github Discussions](https://github.com/blakeblackshear/frigate/discussions/5773)

---

[< Instructions](../instructions.md)
