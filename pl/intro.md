# Wnioski i Rekomendacje

Poniższe repozytorium stanowi zbiór praktycznych wytycznych, powstałych na bazie badań przeprowadzonych w ramach pracy inżynierskiej. Celem nie jest powielanie dokumentacji technicznej Frigate, lecz wskazanie optymalnych ścieżek doboru sprzętu i konfiguracji dla domowego systemu monitoringu.

Kluczowe pytania, na które odpowiadają zgromadzone tu materiały:

- Czy stanardowy komputer klasy PC wystarczy do obsługi monitoringu AI?
- Kiedy warto zainwestować w kartę graficzną NVIDIA?
- Jak liczba kamer wpływa na obciążenie systemu?
- Jakie są różnice w wydajności pomiędzy poszczególnymi architekturami modeli RF-DETR i YOLO?

---

## Nawigacja

1. **[Dobór Sprzętu (Hardware Guide)](hardware_guide.md)**

   > Sprawdź rekomendacje sprzętowe i analizę wydajności.

2. **[Instrukcja Instalacji (Instructions)](instructions.md)**

   > Przejdź do instalacji, konfiguracji i uruchomienia systemu.
   - **[Proxmox VE & Kontenery](instructions/proxmox.md)** – Tworzenie kontenerów i instalacja środowiska.
   - **[Konfiguracja Intel (iGPU)](instructions/intel.md)** – Przekazywanie i konfiguracja zintegrowanych układów graficznych.
   - **[Konfiguracja NVIDIA (GPU)](instructions/nvidia.md)** – Instalacja sterowników i obsługa dedykowanych kart graficznych.
   - **[Znane Problemy (Troubleshooting)](instructions/troubleshooting.md)** – Rozwiązywanie typowych problemów.
   - **[Przykłady Konfiguracji](instructions/examples.md)** – Gotowe pliki konfiguracyjne dla różnych scenariuszy.

---

## Ogólne źródła

Repozytorium oparto o dokumentacje techniczne:

- **[Frigate NVR Documentation](https://docs.frigate.video/)** – Oficjalna dokumentacja projektu Frigate.
- **[Proxmox VE Wiki](https://pve.proxmox.com/wiki/Main_Page)** – Baza wiedzy na temat wirtualizacji.
