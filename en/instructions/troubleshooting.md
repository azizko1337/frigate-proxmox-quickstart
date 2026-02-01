# Known Issues and Warnings

## Model Build Time

> [WARNING]
> Building **RF-DETR-Small** can take over **2 hours** and occupy about **35GB** of disk space.

### Cleaning up Docker after model building

```bash
docker system df
docker builder prune -a
docker system prune -a
```

## FFmpeg Stabilization

> [NOTE]
> It may take around **30 minutes** for `ffmpeg` to stabilize after system startup.

Until then, Frigate logs may show **404** errors about missing streams.

---

[< Instructions](../instructions.md)
