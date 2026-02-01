# Hardware Guide

Based on the performance experiments conducted, the following recommendations have been formulated for those planning to build their own NVR system based on Frigate. The test environment simulated typical home use, where each camera averaged **55 people and 8 cars per hour**.

## 1. Detection Accelerator Selection

Object detection performance is a key system parameter. Research showed the following dependencies for a 4-camera system (model _YOLOv9-tiny 320x320px_)

| Accelerator Type                   | Average CPU Load | Average GPU Load | RAM     | VRAM      | Comment                                                             |
| :--------------------------------- | :--------------- | :--------------- | :------ | :-------- | :------------------------------------------------------------------ |
| **CPU Only** (Intel Core i7-7700)  | ~44%             | -                | ~1.9 GB | -         | Possible, but loads the system. Sufficient for small installations. |
| **iGPU** (Intel HD 630 / OpenVINO) | ~29%             | ~40%             | ~2.1 GB | ~0.6 GB\* | Good, but iGPU may reach 100% load at peaks. (\*shared memory)      |
| **NVIDIA GPU** (GTX 1050 Ti)       | **~15%**         | ~22%             | ~2.8 GB | ~0.6 GB   | Best performance and stability. CPU remains free for other tasks.   |

## 2. Recommendations by Camera Count

### Small Installations (up to 4 cameras)

- **Recommended hardware:** Intel Core i5/i7 class processor (7th gen or newer).
- **Conclusions:** CPU-only inference is sufficient for stable operation. There is no need to invest in a dedicated GPU, as long as the server is not performing other resource-intensive tasks.

### Medium Installations (5-8 cameras)

- **Recommended hardware:**
  - Intel processor with iGPU (OpenVINO support).
  - Or a budget NVIDIA card (e.g., GTX 1050 / T400).
- **Conclusions:** With this number of cameras, the CPU alone may become a bottleneck. It is recommended to offload the processor using iGPU or a cheap dedicated GPU.

### Large Installations (more than 8 cameras)

- **Recommended hardware:** Dedicated NVIDIA graphics card (min. 4GB VRAM).
- **Conclusions:** Load scaling is linear. Above 8 cameras, dedicated GPU is essential to maintain smooth detection and avoid dropped frames.
- **Design principle:** Maintain at least a 20% GPU computing power reserve.

## 3. Performance Estimation (Formula)

The maximum theoretical frames per second (FPS) that a system can process can be estimated knowing the average inference time ($t_{inference}$) for a given model and hardware:

$$ FPS*{max} = \frac{1000}{t*{inference} [ms]} $$

_Example:_
For a GTX 1050 Ti card and YOLOv9-tiny model, the average inference time was about **12.25 ms**.
$$ FPS\_{max} \approx \frac{1000}{12.25} \approx 81 FPS $$

This means the system can handle a total of about 80 detection frames per second (e.g., 16 cameras at 5 FPS each) before it starts skipping detections.

## 4. Conclusions from Experimental Research

Below are synthesized conclusions from three experiments conducted on a desktop PC (i7-7700, 16GB RAM).

### 1. CPU vs GPU Inference

- **Myth:** "For AI, you always need a powerful graphics card."
- **Fact:** For a typical home (3-4 cameras), a few-year-old i7 processor handles detection (load ~45%), making it an economical starting choice.
- **GPU Benefit:** A dedicated graphics card (even an older one like GTX 1050 Ti) drastically reduces processor overhead (from ~45% to ~15%), which is crucial if the same server also runs Home Assistant, media server (Plex/Jellyfin), or NAS.

### 2. Scalability Limits

- The system scales linearly: adding another camera increases load by a constant value.
- **Saturation effect:** After exceeding the maximum detector throughput (in the experiment: ~80 FPS), the system does not crash but starts "intelligently" skipping detection frames. This is safe behavior – the system remains stable, although it loses precision in detecting fast-moving objects.
- For the tested configuration (GTX 1050 Ti), 8 cameras was the upper performance limit.

### 3. Model Selection: Day vs Night

Two popular detection models were compared: **YOLOv9** (CNN architecture) and **RF-DETR** (Transformer architecture).

| Conditions | Preferred Model | Observations                                                                              |
| :--------- | :-------------- | :---------------------------------------------------------------------------------------- |
| **Day**    | **YOLOv9**      | Very high accuracy, fast, few false alarms.                                               |
| **Night**  | **RF-DETR**     | Much better detection in difficult lighting. YOLOv9 tended to "lose" objects in the dark. |

> **Recommendation:** If nighttime protection is a priority, consider newer Transformer-based models (like RF-DETR).

---

[< Introduction](intro.md)
