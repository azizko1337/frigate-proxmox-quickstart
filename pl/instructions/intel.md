# Konfiguracja karty zintegrowanej Intel (iGPU)

## 1. Weryfikacja sprzętu na Host (Proxmox)

1. **Sprawdź czy GPU jest wykrywane:**

   ```bash
   lspci -nnv | grep VGA
   ```

2. **Sprawdź urządzenia renderujące:**

   ```bash
   ls -l /dev/dri
   ```

   _Powinieneś zobaczyć urządzenia takie jak `card0` oraz `renderD128`._

   > **Zanotuj numery Major i Minor** dla tych urządzeń.
   > Zwykle wyglądają tak: `crw-rw---- 1 root video 226, 0` (226 to Major, 0 to Minor).
   > Przykładowo `card0` to `226:0`, a `renderD128` to `226:128`.

## 2. Uprawnienia (Udev Rules)

Aby kontener miał dostęp do urządzenia, musimy nadać mu odpowiednie uprawnienia. Najprostsza i skuteczna metoda to ustawienie przywilejów `666` dla urządzenia renderującego.

1. **Tymczasowa zmiana (działa do restartu):**

   ```bash
   chmod 666 /dev/dri/renderD128
   ```

2. **Trwała konfiguracja (Udev):**
   Utwórz plik `/etc/udev/rules.d/99-intel-chmod666.rules`:
   ```bash
   KERNEL=="renderD128", MODE="0666"
   ```
   _Dzięki temu po restarcie uprawnienia zostaną automatycznie przywrócone._

## 3. Konfiguracja Kontenera (LXC Config)

Musimy "przepuścić" urządzenia z Hosta do Kontenera edytując plik konfiguracyjny LXC.

1. **Znajdź ID swojego kontenera.**
2. **Edytuj plik konfiguracyjny:**
   ```bash
   nano /etc/pve/lxc/<ID_KONTENERA>.conf
   ```
3. **Dodaj poniższe linie na końcu pliku:**
   _(Upewnij się, że numery 226:0 i 226:128 zgadzają się z tymi z kroku 1)_

   ```properties
   # Zezwolenie na dostęp do urządzeń (Major:Minor)
   lxc.cgroup2.devices.allow: c 226:0 rwm
   lxc.cgroup2.devices.allow: c 226:128 rwm

   # Wykonanie montowania (bind mounts)
   lxc.mount.entry: /dev/dri/renderD128 dev/dri/renderD128 none bind,optional,create=file 0, 0
   lxc.mount.entry: /dev/dri dev/dri none bind,optional,create=dir
   ```

## 4. Weryfikacja sterowników (Opcjonalnie)

Jeśli chcesz mieć pewność, że sterowniki są obecne na Hoście (choć dla passtrough kluczowe są sterowniki wewnątrz kontenera/dockera, host musi tylko widzieć urządzenie):

```bash
apt install vainfo
vainfo
```

_Powinieneś zobaczyć listę obsługiwanych profili kodeków wideo._

---

**Źródło:** [Github Discussions](https://github.com/blakeblackshear/frigate/discussions/5773)

---

[< Instrukcje](../instructions.md)
