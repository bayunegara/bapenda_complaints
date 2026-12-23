/// Respons utama berpola DummyJSON: daftar pengaduan beserta metadata paging.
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

  /// Melempar [FormatException] jika `complaints` ada tetapi bukan array,
  /// supaya berkas yang salah format tidak tampil sebagai daftar kosong.
  factory ComplaintResponse.fromJson(Map<String, dynamic> json) {
    final rawComplaints = json['complaints'] ?? const <dynamic>[];
    if (rawComplaints is! List) {
      throw const FormatException('Field "complaints" harus berupa array.');
    }

    final complaints = rawComplaints
        .whereType<Map<String, dynamic>>()
        .map(Complaint.fromJson)
        .toList();

    return ComplaintResponse(
      complaints: complaints,
      total: _asInt(json['total'], fallback: complaints.length),
      skip: _asInt(json['skip']),
      limit: _asInt(json['limit'], fallback: complaints.length),
    );
  }

  Map<String, dynamic> toJson() => {
    'complaints': complaints.map((c) => c.toJson()).toList(),
    'total': total,
    'skip': skip,
    'limit': limit,
  };
}

/// Satu pengaduan wajib pajak.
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

  /// PBB-P2, BPHTB, Pajak Hotel & Restoran, Sistem E-Pajak, Pelayanan Loket.
  final String category;

  /// open, in_progress, resolved, rejected.
  final String status;

  /// low, medium, high.
  final String priority;
  final double rating;
  final Reporter reporter;

  /// URL gambar; bisa kosong.
  final List<String> images;

  /// Tanggal ISO-8601; string kosong jika tidak tersedia.
  final String createdAt;
  final String updatedAt;

  factory Complaint.fromJson(Map<String, dynamic> json) {
    final reporter = json['reporter'];
    final images = json['images'];

    return Complaint(
      id: _asInt(json['id']),
      ticketCode: _asString(json['ticketCode'], fallback: '-'),
      title: _asString(json['title'], fallback: 'Tanpa judul'),
      description: _asString(json['description']),
      category: _asString(json['category'], fallback: 'Lainnya'),
      status: _asString(json['status'], fallback: 'open'),
      priority: _asString(json['priority'], fallback: 'medium'),
      rating: _asDouble(json['rating']),
      reporter: Reporter.fromJson(
        reporter is Map<String, dynamic> ? reporter : const {},
      ),
      images: images is List
          ? images.whereType<String>().where((url) => url.isNotEmpty).toList()
          : const [],
      createdAt: _asString(json['createdAt']),
      updatedAt: _asString(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'ticketCode': ticketCode,
    'title': title,
    'description': description,
    'category': category,
    'status': status,
    'priority': priority,
    'rating': rating,
    'reporter': reporter.toJson(),
    'images': images,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };

  Complaint copyWith({
    int? id,
    String? ticketCode,
    String? title,
    String? description,
    String? category,
    String? status,
    String? priority,
    double? rating,
    Reporter? reporter,
    List<String>? images,
    String? createdAt,
    String? updatedAt,
  }) {
    return Complaint(
      id: id ?? this.id,
      ticketCode: ticketCode ?? this.ticketCode,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      rating: rating ?? this.rating,
      reporter: reporter ?? this.reporter,
      images: images ?? this.images,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Pelapor yang mengajukan pengaduan.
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
      name: _asString(json['name'], fallback: 'Anonim'),
      phone: _asString(json['phone'], fallback: '-'),
      location: _asString(json['location'], fallback: '-'),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'location': location,
  };

  Reporter copyWith({String? name, String? phone, String? location}) {
    return Reporter(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      location: location ?? this.location,
    );
  }
}

// Helper defensive parsing: mengembalikan fallback, tidak pernah melempar error.

String _asString(Object? value, {String fallback = ''}) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? fallback : text;
}

double _asDouble(Object? value, {double fallback = 0}) {
  final number = value is num ? value : num.tryParse(value?.toString() ?? '');
  return number != null && number.isFinite ? number.toDouble() : fallback;
}

int _asInt(Object? value, {int fallback = 0}) {
  final number = value is num ? value : num.tryParse(value?.toString() ?? '');
  return number != null && number.isFinite ? number.toInt() : fallback;
}
