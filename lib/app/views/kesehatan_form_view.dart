import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/kesehatan_controller.dart';

/// VIEW: Halaman Form Tambah & Edit Catatan Kesehatan Harian.
class KesehatanFormView extends GetView<KesehatanController> {
  const KesehatanFormView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          controller.isEdit
              ? 'Ubah Catatan Kesehatan'
              : 'Tambah Catatan Kesehatan',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ========== DatePicker Tanggal ==========
              Obx(
                () => InkWell(
                  onTap: () => controller.pickTanggalForm(context),
                  borderRadius: BorderRadius.circular(8),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Tanggal Catatan',
                      prefixIcon: Icon(Icons.calendar_today),
                      border: OutlineInputBorder(),
                    ),
                    child: Text(
                      controller.formatTanggal(
                        controller.selectedTanggal.value,
                      ),
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ========== Berat Badan (kg) ==========
              TextFormField(
                controller: controller.beratC,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: controller.validateBerat,
                decoration: const InputDecoration(
                  labelText: 'Berat Badan (kg)',
                  hintText: 'Rentang 20 - 300 kg',
                  prefixIcon: Icon(Icons.monitor_weight_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // ========== Tinggi Badan (cm) ==========
              TextFormField(
                controller: controller.tinggiC,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: controller.validateTinggi,
                decoration: const InputDecoration(
                  labelText: 'Tinggi Badan (cm)',
                  hintText: 'Rentang 50 - 250 cm',
                  prefixIcon: Icon(Icons.height),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // ========== Tekanan Darah (Sistolik & Diastolik) ==========
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: controller.sistolikC,
                      keyboardType: TextInputType.number,
                      validator: controller.validateSistolik,
                      decoration: const InputDecoration(
                        labelText: 'Sistolik (mmHg)',
                        hintText: '70 - 250',
                        prefixIcon: Icon(Icons.favorite_outline),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: controller.diastolikC,
                      keyboardType: TextInputType.number,
                      validator: controller.validateDiastolik,
                      decoration: const InputDecoration(
                        labelText: 'Diastolik (mmHg)',
                        hintText: '40 - 150',
                        prefixIcon: Icon(Icons.favorite),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ========== Jam Tidur ==========
              TextFormField(
                controller: controller.jamTidurC,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: controller.validateJamTidur,
                decoration: const InputDecoration(
                  labelText: 'Jam Tidur (jam)',
                  hintText: 'Rentang 0 - 24 jam',
                  prefixIcon: Icon(Icons.bedtime_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // ========== Catatan (Opsional) ==========
              TextFormField(
                controller: controller.catatanC,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Catatan (Opsional)',
                  hintText: 'Aktivitas olahraga, kondisi tubuh, dll.',
                  prefixIcon: Icon(Icons.notes_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              // ========== Tombol Simpan ==========
              Obx(
                () => FilledButton.icon(
                  onPressed: controller.isSubmitting.value
                      ? null
                      : controller.save,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: controller.isSubmitting.value
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    controller.isSubmitting.value
                        ? 'Menyimpan...'
                        : 'Simpan Catatan',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
