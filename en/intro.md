# Conclusions and Recommendations

This repository is a collection of practical guidelines based on research conducted as part of an engineering thesis. The goal is not to duplicate Frigate's technical documentation, but to provide optimal paths for hardware selection and configuration for a home surveillance system.

Key questions addressed by the materials gathered here:

- Is a standard desktop PC sufficient to run AI monitoring?
- When is it worth investing in an NVIDIA graphics card?
- How does the number of cameras affect system load?
- What are the performance differences between RF-DETR and YOLO model architectures?

---

## Navigation

1. **[Hardware Guide](hardware_guide.md)**

   > Check hardware recommendations and performance analysis.

2. **[Installation Instructions](instructions.md)**

   > Proceed to installation, configuration, and system startup.
   - **[Proxmox VE & Containers](instructions/proxmox.md)** – Creating containers and environment setup.
   - **[Intel Configuration (iGPU)](instructions/intel.md)** – Passthrough and configuration of integrated graphics.
   - **[NVIDIA Configuration (GPU)](instructions/nvidia.md)** – Driver installation and dedicated graphics card support.
   - **[Troubleshooting](instructions/troubleshooting.md)** – Solving common problems.
   - **[Configuration Examples](instructions/examples.md)** – Ready-to-use configuration files for various scenarios.

---

## General Sources

This repository is based on technical documentation:

- **[Frigate NVR Documentation](https://docs.frigate.video/)** – Official Frigate project documentation.
- **[Proxmox VE Wiki](https://pve.proxmox.com/wiki/Main_Page)** – Knowledge base on virtualization.
