# Dompet Rencana 2027 — Cara Pakai

Ekstrak ZIP ini ke **root project Flutter kosong** (timpa `pubspec.yaml`, folder `lib/`, `test/`).

```bash
flutter create dompet_rencana     # atau pakai project kosong yang sudah ada
# ekstrak zip -> timpa file
flutter pub get
flutter run
```

Catatan:
- Nama package di `pubspec.yaml` = `dompet_rencana` (dipakai oleh `test/widget_test.dart`).
  Kalau project kamu bernama lain, ubah import di test tsb. atau hapus file test-nya.
- Semua import di `lib/` memakai path relatif, jadi aman walau nama package berbeda.
- Data tersimpan lokal di Hive; seeding default berjalan otomatis saat pertama kali dibuka.
