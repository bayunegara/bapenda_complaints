/// Penyamaran nomor telepon untuk melindungi privasi pelapor.
abstract final class PhoneHelper {
  /// Menyamarkan bagian tengah [phone], mis. `+6281234567890` menjadi
  /// `+62812****7890`.
  ///
  /// Nomor di bawah 13 karakter hanya menampilkan 2 karakter di tiap ujung,
  /// karena pola 6 + 4 akan membuka hampir seluruh isinya. Nomor dengan
  /// panjang <= 6 (termasuk kosong) disamarkan penuh menjadi `****`.
  static String maskPhone(String phone) {
    final value = phone.trim();
    if (value.length <= 6) return '****';

    final (head, tail) = value.length < 13 ? (2, 2) : (6, 4);
    final tailStart = value.length - tail;
    return value.substring(0, head) +
        '*' * (tailStart - head) +
        value.substring(tailStart);
  }
}
