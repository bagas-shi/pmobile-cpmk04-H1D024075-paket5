import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/kesehatan_model.dart';
import '../routes/app_routes.dart';
import '../services/kesehatan_service.dart';
import '../services/supabase_error_helper.dart';

/// CONTROLLER: Mengelola state reaktif, validasi form, paginasi, pencarian,
/// ringkasan grafik 30 hari, serta operasi CRUD melalui KesehatanService.
class KesehatanController extends GetxController {
  final KesehatanService _service;

  KesehatanController(this._service);

  // ==================== STATE LIST & PAGINASI ====================
  final kesehatanList = <Kesehatan>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final isSubmitting = false.obs;
  final hasMore = true.obs;
  final errorMessage = ''.obs;

  int _currentPage = 0;
  static const int pageSize = 10;

  // ==================== STATE PENCARIAN & FILTER ====================
  final keyword = ''.obs;
  final searchC = TextEditingController();
  final startDate = Rxn<DateTime>();
  final endDate = Rxn<DateTime>();

  // ==================== STATE RINGKASAN 30 HARI (F3) ====================
  final ringkasanList = <Kesehatan>[].obs;
  final isLoadingRingkasan = false.obs;
  final errorRingkasan = ''.obs;

  // ==================== STATE FORM ====================
  final formKey = GlobalKey<FormState>();
  final selectedTanggal = DateTime.now().obs;
  final beratC = TextEditingController();
  final tinggiC = TextEditingController();
  final sistolikC = TextEditingController();
  final diastolikC = TextEditingController();
  final jamTidurC = TextEditingController();
  final catatanC = TextEditingController();

  int? editingId;
  bool get isEdit => editingId != null;

  @override
  void onInit() {
    super.onInit();
    debounce<String>(
      keyword,
      (_) => refreshData(),
      time: const Duration(milliseconds: 450),
    );
    refreshData();
  }

  // ==================== READ (REFRESH & PAGINASI) ====================
  Future<void> refreshData() async {
    _currentPage = 0;
    hasMore.value = true;
    errorMessage.value = '';
    isLoading.value = true;

    try {
      final result = await _service.fetchKesehatan(
        page: 0,
        pageSize: pageSize,
        keyword: keyword.value,
        startDate: startDate.value,
        endDate: endDate.value,
      );
      kesehatanList.assignAll(result);
      hasMore.value = result.length == pageSize;
    } catch (e) {
      errorMessage.value = SupabaseErrorHelper.parse(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value || !hasMore.value || isLoading.value) return;

    isLoadingMore.value = true;
    try {
      final nextPage = _currentPage + 1;
      final result = await _service.fetchKesehatan(
        page: nextPage,
        pageSize: pageSize,
        keyword: keyword.value,
        startDate: startDate.value,
        endDate: endDate.value,
      );
      _currentPage = nextPage;
      kesehatanList.addAll(result);
      hasMore.value = result.length == pageSize;
    } catch (e) {
      _showErrorSnackbar('Gagal Memuat Data', SupabaseErrorHelper.parse(e));
    } finally {
      isLoadingMore.value = false;
    }
  }

  // ==================== FILTER RENTANG TANGGAL ====================
  Future<void> pickDateRange(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now,
      initialDateRange: (startDate.value != null && endDate.value != null)
          ? DateTimeRange(start: startDate.value!, end: endDate.value!)
          : null,
      helpText: 'Pilih Rentang Tanggal',
    );
    if (picked != null) {
      startDate.value = picked.start;
      endDate.value = picked.end;
      await refreshData();
    }
  }

  Future<void> clearFilter() async {
    keyword.value = '';
    searchC.clear();
    startDate.value = null;
    endDate.value = null;
    await refreshData();
  }

  // ==================== RINGKASAN 30 HARI (F3) ====================
  Future<void> loadRingkasan30Hari() async {
    isLoadingRingkasan.value = true;
    errorRingkasan.value = '';
    try {
      final result = await _service.fetchRingkasan30Hari();
      ringkasanList.assignAll(result);
    } catch (e) {
      errorRingkasan.value = SupabaseErrorHelper.parse(e);
    } finally {
      isLoadingRingkasan.value = false;
    }
  }

  void openRingkasan() {
    loadRingkasan30Hari();
    Get.toNamed(AppRoutes.ringkasan);
  }

  // ==================== NAVIGASI FORM & DETAIL ====================
  void openAddForm() {
    editingId = null;
    selectedTanggal.value = DateTime.now();
    beratC.clear();
    tinggiC.clear();
    sistolikC.clear();
    diastolikC.clear();
    jamTidurC.clear();
    catatanC.clear();
    Get.toNamed(AppRoutes.form);
  }

  void openEditForm(Kesehatan item) {
    editingId = item.id;
    selectedTanggal.value = item.tanggal;
    beratC.text = item.beratKg.toString();
    tinggiC.text = item.tinggiCm.toString();
    sistolikC.text = item.sistolik.toString();
    diastolikC.text = item.diastolik.toString();
    jamTidurC.text = item.jamTidur.toString();
    catatanC.text = item.catatan ?? '';
    Get.toNamed(AppRoutes.form);
  }

  void openDetail(Kesehatan item) {
    Get.toNamed(AppRoutes.detail, arguments: item);
  }

