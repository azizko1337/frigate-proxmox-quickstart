# Configuration Examples

## Table of Contents

- [Frigate Configurations](#frigate-configurations)
  - [config-full-cpu.yml](#config-full-cpuyml)
  - [config-full-igpu.yml](#config-full-igpuyml)
  - [config-full-nvidia.yml](#config-full-nvidiayml)
  - [config-stream-from-file.yml](#config-stream-from-fileyml)
- [Docker Compose](#docker-compose)
  - [docker-compose-nvidia.yml](#docker-compose-nvidiayml)

The `examples/` directory contains ready-to-use Frigate configurations, providing a good starting point for various use cases.

---

## Frigate Configurations

### config-full-cpu.yml

Full configuration using **CPU** as the object detector (OpenVINO). Contains one example IP camera with a complete feature set: person/car/dog detection, recording, license plate recognition (LPR), and face recognition. Ideal for systems without a dedicated graphics card.

```yaml
detectors:
  ov_0:
    type: openvino
    device: CPU

go2rtc:
  streams:
    brama_main: rtsp://admin:admin@192.168.100.101:554/cam/realmonitor?channel=1&subtype=0
    brama_sub: rtsp://admin:admin@192.168.100.101:554/cam/realmonitor?channel=1&subtype=1

model:
  model_type: yolo-generic
  width: 320
  height: 320
  input_tensor: nchw
  input_dtype: float
  path: /config/model_cache/yolov9-t-320.onnx
  labelmap_path: /labelmap/coco-80.txt

mqtt:
  enabled: true
  host: 10.0.98.184
  user: frigate
  password: frigate

# =======================================================
# GLOBAL
# =======================================================

detect:
  width: 1920
  height: 1080
  fps: 5
  enabled: true

objects:
  track:
    - person
    - car
    - dog

record:
  enabled: true
  retain:
    days: 1
    mode: active_objects

lpr:
  enabled: True
  known_plates:
    Antoni:
      - 'SPI 18608'

face_recognition:
  enabled: true

# =======================================================
# CAMERAS
# =======================================================

cameras:
  brama:
    ffmpeg:
      inputs:
        - path: rtsp://127.0.0.1:8554/brama_main
          roles:
            - detect

version: 0.16-0
```

---

### config-full-igpu.yml

Full configuration using **Intel iGPU** as the detection accelerator (OpenVINO GPU). Identical functionality to the CPU version, but using Intel's integrated graphics for inference acceleration. Recommended for Intel processors with iGPU.

```yaml
detectors:
  ov_0:
    type: openvino
    device: GPU

go2rtc:
  streams:
    brama_main: rtsp://admin:admin@192.168.100.101:554/cam/realmonitor?channel=1&subtype=0
    brama_sub: rtsp://admin:admin@192.168.100.101:554/cam/realmonitor?channel=1&subtype=1

model:
  model_type: yolo-generic
  width: 320
  height: 320
  input_tensor: nchw
  input_dtype: float
  path: /config/model_cache/yolov9-t-320.onnx
  labelmap_path: /labelmap/coco-80.txt

mqtt:
  enabled: true
  host: 10.0.98.184
  user: frigate
  password: frigate

# =======================================================
# GLOBAL
# =======================================================

detect:
  width: 1920
  height: 1080
  fps: 5
  enabled: true

objects:
  track:
    - person
    - car
    - dog

record:
  enabled: true
  retain:
    days: 1
    mode: active_objects

lpr:
  enabled: True
  known_plates:
    Antoni:
      - 'SPI 18608'

face_recognition:
  enabled: true

# =======================================================
# CAMERAS
# =======================================================

cameras:
  brama:
    ffmpeg:
      inputs:
        - path: rtsp://127.0.0.1:8554/brama_main
          roles:
            - detect

version: 0.16-0
```

---

### config-full-nvidia.yml

Full configuration using **NVIDIA graphics card** with TensorRT/ONNX as the detector. Provides the highest detection performance for systems with NVIDIA GPUs. Requires using the `frigate:stable-tensorrt` Docker image.

```yaml
detectors:
  tensorrt:
    type: onnx

go2rtc:
  streams:
    brama_main: rtsp://admin:admin@192.168.100.101:554/cam/realmonitor?channel=1&subtype=0
    brama_sub: rtsp://admin:admin@192.168.100.101:554/cam/realmonitor?channel=1&subtype=1

model:
  model_type: yolo-generic
  width: 320
  height: 320
  input_tensor: nchw
  input_dtype: float
  path: /config/model_cache/yolov9-t-320.onnx
  labelmap_path: /labelmap/coco-80.txt

mqtt:
  enabled: true
  host: 10.0.98.184
  user: frigate
  password: frigate

# =======================================================
# GLOBAL
# =======================================================

detect:
  width: 1920
  height: 1080
  fps: 5
  enabled: true

objects:
  track:
    - person
    - car
    - dog

record:
  enabled: true
  retain:
    days: 1
    mode: active_objects

lpr:
  enabled: True
  known_plates:
    Antoni:
      - 'SPI 18608'

face_recognition:
  enabled: true

# =======================================================
# CAMERAS
# =======================================================

cameras:
  brama:
    ffmpeg:
      inputs:
        - path: rtsp://127.0.0.1:8554/brama_main
          roles:
            - detect

version: 0.16-0
```

---

### config-stream-from-file.yml

Simplified configuration for **testing with video files** instead of RTSP streams. Uses OpenVINO CPU and plays MP4 files in a loop (`-stream_loop -1`). Ideal for testing and debugging without access to real cameras. MQTT disabled.

```yaml
detectors:
  ov_0:
    type: openvino
    device: CPU

model:
  model_type: yolo-generic
  width: 320
  height: 320
  input_tensor: nchw
  input_dtype: float
  path: /config/model_cache/yolov9-t-320.onnx
  labelmap_path: /labelmap/coco-80.txt

mqtt:
  enabled: false

# =======================================================
# GLOBAL
# =======================================================

detect:
  width: 1920
  height: 1080
  fps: 5
  enabled: true

objects:
  track:
    - person
    - car
    - bicycle
    - dog
    - cat
    - bus
    - backpack
    - umbrella

record:
  enabled: true

# =======================================================
# CAMERAS
# =======================================================

cameras:
  cam1:
    ffmpeg:
      inputs:
        - path: /media/probes/cam1_2025-11-06_12-00-00.mp4 #remember to mount the path in docker-compose.yml
          input_args: -re -stream_loop -1 -fflags +genpts
          roles:
            - detect

version: 0.16-0
```

---

## Docker Compose

### docker-compose-nvidia.yml

Docker Compose file for **NVIDIA GPU** configuration. Uses the `frigate:stable-tensorrt` image with full GPU access. Maps ports for UI (5000), RTSP (8554), and WebRTC (8555). Requires NVIDIA Container Toolkit installed.

```yaml
services:
  frigate:
    container_name: frigate
    image: ghcr.io/blakeblackshear/frigate:stable-tensorrt
    privileged: true
    restart: unless-stopped
    shm_size: '512mb'
    ports:
      - '5000:5000'
      - '8554:8554'
      - '8555:8555/tcp'
      - '8555:8555/udp'
    volumes:
      - /etc/localtime:/etc/localtime:ro
      - /opt/frigate/config:/config:rw
      - /opt/frigate/media:/media/frigate:rw
      - /opt/frigate/db:/db:rw
    devices:
      - /dev/dri/renderD128:/dev/dri/renderD128
    deploy:
      resources:
        reservations:
          devices:
            - driver: nvidia
              count: 1
              capabilities: [gpu]
```

---

[< Instructions](../instructions.md)
