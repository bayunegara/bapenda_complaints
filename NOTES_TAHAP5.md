# Catatan Proyek: Aplikasi Pengaduan Bapenda Badung (s.d. Tahap 5)

Per 23 Desember 2026, commit `dbb7c10`.

- Tahap 1–5 selesai: service, model, daftar + pencarian/filter, detail, form Create/Edit, dan hapus.
- `flutter analyze` bersih dan 8 tes lulus.
- **Belum dicoba di emulator atau perangkat**, termasuk pemuatan gambar dari internet.

## File yang sudah selesai

| File | Isi |
|---|---|
| `lib/main.dart` | Membuka `ComplaintListPage` |
| `lib/services/complaint_service.dart` | Membaca JSON dari asset, delay 600 ms, pesan error |
| `lib/models/complaint.dart` | `ComplaintResponse`, `Complaint`, `Reporter` |
| `lib/models/complaint_options.dart` | Pilihan kategori, prioritas, dan status |
| `lib/models/complaint_action_result.dart` | Hasil aksi `created`, `updated`, `deleted` |
| `lib/pages/complaint_list_page.dart` | Daftar, pencarian, filter, sinkronisasi hasil aksi |
| `lib/pages/complaint_detail_page.dart` | Detail tiket, tombol Edit dan Hapus |
| `lib/pages/complaint_form_page.dart` | Form Create dan Edit |
| `lib/utils/wita_date.dart` | Format tanggal WITA (UTC+8) |
| `lib/widgets/complaint_card.dart` | Kartu pada daftar |
| `lib/widgets/complaint_image.dart` | Gambar dengan fallback |
| `lib/widgets/status_badge.dart` | Badge dan label status |
| `lib/widgets/status_filter_chips.dart` | Chip filter status |
| `test/widget_test.dart` | Tes daftar, pencarian, filter, error |
| `test/complaint_crud_test.dart` | Tes create, edit, hapus, format tanggal |

Izin `INTERNET` sudah ditambahkan di `android/app/src/main/AndroidManifest.xml` untuk memuat gambar.

## Struktur model

Default dipakai jika field null, kosong, atau tidak bisa diparse.

### Complaint

| Field | Tipe | Default |
|---|---|---|
| `id` | `int` | `0` |
| `ticketCode` | `String` | `-` |
| `title` | `String` | `Tanpa judul` |
| `description` | `String` | kosong |
| `category` | `String` | `Lainnya` |
| `status` | `String` | `open` |
| `priority` | `String` | `medium` |
| `rating` | `double` | `0` |
| `reporter` | `Reporter` | `Reporter` berisi default |
| `images` | `List<String>` | `[]` |
| `createdAt`, `updatedAt` | `String` (ISO-8601) | kosong |

### Reporter

| Field | Tipe | Default |
|---|---|---|
| `name` | `String` | `Anonim` |
| `phone` | `String` | `-` |
| `location` | `String`, contoh `Kuta Utara, Badung` | `-` |

Keduanya punya `fromJson`, `toJson`, dan `copyWith`.

### Nilai pilihan

- **Status:** `open` (Baru), `in_progress` (Diproses), `resolved` (Selesai), `rejected` (Ditolak)
- **Prioritas:** `low` (Rendah), `medium` (Sedang), `high` (Tinggi)
- **Kategori:** PBB-P2, BPHTB, Pajak Hotel & Restoran, Sistem E-Pajak, Pelayanan Loket

## Status routing

Routing ke halaman detail **sudah terpasang** dan tercakup tes. Navigasi memakai `Navigator.push` + `MaterialPageRoute`, tanpa named route.

| Dari | Pemicu | Ke | Hasil `pop` |
|---|---|---|---|
| Daftar | Ketuk kartu | Detail | `updated`, `deleted`, atau `null` |
| Daftar | Tombol Buat Pengaduan | Form (Create) | `created` atau `null` |
| Detail | Tombol Edit | Form (Edit) | `updated` atau `null` |
| Detail | Tombol Hapus, lalu konfirmasi | Kembali ke daftar | `deleted` |

- `null` berarti pengguna kembali tanpa perubahan.
- Setelah Edit disimpan, detail ikut tertutup dan pengguna kembali ke daftar.
- Daftar memproses hasil di `_applyResult`. Jika data tersembunyi oleh filter atau pencarian, SnackBar menampilkan aksi Reset Filter.

## Bug dan edge case tersisa

Ditemukan dari membaca kode, belum diperbaiki.

### Bug

- [ ] **`id` ganda:** data tanpa `id` semuanya mendapat `0`. Edit atau hapus satu data akan mengenai semua data ber-`id` sama, dan key kartu pada daftar bentrok. Data JSON saat ini aman karena `id`-nya terisi.
- [ ] **Nomor dipakai ulang:** jika tiket dengan `id`/nomor terbesar dihapus, tiket berikutnya memakai `id` dan kode yang sama.
- [ ] **Nilai default lolos validasi saat Edit:** `-` atau `Anonim` dianggap sudah terisi. Lokasi `-` bahkan tersimpan sebagai `-, Badung`.
- [ ] **Pesan empty state kurang tepat:** jika semua data dihapus, pesannya tetap menyarankan mengubah filter.

### Keterbatasan

- [ ] Perubahan hanya di memori dan hilang saat aplikasi ditutup.
- [ ] Telepon hanya divalidasi wajib isi, formatnya tidak dicek.
- [ ] Lokasi berupa teks bebas, tidak dicek terhadap daftar kecamatan.
- [ ] Form tidak memperingatkan perubahan yang belum disimpan saat pengguna menekan kembali.
- [ ] Form belum mendukung gambar dan rating. Tiket baru selalu tanpa gambar dan rating `0`.
- [ ] Item JSON yang bukan objek dilewati tanpa pemberitahuan.

### Perilaku yang disengaja

- Mencari "Kuta" juga menampilkan Kuta Utara dan Kuta Selatan.
- Tahun pada kode tiket mengikuti tahun berjalan, jadi mulai 2027 menjadi `BPD-2027-001`.
