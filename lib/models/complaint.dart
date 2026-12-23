/// Model data pengaduan Bapenda Kabupaten Badung.
///
/// Semua parsing dilakukan manual (tanpa json_serializable / build_runner).
/// Jika ada field yang hilang atau bertipe salah, [FormatException] dilempar
/// dengan pesan yang menyebut nama field tersebut.
library;

/// Data pelapor yang mengajukan pengaduan.
class Reporter {
  const Reporter({
    required this.name,
    required this.phone,
    required this.location,
  });

  final String name;
  final String phone;
  final String location;

  factory Reporter.fromJson(Map<String, dynamic> json) {
    return Reporter(
      name: _requireString(json, 'name'),
      phone: _requireString(json, 'phone'),
      location: _requireString(json, 'location'),
    );
  }
}

/// Satu pengaduan.
class Complaint {
  const Complaint({
    required this.id,
    required this.ticketCode,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    required this.priority,
    required this.rating,
    required this.reporter,
    required this.images,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String ticketCode;
  final String title;
  final String description;
  final String category;

  /// Contoh nilai: `open`, `in_progress`, `resolved`, `rejected`.
  final String status;

  /// Contoh nilai: `low`, `medium`, `high`.
  final String priority;
  final double rating;
  final Reporter reporter;
  final List<String> images;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory Complaint.fromJson(Map<String, dynamic> json) {
    return Complaint(
      id: _requireInt(json, 'id'),
      ticketCode: _requireString(json, 'ticketCode'),
      title: _requireString(json, 'title'),
      description: _requireString(json, 'description'),
      category: _requireString(json, 'category'),
      status: _requireString(json, 'status'),
      priority: _requireString(json, 'priority'),
      rating: _requireDouble(json, 'rating'),
      reporter: Reporter.fromJson(_requireMap(json, 'reporter')),
      images: _requireStringList(json, 'images'),
      createdAt: _requireDateTime(json, 'createdAt'),
      updatedAt: _requireDateTime(json, 'updatedAt'),
    );
  }
}

/// Bentuk respons utama dari berkas JSON: daftar pengaduan beserta metadata paging.
class ComplaintResponse {
  const ComplaintResponse({
    required this.complaints,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<Complaint> complaints;
  final int total;
  final int skip;
  final int limit;

  factory ComplaintResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['complaints'];
    if (rawList is! List) {
      throw const FormatException(
        'Field "complaints" harus berupa daftar (array).',
      );
    }

    final complaints = <Complaint>[];
    for (var i = 0; i < rawList.length; i++) {
      final item = rawList[i];
      if (item is! Map<String, dynamic>) {
        throw FormatException('Item complaints[$i] harus berupa objek.');
      }
      complaints.add(Complaint.fromJson(item));
    }

    return ComplaintResponse(
      complaints: complaints,
      total: _requireInt(json, 'total'),
      skip: _requireInt(json, 'skip'),
      limit: _requireInt(json, 'limit'),
    );
  }
}

// ---------------------------------------------------------------------------
// Helper validasi. Setiap helper melempar FormatException jika field tidak valid.
// ---------------------------------------------------------------------------

String _requireString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Field "$key" harus berupa teks yang tidak kosong.');
  }
  return value;
}

int _requireInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! int) {
    throw FormatException('Field "$key" harus berupa bilangan bulat.');
  }
  return value;
}

double _requireDouble(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! num) {
    throw FormatException('Field "$key" harus berupa angka.');
  }
  return value.toDouble();
}

Map<String, dynamic> _requireMap(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! Map<String, dynamic>) {
    throw FormatException('Field "$key" harus berupa objek.');
  }
  return value;
}

List<String> _requireStringList(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! List) {
    throw FormatException('Field "$key" harus berupa daftar (array).');
  }
  final result = <String>[];
  for (final item in value) {
    if (item is! String) {
      throw FormatException('Setiap elemen "$key" harus berupa teks.');
    }
    result.add(item);
  }
  return result;
}

DateTime _requireDateTime(Map<String, dynamic> json, String key) {
  final raw = _requireString(json, key);
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) {
    throw FormatException('Field "$key" bukan format tanggal ISO-8601: $raw');
  }
  return parsed;
}
