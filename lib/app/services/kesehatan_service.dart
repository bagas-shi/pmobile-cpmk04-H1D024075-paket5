import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/kesehatan_model.dart';

/// SERVICE: Satu-satunya lapisan yang berkomunikasi dengan tabel `kesehatan` di Supabase.
class KesehatanService {
  static const String tableName = 'kesehatan';

  SupabaseClient get _client => Supabase.instance.client;

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Mengambil daftar catatan kesehatan secara paginasi (10 per halaman),
  /// mendukung pencarian server-side (.ilike) dan filter rentang tanggal.
  Future<List<Kesehatan>> fetchKesehatan({
    int page = 0,
    int pageSize = 10,
    String? keyword,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    var query = _client.from(tableName).select();

    if (keyword != null && keyword.trim().isNotEmpty) {
      query = query.ilike('catatan', '%${keyword.trim()}%');
    }
    if (startDate != null) {
      query = query.gte('tanggal', _formatDate(startDate));
    }
    if (endDate != null) {
      query = query.lte('tanggal', _formatDate(endDate));
    }

    final from = page * pageSize;
    final to = from + pageSize - 1;

    final response = await query
        .order('tanggal', ascending: false)
        .range(from, to);

    return (response as List<dynamic>)
        .map((e) => Kesehatan.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Mengambil data 30 hari terakhir untuk grafik berat badan (F3).
  Future<List<Kesehatan>> fetchRingkasan30Hari() async {
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));

    final response = await _client
        .from(tableName)
        .select()
        .gte('tanggal', _formatDate(thirtyDaysAgo))
        .lte('tanggal', _formatDate(now))
        .order('tanggal', ascending: true);

    return (response as List<dynamic>)
        .map((e) => Kesehatan.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Menambahkan catatan kesehatan baru.
  Future<Kesehatan> create(Kesehatan data) async {
    final response = await _client
        .from(tableName)
        .insert(data.toJson())
        .select()
        .single();
    return Kesehatan.fromJson(response);
  }

  /// Memperbarui catatan kesehatan berdasarkan ID.
  Future<Kesehatan> update(int id, Kesehatan data) async {
    final response = await _client
        .from(tableName)
        .update(data.toJson())
        .eq('id', id)
        .select()
        .single();
    return Kesehatan.fromJson(response);
  }

  /// Menghapus catatan kesehatan berdasarkan ID.
  Future<void> delete(int id) async {
    await _client.from(tableName).delete().eq('id', id);
  }
}
