/// MODEL: Representasi data catatan kesehatan harian (Paket 5).
class Kesehatan {
  final int? id;
  final String? userId;
  final DateTime tanggal;
  final double beratKg;
  final double tinggiCm;
  final int sistolik;
  final int diastolik;
  final double jamTidur;
  final String? catatan;
  final double? bmi;
  final DateTime? createdAt;

  const Kesehatan({
    this.id,
    this.userId,
    required this.tanggal,
    required this.beratKg,
    required this.tinggiCm,
    required this.sistolik,
    required this.diastolik,
    required this.jamTidur,
    this.catatan,
    this.bmi,
    this.createdAt,
  });

  /// Mengembalikan nilai BMI dari kolom generated PostgreSQL,
  /// atau menghitung ulang jika belum tersedia (mis. saat unit test lokal).
  double get nilaiBmi {
    if (bmi != null) return bmi!;
    final tinggiMeter = tinggiCm / 100.0;
    if (tinggiMeter <= 0) return 0;
    final raw = beratKg / (tinggiMeter * tinggiMeter);
    return double.parse(raw.toStringAsFixed(2));
  }

  /// F1: Kategori BMI berdasarkan standar umum.
  String get kategoriBmi {
    final val = nilaiBmi;
    if (val < 18.5) return 'Kurus';
    if (val < 25.0) return 'Normal';
    if (val < 30.0) return 'Gemuk';
    return 'Obesitas';
  }

  /// F2: Label kategori tekanan darah berdasarkan sistolik & diastolik.
  String get labelTekananDarah {
    if (sistolik >= 140 || diastolik >= 90) {
      return 'Hipertensi';
    }
    if (sistolik >= 120 || diastolik >= 80) {
      return 'Pra-hipertensi';
    }
    return 'Normal';
  }

  /// Konversi JSON dari Supabase ke object Kesehatan.
  factory Kesehatan.fromJson(Map<String, dynamic> json) {
    return Kesehatan(
      id: json['id'] != null ? (json['id'] as num).toInt() : null,
      userId: json['user_id'] as String?,
      tanggal: DateTime.parse(json['tanggal'] as String),
      beratKg: (json['berat_kg'] as num).toDouble(),
      tinggiCm: (json['tinggi_cm'] as num).toDouble(),
      sistolik: (json['sistolik'] as num).toInt(),
      diastolik: (json['diastolik'] as num).toInt(),
      jamTidur: (json['jam_tidur'] as num).toDouble(),
      catatan: json['catatan'] as String?,
      bmi: json['bmi'] != null ? (json['bmi'] as num).toDouble() : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  /// Konversi object Kesehatan ke Map JSON untuk insert/update Supabase.
  /// Kolom `id`, `user_id`, `bmi`, dan `created_at` dikelola otomatis oleh PostgreSQL.
  Map<String, dynamic> toJson() {
    final y = tanggal.year.toString().padLeft(4, '0');
    final m = tanggal.month.toString().padLeft(2, '0');
    final d = tanggal.day.toString().padLeft(2, '0');
    return {
      'tanggal': '$y-$m-$d',
      'berat_kg': beratKg,
      'tinggi_cm': tinggiCm,
      'sistolik': sistolik,
      'diastolik': diastolik,
      'jam_tidur': jamTidur,
      'catatan': (catatan == null || catatan!.trim().isEmpty)
          ? null
          : catatan!.trim(),
    };
  }

  /// Membuat salinan object dengan field tertentu yang diperbarui.
  Kesehatan copyWith({
    int? id,
    String? userId,
    DateTime? tanggal,
    double? beratKg,
    double? tinggiCm,
    int? sistolik,
    int? diastolik,
    double? jamTidur,
    String? catatan,
    double? bmi,
    DateTime? createdAt,
  }) {
    return Kesehatan(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      tanggal: tanggal ?? this.tanggal,
      beratKg: beratKg ?? this.beratKg,
      tinggiCm: tinggiCm ?? this.tinggiCm,
      sistolik: sistolik ?? this.sistolik,
      diastolik: diastolik ?? this.diastolik,
      jamTidur: jamTidur ?? this.jamTidur,
      catatan: catatan ?? this.catatan,
      bmi: bmi ?? this.bmi,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
