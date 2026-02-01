# Przykładowe konfiguracje

## Spis treści

- [Konfiguracje Frigate](#konfiguracje-frigate)
  - [config-full-cpu.yml](#config-full-cpuyml)
  - [config-full-igpu.yml](#config-full-igpuyml)
  - [config-full-nvidia.yml](#config-full-nvidiayml)
  - [config-stream-from-file.yml](#config-stream-from-fileyml)
- [Docker Compose](#docker-compose)
  - [docker-compose-nvidia.yml](#docker-compose-nvidiayml)

W katalogu `examples/` znajdują się gotowe konfiguracje Frigate, stanowiące dobry punkt wyjścia dla różnych scenariuszy użycia.

---

## Konfiguracje Frigate

### config-full-cpu.yml

Pełna konfiguracja wykorzystująca **CPU** jako detektor obiektów (OpenVINO). Zawiera jedną przykładową kamerę IP z pełnym zestawem funkcji: detekcja osób/samochodów/psów, nagrywanie, rozpoznawanie tablic rejestracyjnych (LPR) i twarzy. Idealna dla systemów bez dedykowanej karty graficznej.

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

Pełna konfiguracja wykorzystująca **Intel iGPU** jako akcelerator detekcji (OpenVINO GPU). Identyczna funkcjonalność jak wersja CPU, ale z wykorzystaniem zintegrowanego układu graficznego Intel do przyspieszenia inferencji. Zalecana dla procesorów Intel z iGPU.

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

Pełna konfiguracja wykorzystująca **kartę graficzną NVIDIA** z TensorRT/ONNX jako detektor. Zapewnia najwyższą wydajność detekcji dla systemów z GPU NVIDIA. Wymaga użycia obrazu Docker `frigate:stable-tensorrt`.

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

Uproszczona konfiguracja do **testowania z plików wideo** zamiast strumieni RTSP. Używa OpenVINO CPU i odtwarza pliki MP4 w pętli (`-stream_loop -1`). Idealna do testowania i debugowania bez dostępu do rzeczywistych kamer. MQTT wyłączone.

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
        - path: /media/probes/cam1_2025-11-06_12-00-00.mp4 #należy pamiętać o podpięciu ścieżki w docker-compose.yml
          input_args: -re -stream_loop -1 -fflags +genpts
          roles:
            - detect

version: 0.16-0
```

---

## Docker Compose

### docker-compose-nvidia.yml

Plik Docker Compose dla konfiguracji z **GPU NVIDIA**. Używa obrazu `frigate:stable-tensorrt` z pełnym dostępem do GPU. Mapuje porty dla UI (5000), RTSP (8554) i WebRTC (8555). Wymaga zainstalowanego NVIDIA Container Toolkit.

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

[< Instrukcje](../instructions.md)