  Future<void> pickTanggalForm(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedTanggal.value.isAfter(now)
          ? now
          : selectedTanggal.value,
      firstDate: DateTime(2020),
      lastDate: now,
      helpText: 'Pilih Tanggal Catatan',
    );
    if (picked != null) {
      selectedTanggal.value = picked;
    }
  }

  // ==================== CREATE & UPDATE ====================
  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;

    final data = Kesehatan(
      id: editingId,
      tanggal: selectedTanggal.value,
      beratKg: double.parse(beratC.text.trim().replaceAll(',', '.')),
      tinggiCm: double.parse(tinggiC.text.trim().replaceAll(',', '.')),
      sistolik: int.parse(sistolikC.text.trim()),
      diastolik: int.parse(diastolikC.text.trim()),
      jamTidur: double.parse(jamTidurC.text.trim().replaceAll(',', '.')),
      catatan: catatanC.text.trim(),
    );

    isSubmitting.value = true;
    try {
      if (isEdit && editingId != null) {
        await _service.update(editingId!, data);
      } else {
        await _service.create(data);
      }

      final pesan = isEdit
          ? 'Catatan kesehatan berhasil diperbarui'
          : 'Catatan kesehatan berhasil ditambahkan';

      await refreshData();
      if (Get.isDialogOpen == true || Get.currentRoute == AppRoutes.form) {
        Get.back();
      }
      _showSuccessSnackbar('Sukses', pesan);
    } catch (e) {
      _showErrorSnackbar('Gagal Menyimpan', SupabaseErrorHelper.parse(e));
    } finally {
      isSubmitting.value = false;
    }
  }

  // ==================== DELETE ====================
  Future<void> confirmDelete(Kesehatan item) async {
    if (item.id == null) return;

    final yakin = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Hapus Catatan'),
        content: Text(
          'Yakin ingin menghapus catatan kesehatan tanggal ${formatTanggal(item.tanggal)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Get.back(result: true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin != true) return;

    try {
      await _service.delete(item.id!);
      kesehatanList.removeWhere((e) => e.id == item.id);
      if (Get.currentRoute == AppRoutes.detail) {
        Get.back();
      }
      _showSuccessSnackbar('Terhapus', 'Catatan kesehatan berhasil dihapus');
    } catch (e) {
      _showErrorSnackbar('Gagal Menghapus', SupabaseErrorHelper.parse(e));
    }
  }

  // ==================== VALIDATOR (SESUAI CONSTRAINT DB) ====================
  String? validateBerat(String? v) {
    if (v == null || v.trim().isEmpty) return 'Berat badan wajib diisi';
    final val = double.tryParse(v.trim().replaceAll(',', '.'));
    if (val == null) return 'Masukkan angka yang valid';
    if (val < 20 || val > 300) return 'Berat badan harus antara 20 - 300 kg';
    return null;
  }

  String? validateTinggi(String? v) {
    if (v == null || v.trim().isEmpty) return 'Tinggi badan wajib diisi';
    final val = double.tryParse(v.trim().replaceAll(',', '.'));
    if (val == null) return 'Masukkan angka yang valid';
    if (val < 50 || val > 250) return 'Tinggi badan harus antara 50 - 250 cm';
    return null;
  }

  String? validateSistolik(String? v) {
    if (v == null || v.trim().isEmpty) return 'Tekanan sistolik wajib diisi';
    final val = int.tryParse(v.trim());
    if (val == null) return 'Masukkan bilangan bulat yang valid';
    if (val < 70 || val > 250) return 'Sistolik harus antara 70 - 250 mmHg';
    return null;
  }

  String? validateDiastolik(String? v) {
    if (v == null || v.trim().isEmpty) return 'Tekanan diastolik wajib diisi';
    final val = int.tryParse(v.trim());
    if (val == null) return 'Masukkan bilangan bulat yang valid';
    if (val < 40 || val > 150) return 'Diastolik harus antara 40 - 150 mmHg';

    final sis = int.tryParse(sistolikC.text.trim());
    if (sis != null && val >= sis) {
      return 'Diastolik harus lebih kecil dari sistolik ($sis)';
    }
    return null;
  }

  String? validateJamTidur(String? v) {
    if (v == null || v.trim().isEmpty) return 'Jam tidur wajib diisi';
    final val = double.tryParse(v.trim().replaceAll(',', '.'));
    if (val == null) return 'Masukkan angka yang valid';
    if (val < 0 || val > 24) return 'Jam tidur harus antara 0 - 24 jam';
    return null;
  }

  // ==================== FORMAT & WARNA HELPER ====================
  String formatTanggal(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year.toString();
    return '$d/$m/$y';
  }

  Color warnaBmi(String kategori) {
    switch (kategori) {
      case 'Kurus':
        return Colors.blue;
      case 'Normal':
        return Colors.green;
      case 'Gemuk':
        return Colors.orange;
      case 'Obesitas':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color warnaTekananDarah(String label) {
    switch (label) {
      case 'Normal':
        return Colors.green;
      case 'Pra-hipertensi':
        return Colors.orange;
      case 'Hipertensi':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showSuccessSnackbar(String title, String message) {
    if (Get.testMode) return;
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade700,
      colorText: Colors.white,
    );
  }

  void _showErrorSnackbar(String title, String message) {
    if (Get.testMode) return;
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade700,
      colorText: Colors.white,
    );
  }

  @override
  void onClose() {
    searchC.dispose();
    beratC.dispose();
    tinggiC.dispose();
    sistolikC.dispose();
    diastolikC.dispose();
    jamTidurC.dispose();
    catatanC.dispose();
    super.onClose();
  }
}
