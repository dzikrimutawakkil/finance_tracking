# Dompet Rencana 2027

**Dompet Rencana 2027** adalah aplikasi manajemen keuangan pribadi (personal finance tracker) berbasis Flutter yang dirancang dengan pendekatan **offline-first**. Aplikasi ini membantu Anda mencatat pengeluaran, mengelola tabungan/spare, dan melacak transaksi harian dengan antarmuka yang intuitif dan responsif.

## ✨ Fitur Utama

### 💸 Manajemen Pengeluaran (Expense)
- **Budget Category**: Buat dan kelola kategori pengeluaran bulanan dengan limit/pagu masing-masing
- **Visual Progress**: Progress bar real-time menunjukkan persentase penggunaan budget per kategori
- **Over-budget Alert**: Indikator visual (merah) saat pengeluaran melebihi pagu
- **Quick Add**: Input cepat transaksi langsung dari kartu kategori
- **Navigasi Bulanan**: Pindah bulan sebelumnya/selanjutnya dengan animasi halus

### 💰 Tabungan / Spare (Savings)
- **Saving Pockets**: Buat kantong tabungan terpisah untuk tujuan berbeda (darurat, liburan, dll)
- **Target Tracking**: Set target nominal dan pantau progres pencapaian
- **Quick Save**: Tambah dana ke kantong tabungan dengan satu tap
- **Unallocated Cash Card**: Kartu expandable menampilkan rincian pemasukan, pengeluaran, dan spare

### 📝 Input Transaksi
- **3 Jenis Transaksi**: Pengeluaran, Spare (Tabungan), Pemasukan
- **Smart Target Selection**: Dropdown kontekstual berdasarkan jenis transaksi
- **Format Rupiah Otomatis**: Input nominal dengan formatting Rp xxx.xxx saat mengetik
- **Date Picker**: Pilih tanggal transaksi dengan UI modern
- **Catatan Opsional**: Tambah deskripsi untuk setiap transaksi

### 📊 Riwayat Transaksi
- **Pencarian Real-time**: Cari transaksi berdasarkan catatan/nominal
- **Filter Multi-kriteria**: 
  - Jenis: Semua / Pengeluaran / Spare / Pemasukan
  - Rentang tanggal: Dari - Sampai
- **Chip Filter Visual**: Filter jenis sebagai chip berwarna di atas daftar
- **Edit & Hapus**: Tap transaksi untuk edit, swipe/action untuk hapus
- **Empty State Informatif**: Panduan kontekstual saat belum ada data

### ⚙️ Pengaturan & Data
- **Backup Data**: Ekspor seluruh data (kategori, kantong, transaksi, settings) ke file JSON
- **Restore Data**: Impor data dari file backup JSON
- **Reset Semua Data**: Hapus semua data dan kembalikan ke default (dengan konfirmasi ganda)
- **Offline-First**: Semua data tersimpan lokal di perangkat menggunakan Hive

## 🏗️ Arsitektur & Teknologi

### Stack Utama
| Komponen | Teknologi |
|----------|-----------|
| **Framework** | Flutter 3.x (Material 3) |
| **State Management** | GetX (GetBuilder, Obx, GetView) |
| **Local Database** | Hive (NoSQL, offline-first, fast) |
| **Dependency Injection** | GetX Bindings (manual wiring) |
| **Routing** | GetX Named Routes |
| **Date/Number Formatting** | intl (locale `id_ID`) |
| **File Operations** | file_picker, share_plus, path_provider |

### Struktur Project
```text
lib/
├── main.dart                          # Entry point, DI setup, error handling
├── app/
│   ├── theme/app_theme.dart           # Material 3 theme (light), custom color extensions
│   ├── routes/app_pages.dart          # Route definitions
│   ├── routes/app_routes.dart         # Route name constants
│   └── bindings/initial_binding.dart  # Core dependencies (Storage, Repository)
├── core/
│   ├── constants/
│   │   ├── storage_keys.dart          # Hive box names
│   │   └── category_palette.dart      # Warna kategori default
│   ├── services/storage_service.dart  # Hive initialization & box management
│   ├── utils/currency_formatter.dart  # Rupiah & date formatting (id_ID)
│   └── widgets/amount_dialog.dart     # Reusable amount input dialog
├── data/
│   ├── models/
│   │   ├── transaction_model.dart     # TransactionModel, TransactionType, IncomeSource
│   │   ├── budget_category_model.dart # BudgetCategoryModel
│   │   └── saving_pocket_model.dart   # SavingPocketModel
│   └── repositories/finance_repository.dart # Business logic & data orchestration
└── modules/
    ├── home/                          # Main shell (bottom nav + 5 tabs)
    ├── expense/                       # Pengeluaran feature
    ├── savings/                       # Tabungan feature
    ├── transaction_input/             # Input transaksi feature
    ├── transaction_history/           # Riwayat transaksi feature
    └── settings/                      # Pengaturan & backup/restore feature
```

### Pola Arsitektur
- **Modular per Feature**: Setiap fitur di `modules/` punya `controllers/`, `views/`, `bindings/`, `widgets/` sendiri
- **Controller → Repository → Storage**: Layering ketat, View tidak akses Storage langsung
- **Reactive State**: GetX `Obx` + `.obs` untuk UI reaktif tanpa boilerplate
- **Bindings**: Dependency injection per-route via `GetPage.binding`

