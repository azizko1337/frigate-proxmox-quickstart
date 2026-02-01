# Znane Problemy i Ostrzeżenia

## Czas budowania modelu

> [UWAGA]
> Budowanie **RF-DETR-Small** może trwać ponad **2 godziny** i zajmować ok. **35GB** miejsca na dysku.

### Czyszczenie dockera po budowaniu modelu

```bash
docker system df
docker builder prune -a
docker system prune -a
```

## Stabilizacja FFmpeg

> [UWAGA]
> Zdarza się, że `ffmpeg` ustabilizuje się dopiero po jakichś **30 minutach** działania systemu.

Do tego czasu w logach Frigate mogą występować błędy **404** o braku strumienia.

---

[< Instrukcje](../instructions.md)
