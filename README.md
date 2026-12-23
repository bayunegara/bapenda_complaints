<div align="center">

# Pengaduan Bapenda Badung

Aplikasi mobile untuk mencatat dan memantau pengaduan wajib pajak<br>
di Badan Pendapatan Daerah (Bapenda) Kabupaten Badung.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%5E3.14.4-0175C2?logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS-009688)
![Versi](https://img.shields.io/badge/versi-1.0.0-informational)

[Fitur](#fitur) · [Memulai](#memulai) · [Struktur Proyek](#struktur-proyek) · [Model Data](#model-data) · [Pengujian](#pengujian)

</div>

> [!NOTE]
> Aplikasi ini masih tahap awal. Data dibaca dari berkas JSON lokal, belum dari API.
> Perubahan data hanya tersimpan di memori dan kembali ke data awal saat aplikasi dimulai ulang.

## Fitur

- **Dashboard ringkas**: jumlah total tiket serta tiket Baru, Diproses, dan Selesai. Ketuk kartu untuk memfilter daftar.
- **Pencarian dan filter**: cari berdasarkan kode tiket, judul, kategori, atau lokasi, lalu saring menurut status.
- **Kelola pengaduan**: buat, lihat detail, edit, dan hapus, dengan validasi form dan konfirmasi sebelum menghapus.
- **Kode tiket otomatis**: nomor berurutan per tahun, misalnya `BPD-2026-016`.
- **Penanda mendesak**: menyorot tiket berprioritas tinggi yang belum ditangani.
- **Umur tiket**: waktu relatif seperti "2 hari lalu".
- **Privasi pelapor**: nomor telepon disamarkan (`+62812****7890`) dan hanya terlihat setelah tombol tampilkan ditekan.

## Memulai

### Prasyarat

- [Flutter SDK](https://docs.flutter.dev/get-started/install) dengan Dart 3.14.4 atau lebih baru (diuji pada Flutter 3.50.4)
- Emulator atau perangkat Android, atau simulator/perangkat iOS (memerlukan macOS dan Xcode)

### Menjalankan aplikasi

```bash
git clone https://github.com/bayunegara/bapenda_complaints.git
cd bapenda_complaints
flutter pub get
flutter run
```

### Membuat APK

```bash
flutter build apk
```

## Struktur Proyek

```text
assets/data/     Data contoh pengaduan (JSON)
lib/
├── constants/   Teks antarmuka terpusat (AppStrings)
├── models/      Model data, opsi kategori/status/prioritas, dan hasil aksi
├── pages/       Halaman daftar, detail, dan form
├── services/    Pemuatan data pengaduan
├── utils/       Waktu WITA, waktu relatif, dan penyamaran telepon
├── widgets/     Komponen UI yang dapat dipakai ulang
└── main.dart    Titik masuk aplikasi
test/            Pengujian otomatis
```

State dikelola dengan `StatefulWidget` dan `setState`, tanpa pustaka state management tambahan.
Semua akses data melewati [`ComplaintService`](lib/services/complaint_service.dart), sehingga sumber data awal dapat diganti ke API dari satu tempat.

## Model Data

Data contoh berada di [`assets/data/bapenda_complaints.json`](assets/data/bapenda_complaints.json). Contoh satu pengaduan:

```json
{
  "id": 1,
  "ticketCode": "BPD-2026-001",
  "title": "Gagal cetak kode billing",
  "description": "Muncul pesan timeout saat membuat billing.",
  "category": "Sistem E-Pajak",
  "status": "open",
  "priority": "high",
  "rating": 0,
  "reporter": {
    "name": "Nama Pelapor",
    "phone": "+6281234567890",
    "location": "Mengwi, Badung"
  },
  "images": [],
  "createdAt": "2026-12-22T08:15:00+08:00",
  "updatedAt": "2026-12-22T08:15:00+08:00"
}
```

| Field | Nilai |
| --- | --- |
| `category` | `PBB-P2`, `BPHTB`, `Pajak Hotel & Restoran`, `Sistem E-Pajak`, `Pelayanan Loket` |
| `status` | `open` (Baru), `in_progress` (Diproses), `resolved` (Selesai), `rejected` (Ditolak) |
| `priority` | `low` (Rendah), `medium` (Sedang), `high` (Tinggi) |

Tanggal memakai format ISO-8601 dengan zona waktu WITA (`+08:00`).

## Pengujian

```bash
flutter test
flutter analyze
```

Pengujian mencakup alur buat/edit/hapus, dashboard, penanganan error, waktu relatif, dan penyamaran nomor telepon.
