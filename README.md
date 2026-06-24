# Weather App — UTS Lab. Pengembangan Aplikasi Mobile

**Nama:** Erick
**NPM:** 2331110
**Kelas:** Sistem Informasi — 5 PSIA
**Mata Kuliah:** Lab. Pengembangan Aplikasi Mobile


Aplikasi Flutter yang menampilkan data cuaca real-time dari **OpenWeather API**, dengan dukungan **offline caching (Hive)**, **search & filter**, dan **error handling** yang ramah pengguna.



## 1. Fitur Utama

- Dashboard cuaca untuk 10 kota default (Batam, Jakarta, Singapore, dst.)
- Search kota dengan debounce 300ms — kota baru otomatis ditambahkan ke cache
- Filter cuaca: Semua / Panas (>25°) / Sejuk (≤25°) / Hujan
- Offline-first: kalau tidak ada internet, aplikasi otomatis menampilkan data terakhir dari cache Hive
- Shimmer loading saat fetch data
- Error handling lengkap dengan UI yang ramah (bukan error code mentah)
- Pull-to-refresh untuk ambil data terbaru



## 2. Tech Stack

| Layer               | Library                                    |

| State Management    | `flutter_riverpod` ^2.5                    |
| Networking          | `dio` ^5.4                                 |
| Local Cache         | `hive` + `hive_flutter`                    |
| Connectivity        | `connectivity_plus` ^6.0                   |
| Loading UI          | `shimmer` ^3.0                             |
| Env Config          | `flutter_dotenv` ^5.1                      |

---

## 3. Struktur Folder

├──main.dart                     # Entry point, init Hive + Riverpod
│
├── models/                         # Data classes (pure Dart, no Flutter imports)
│   └── weather.dart                # Weather model + Hive TypeAdapter
│
├── services/                       # External I/O layer
│   ├── weather_api.dart            # HTTP calls to OpenWeather
│   ├── cache_service.dart          # Hive read/write wrapper
│   └── connectivity_service.dart   # Internet status checker
│
├── providers/                      # Riverpod state orchestration
│   └── weather_provider.dart       # AsyncNotifier + search/filter state
│
├── views/                          # Full screens
│   └── home_view.dart              # Main dashboard
│
├── widgets/                        # Reusable UI components
│   ├── weather_card.dart           # Reusable data card
│   ├── shimmer_loader.dart         # Reusable loading skeleton
│   ├── empty_state_view.dart       # Reusable error/empty state
│   ├── search_bar_widget.dart      # Debounced search input
│   └── filter_chips_row.dart       # Filter chip row
│
└── utils/                          # Cross-cutting helpers
    ├── constants.dart              # App-wide constants
    └── exceptions.dart             # Typed exceptions (AppException sealed class)
```

```

---

## 4. Arsitektur Offline-First

Strategi cache yang digunakan:

1. **Aplikasi start** → `WeatherListNotifier.build()` dipanggil
2. Cek konektivitas via `ConnectivityService`
3. **Jika online**: fetch dari API → simpan ke Hive → return data fresh
4. **Jika offline**: baca dari Hive → return cache
5. **Jika offline DAN cache kosong**: throw `NoInternetException` → UI tampilkan `EmptyStateView.offline()`

Hive dipilih daripada `shared_preferences` karena:
- Menyimpan list of objects lebih natural (tidak perlu serialize manual ke JSON string)
- Performa jauh lebih cepat untuk read/write object
- Type-safe via `TypeAdapter`

Implementasi `TypeAdapter` ditulis manual (tidak pakai `build_runner`) supaya project bisa di-clone dan langsung jalan tanpa generate code.

---

## 5. Error Handling Strategy

Semua error dari layer network dinormalisasi menjadi subtype dari `AppException` (sealed class):

- `NoInternetException` → tidak ada koneksi + timeout
- `CityNotFoundException` → HTTP 404
- `ApiException` → HTTP 5xx atau lainnya
- `UnknownException` → fallback

UI tinggal `switch` / `is` check untuk decide UI yang cocok. Tidak ada string matching atau `e.toString().contains(...)` mentah.

---