## 🚀 Memulai

### Prasyarat
- Flutter SDK ≥ 3.0.0 (channel stable)
- Dart SDK ≥ 2.18.0
- Android Studio / VS Code dengan Flutter plugin
- Device/Emulator Android (min SDK 21) atau iOS (min 12.0)

### Instalasi
```bash
# Clone repository
git clone <repository-url>
cd finance_track

# Install dependencies
flutter pub get

# Generate Hive adapters (jika model berubah)
flutter packages pub run build_runner build --delete-conflicting-outputs

# Jalankan aplikasi
flutter run
```

### Build Production
```bash
# Android APK
flutter build apk --release

# Android App Bundle (Play Store)
flutter build appbundle --release

# iOS
flutter build ios --release
```

## 📱 Screenshots

| Home / Expense | Savings | Transaction Input | History | Settings |
|:--------------:|:-------:|:-----------------:|:-------:|:--------:|
| ![Expense](docs/screenshots/expense.png) | ![Savings](docs/screenshots/savings.png) | ![Input](docs/screenshots/input.png) | ![History](docs/screenshots/history.png) | ![Settings](docs/screenshots/settings.png) |

> *Tambahkan screenshot ke folder `docs/screenshots/` untuk dokumentasi visual*

## 🎨 Theme & Desain

- **Material 3 (Material You)** dengan `useMaterial3: true`
- **Custom Color Extensions**: `expenseColor`, `incomeColor`, `savingColor` + container variants untuk konsistensi semantic color
- **Indonesian Locale**: Format tanggal (dd MMM yyyy), nominal (Rp xxx.xxx), dan teks UI bahasa Indonesia
- **Responsive**: `CustomScrollView` + `Sliver` untuk scrolling performant
- **Animations**: `AnimatedSwitcher`, `AnimatedContainer`, `SizeTransition` untuk transisi halus

## 💾 Model Data (Hive)

### TransactionModel
```dart
{
  id: String (UUID),
  type: TransactionType (expense | saving | income),
  targetId: String (categoryId / pocketId / incomeSourceKey),
  amount: int (nominal dalam rupiah, positif),
  note: String?,
  date: DateTime,
  createdAt: DateTime,
}
```

### BudgetCategoryModel
```dart
{
  id: String (UUID),
  name: String,
  limit: int (pagu bulanan),
  colorIndex: int (index ke categoryPalette),
  order: int (urutan tampil),
  isDefault: bool (kategori bawaan),
}
```

### SavingPocketModel
```dart
{
  id: String (UUID),
  name: String,
  targetAmount: int (target tabungan),
  currentAmount: int (tercapai),
  colorIndex: int,
  order: int,
  isDefault: bool,
}
```

## 🔧 Konfigurasi & Environment

Aplikasi sepenuhnya **offline-first** — tidak memerlukan environment variables atau backend server. Semua data disimpan lokal di:
- Android: `getApplicationContext().getFilesDir()/hive/`
- iOS: `NSDocumentDirectory/hive/`
- Desktop: `$HOME/.local/share/<app>/hive/`

## 🧪 Testing

```bash
# Unit & widget tests
flutter test

# Coverage report
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

## 📦 Dependencies Utama

| Package | Versi | Fungsi |
|---------|-------|--------|
| `get` | 4.6.5 | State management, DI, routing |
| `hive` / `hive_flutter` | 2.2.3 / 1.1.0 | Local NoSQL database |
| `intl` | 0.17.0 | Date/number formatting (id_ID) |
| `file_picker` | 4.6.1 | Pilih file backup/restore |
| `share_plus` | 4.0.0 | Share file backup |
| `path_provider` | 2.0.11 | Akses direktori platform |
| `permission_handler` | 10.4.3 | Izin storage (Android 13+) |

## 🗺️ Roadmap

### v1.1 - UX Polish
- [ ] Dark mode support
- [ ] Export ke CSV/Excel
- [ ] Grafik pengeluaran bulanan (fl_chart)
- [ ] Notifikasi pengingat input harian

### v1.2 - Advanced Features
- [ ] Multi-device sync (Firebase/Supabase optional)
- [ ] Recurring transactions (berulang)
- [ ] Budget rollover (sisa pagu ke bulan berikutnya)
- [ ] Kustom kategori icon & warna

### v2.0 - Collaborative
- [ ] Shared wallet (keluarga/pasangan)
- [ ] Cloud backup otomatis
- [ ] Web dashboard

## 🤝 Kontribusi

1. Fork repository
2. Buat branch fitur: `git checkout -b feature/nama-fitur`
3. Commit perubahan: `git commit -m 'feat: tambah fitur X'`
4. Push ke branch: `git push origin feature/nama-fitur`
5. Buat Pull Request

## 📄 Lisensi

Proyek ini dilisensikan di bawah **MIT License** — lihat file [LICENSE](LICENSE) untuk detail.

---

**Dompet Rencana 2027** — Dibangun dengan ❤️ menggunakan Flutter & GetX untuk manajemen keuangan pribadi yang sederhana, cepat, dan sepenuhnya offline.