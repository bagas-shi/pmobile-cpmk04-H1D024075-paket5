import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:klinik/app/controllers/kesehatan_controller.dart';
import 'package:klinik/app/models/kesehatan_model.dart';
import 'package:klinik/app/services/kesehatan_service.dart';
import 'package:klinik/app/services/supabase_error_helper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Fake Service untuk menguji KesehatanController tanpa koneksi Supabase asli.
class FakeKesehatanService extends KesehatanService {
  final List<Kesehatan> _items = [];
  bool shouldThrowDuplicate = false;
  bool shouldThrowNetwork = false;

  void seed(List<Kesehatan> initial) {
    _items
      ..clear()
      ..addAll(initial);
  }

  @override
  Future<List<Kesehatan>> fetchKesehatan({
    int page = 0,
    int pageSize = 10,
    String? keyword,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (shouldThrowNetwork) {
      throw Exception('SocketException: Failed host lookup');
    }
    var filtered = List<Kesehatan>.from(_items);
    if (keyword != null && keyword.trim().isNotEmpty) {
      final q = keyword.trim().toLowerCase();
      filtered = filtered
          .where((e) => (e.catatan ?? '').toLowerCase().contains(q))
          .toList();
    }
    final from = page * pageSize;
    if (from >= filtered.length) return [];
    final to = (from + pageSize) > filtered.length
        ? filtered.length
        : (from + pageSize);
    return filtered.sublist(from, to);
  }

  @override
  Future<Kesehatan> create(Kesehatan data) async {
    if (shouldThrowDuplicate) {
      throw const PostgrestException(
        message: 'duplicate key value violates unique constraint',
        code: '23505',
      );
    }
    final saved = data.copyWith(id: _items.length + 1);
    _items.insert(0, saved);
    return saved;
  }

  @override
  Future<void> delete(int id) async {
    _items.removeWhere((e) => e.id == id);
  }
}

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  test('1. Model Kesehatan: fromJson, toJson, dan copyWith bekerja dengan benar', () {
    final json = {
      'id': 1,
      'user_id': 'user-123',
      'tanggal': '2026-12-10',
      'berat_kg': 68.5,
      'tinggi_cm': 170.0,
      'sistolik': 118,
      'diastolik': 76,
      'jam_tidur': 7.5,
      'catatan': 'Lari pagi',
      'bmi': 23.7,
      'created_at': '2026-12-10T07:00:00.000Z',
    };

    final model = Kesehatan.fromJson(json);
    expect(model.id, 1);
    expect(model.beratKg, 68.5);
    expect(model.sistolik, 118);
    expect(model.diastolik, 76);
    expect(model.bmi, 23.7);

    final outJson = model.toJson();
    expect(outJson['tanggal'], '2026-12-10');
    expect(outJson['berat_kg'], 68.5);
    expect(outJson.containsKey('id'), isFalse);
    expect(outJson.containsKey('bmi'), isFalse);

    final updated = model.copyWith(beratKg: 67.0, catatan: 'Sehat');
    expect(updated.beratKg, 67.0);
    expect(updated.catatan, 'Sehat');
    expect(updated.id, 1);
  });

  test('2. Fitur F1 & F2: Kategori BMI dan Label Tekanan Darah akurat', () {
    final normal = Kesehatan(
      tanggal: DateTime(2026, 12, 1),
      beratKg: 65,
      tinggiCm: 170,
      sistolik: 115,
      diastolik: 75,
      jamTidur: 8,
    );
    expect(normal.kategoriBmi, 'Normal');
    expect(normal.labelTekananDarah, 'Normal');

    final praHipertensi = normal.copyWith(
      beratKg: 80,
      sistolik: 130,
      diastolik: 84,
    );
    expect(praHipertensi.kategoriBmi, 'Gemuk');
    expect(praHipertensi.labelTekananDarah, 'Pra-hipertensi');

    final hipertensi = normal.copyWith(
      beratKg: 95,
      sistolik: 150,
      diastolik: 95,
    );
    expect(hipertensi.kategoriBmi, 'Obesitas');
    expect(hipertensi.labelTekananDarah, 'Hipertensi');
  });

  test('3. Validasi Form Controller sesuai constraint database', () {
    final controller = KesehatanController(FakeKesehatanService());

    expect(controller.validateBerat('10'), isNotNull);
    expect(controller.validateBerat('350'), isNotNull);
    expect(controller.validateBerat('65.5'), isNull);

    expect(controller.validateTinggi('40'), isNotNull);
    expect(controller.validateTinggi('170'), isNull);

    controller.sistolikC.text = '120';
    expect(controller.validateSistolik('120'), isNull);
    expect(controller.validateDiastolik('120'), isNotNull); // diastolik >= sistolik
    expect(controller.validateDiastolik('125'), isNotNull);
    expect(controller.validateDiastolik('80'), isNull);

    expect(controller.validateJamTidur('25'), isNotNull);
    expect(controller.validateJamTidur('7.5'), isNull);
  });

  test('4. Controller + FakeService: refreshData, paginasi 10 data, dan error handling', () async {
    final fakeService = FakeKesehatanService();
    final sample = List.generate(
      12,
      (i) => Kesehatan(
        id: i + 1,
        tanggal: DateTime(2026, 12, 12 - i),
        beratKg: 65 + i * 0.2,
        tinggiCm: 170,
        sistolik: 118,
        diastolik: 76,
        jamTidur: 7.5,
      ),
    );
    fakeService.seed(sample);

    final controller = KesehatanController(fakeService);
    await controller.refreshData();

    expect(controller.kesehatanList.length, 10);
    expect(controller.hasMore.value, isTrue);

    await controller.loadMore();
    expect(controller.kesehatanList.length, 12);
    expect(controller.hasMore.value, isFalse);

    // Uji translasi error 23505 ke Bahasa Indonesia
    const dupError = PostgrestException(
      message: 'duplicate key value violates unique constraint',
      code: '23505',
    );
    expect(
      SupabaseErrorHelper.parse(dupError),
      'Catatan untuk tanggal ini sudah ada',
    );
  });
}
