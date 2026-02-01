# Dobór Sprzętu (Hardware Guide)

Na podstawie przeprowadzonych eksperymentów wydajnościowych, sformułowano poniższe rekomendacje dla osób planujących budowę własnego systemu NVR opartego o Frigate. Środowisko testowe symulowało typowe użycie domowe, gdzie na każdą kamerę przypadało średnio **55 osób oraz 8 samochodów na godzinę**.

## 1. Wybór Akceleratora Detekcji

Wydajność detekcji obiektów jest kluczowym parametrem systemu. Badania wykazały następujące zależności dla systemu z 4 kamerami (model _YOLOv9-tiny 320x320px_)

| Typ Akceleratora                   | Średnie Obciążenie CPU | Średnie Obciążenie GPU | RAM     | VRAM      | Komentarz                                                                          |
| :--------------------------------- | :--------------------- | :--------------------- | :------ | :-------- | :--------------------------------------------------------------------------------- |
| **CPU Only** (Intel Core i7-7700)  | ~44%                   | -                      | ~1.9 GB | -         | Możliwe, ale obciąża system. Wystarczające dla małych instalacji.                  |
| **iGPU** (Intel HD 630 / OpenVINO) | ~29%                   | ~40%                   | ~2.1 GB | ~0.6 GB\* | Dobre, ale iGPU może osiągać 100% obciążenia w szczytach. (\*pamięć współdzielona) |
| **NVIDIA GPU** (GTX 1050 Ti)       | **~15%**               | ~22%                   | ~2.8 GB | ~0.6 GB   | Najlepsza wydajność i stabilność. Procesor pozostaje wolny dla innych zadań.       |

## 2. Rekomendacje wg Liczby Kamer

### Małe Instalacje (do 4 kamer)

- **Zalecany sprzęt:** Procesor klasy Intel Core i5/i7 (7. gen lub nowszy).
- **Wnioski:** Wnioskowanie na samym CPU jest wystarczające do stabilnego działania. Nie ma konieczności inwestowania w dedykowane GPU, o ile serwer nie wykonuje innych obciążających zadań.

### Średnie Instalacje (5-8 kamer)

- **Zalecany sprzęt:**
  - Procesor Intel z iGPU (obsługa OpenVINO).
  - Lub budżetowa karta NVIDIA (np. GTX 1050 / T400).
- **Wnioski:** Przy tej liczbie kamer samo CPU może stać się wąskim gardłem. Zalecane jest odciążenie procesora poprzez iGPU lub tanie dedykowane GPU.

### Duże Instalacje (powyżej 8 kamer)

- **Zalecany sprzęt:** Dedykowana karta graficzna NVIDIA (min. 4GB VRAM).
- **Wnioski:** Skalowanie obciążenia jest liniowe. Powyżej 8 kamer dedykowane GPU jest niezbędne do utrzymania płynności detekcji i uniknięcia gubienia klatek (dropped frames).
- **Zasada projektowa:** Należy zachować min. 20% zapasu mocy obliczeniowej GPU.

## 3. Estymacja Wydajności (Wzór)

Maksymalną teoretyczną liczbę klatek na sekundę (FPS), jaką może przetworzyć system, można oszacować znając średni czas wnioskowania ($t_{inference}$) dla danego modelu i sprzętu:

$$ FPS*{max} = \frac{1000}{t*{inference} [ms]} $$

_Przykład:_
Dla karty GTX 1050 Ti i modelu YOLOv9-tiny, średni czas wnioskowania wynosił ok. **12.25 ms**.
$$ FPS\_{max} \approx \frac{1000}{12.25} \approx 81 FPS $$

Oznacza to, że system może obsłużyć łącznie ok. 80 klatek detekcji na sekundę (np. 16 kamer po 5 FPS każda) zanim zacznie pomijać detekcje.

## 4. Wnioski z Badań Eksperymentalnych

Poniżej przedstawiono zsyntezowane wnioski z trzech eksperymentów przeprowadzonych na komputerze klasy PC (i7-7700, 16GB RAM).

### 1. Wnioskowanie na CPU vs GPU

- **Mit:** "Do AI zawsze potrzebujesz potężnej karty graficznej."
- **Fakt:** Dla typowego domu (3-4 kamery), kilkuletni procesor i7 radzi sobie z detekcją (obciążenie ~45%), co czyni go ekonomicznym wyborem na start.
- **Zysk z GPU:** Dedykowana karta graficzna (nawet starsza jak GTX 1050 Ti) drastycznie redukuje narzut na procesorze (z ~45% do ~15%), co jest kluczowe, jeśli ten sam serwer obsługuje również Home Assistant, media serwer (Plex/Jellyfin) czy NAS.

### 2. Granice Skalowalności

- System skaluje się liniowo: dodanie kolejnej kamery zwiększa obciążenie o stałą wartość.
- **Efekt nasycenia:** Po przekroczeniu maksymalnej przepustowości detektora (w eksperymencie: ~80 FPS), system nie ulega awarii, lecz zaczyna "inteligentnie" pomijać klatki detekcji. Jest to bezpieczne zachowanie – system pozostaje stabilny, choć traci na precyzji wykrywania szybko poruszających się obiektów.
- Dla testowanej konfiguracji (GTX 1050 Ti), 8 kamer stanowiło górną granicę wydajności.

### 3. Dobór Modelu: Dzień vs Noc

Porównano dwa popularne modele detekcji: **YOLOv9** (architektura CNN) oraz **RF-DETR** (architektura Transformer).

| Warunki   | Model Preferowany | Obserwacje                                                                                                    |
| :-------- | :---------------- | :------------------------------------------------------------------------------------------------------------ |
| **Dzień** | **YOLOv9**        | Bardzo wysoka skuteczność, szybki, mało fałszywych alarmów.                                                   |
| **Noc**   | **RF-DETR**       | Znacznie lepsza wykrywalność w trudnym oświetleniu. YOLOv9 miał tendencję do "gubienia" obiektów w ciemności. |

> **Rekomendacja:** Jeśli priorytetem jest ochrona nocna, warto rozważyć nowsze modele oparte na Transformerach (jak RF-DETR).

---

[< Wstęp](intro.md)
