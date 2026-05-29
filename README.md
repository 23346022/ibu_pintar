# IbuPintar 🛒💚

Aplikasi mobile Flutter untuk ibu rumah tangga — kelola belanja grocery, atur budget, dan rencanakan menu masak mingguan.

---

## 📱 Fitur Lengkap

| Fitur | Deskripsi |
|-------|-----------|
| 🏠 Beranda | Ringkasan budget, menu cepat, aktivitas terbaru, tips hemat harian |
| 🛒 List Belanja | Tambah/hapus/centang item, filter kategori, estimasi total, swipe-to-delete |
| 📊 Budget | Pie chart distribusi, progress per kategori, alert overbudget, catat transaksi |
| 📦 Stok Dapur | Grid stok dengan indikator, alert segera beli, tambah stok baru, filter status |
| 🍳 Saran Resep | 6 resep dari bahan tersedia, expandable langkah-langkah, tambah bahan ke belanja |
| 👤 Profil | Statistik penghematan, atur budget, notifikasi, export, akun keluarga |

---

## 🚀 Cara Menjalankan

### Prasyarat
- Flutter SDK ≥ 3.0.0 ([install flutter](https://docs.flutter.dev/get-started/install))
- Dart SDK ≥ 3.0.0
- Android Studio / VS Code dengan plugin Flutter
- Emulator Android / iOS atau device fisik

### Langkah

```bash
# 1. Masuk ke folder project
cd ibu_pintar

# 2. Install dependencies
flutter pub get

# 3. Jalankan di emulator/device
flutter run

# 4. Build APK (opsional)
flutter build apk --release
```

---

## 🗂️ Struktur Project

```
lib/
├── main.dart                  # Entry point + MultiProvider
├── models/
│   └── models.dart            # BelanjaItem, Transaksi, StokItem, Resep, BudgetKategori
├── providers/
│   └── app_provider.dart      # BelanjaProvider, BudgetProvider, StokProvider
├── screens/
│   ├── splash_screen.dart     # Onboarding / splash
│   ├── main_screen.dart       # BottomNavigationBar wrapper
│   ├── home_screen.dart       # Beranda
│   ├── belanja_screen.dart    # List belanja
│   ├── budget_screen.dart     # Budget & transaksi
│   ├── stok_screen.dart       # Stok dapur
│   ├── resep_screen.dart      # Saran resep
│   └── profil_screen.dart     # Profil & pengaturan
├── widgets/
│   └── bottom_sheet_form.dart # Reusable bottom sheet & form field
└── utils/
    └── theme.dart             # AppColors, AppTheme, Fmt helpers
```

---

## 🏗️ Technology Stack

| Layer | Teknologi |
|-------|-----------|
| Frontend | Flutter (Dart) |
| State Management | Provider + ChangeNotifier |
| Penyimpanan Lokal | shared_preferences |
| Grafik | fl_chart (pie chart) |
| Unique ID | uuid |
| Format Tanggal | intl |
| **Backend (Rencana)** | Firebase Firestore |
| **Auth (Rencana)** | Firebase Authentication |
| **Push Notif (Rencana)** | Firebase Cloud Messaging |
| **Barcode (Rencana)** | mobile_scanner |
| **AI Resep (Rencana)** | Gemini API |

---

## 📐 Widget Flutter yang Digunakan

- `MaterialApp`, `Scaffold`, `SafeArea`
- `CustomScrollView`, `SliverList`, `SliverToBoxAdapter`
- `ListView`, `GridView`, `IndexedStack`
- `BottomNavigationBar`, `FloatingActionButton`
- `Card`, `InkWell`, `GestureDetector`
- `LinearProgressIndicator`, `PieChart` (fl_chart)
- `ModalBottomSheet`, `AlertDialog`, `SnackBar`
- `TextField`, `DropdownButtonFormField`
- `Dismissible` (swipe to delete)
- `AnimatedOpacity`, `AnimatedContainer` (animasi)
- `ClipRRect`, `Container`, `BoxDecoration`

---

## 🎨 Design System

- **Font**: Nunito (semua teks), Playfair Display (judul/branding)
- **Primary**: `#1D9E75` (hijau segar)
- **Dark Green**: `#085041`
- **Amber**: `#BA7517` (peringatan)
- **Coral**: `#D85A30` (pengeluaran)
- **Purple**: `#534AB7` (resep/hiburan)
- **Background**: `#F3F8F5`

---

## 📊 State Management (Provider Pattern)

```
main.dart
└── MultiProvider
    ├── BelanjaProvider (items, filter, total)
    ├── BudgetProvider  (kategoris, transaksis)
    └── StokProvider    (items, segeraBeli, hampirHabis)
```

Setiap screen menggunakan `context.watch<>()` untuk reaktif dan `context.read<>()` untuk action.

---

*Dibuat dengan ❤️ menggunakan Flutter · © 2025 IbuPintar*
