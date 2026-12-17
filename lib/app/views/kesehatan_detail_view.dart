import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/kesehatan_controller.dart';
import '../models/kesehatan_model.dart';

/// VIEW: Halaman Detail Catatan Kesehatan Harian.
/// Menerima data `Kesehatan` melalui `Get.arguments`.
class KesehatanDetailView extends GetView<KesehatanController> {
  const KesehatanDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final item = Get.arguments as Kesehatan;
    final warnaBmi = controller.warnaBmi(item.kategoriBmi);
    final warnaTd = controller.warnaTekananDarah(item.labelTekananDarah);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Kesehatan'),
        actions: [
          IconButton(
            tooltip: 'Ubah',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => controller.openEditForm(item),
          ),
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => controller.confirmDelete(item),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ========== Header Tanggal & Status F1 + F2 ==========
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.formatTanggal(item.tanggal),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _HighlightBox(
                            title: 'BMI (F1)',
                            value: item.nilaiBmi.toStringAsFixed(2),
                            subtitle: item.kategoriBmi,
                            color: warnaBmi,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _HighlightBox(
                            title: 'Tekanan Darah (F2)',
                            value: '${item.sistolik}/${item.diastolik}',
                            subtitle: item.labelTekananDarah,
                            color: warnaTd,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ========== Rincian Data Metrik ==========
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _DetailRow(
                      icon: Icons.monitor_weight_outlined,
                      label: 'Berat Badan',
                      value: '${item.beratKg} kg',
                    ),
                    const Divider(),
                    _DetailRow(
                      icon: Icons.height,
                      label: 'Tinggi Badan',
                      value: '${item.tinggiCm} cm',
                    ),
                    const Divider(),
                    _DetailRow(
                      icon: Icons.favorite_outline,
                      label: 'Sistolik / Diastolik',
                      value: '${item.sistolik} / ${item.diastolik} mmHg',
                    ),
                    const Divider(),
                    _DetailRow(
                      icon: Icons.bedtime_outlined,
                      label: 'Durasi Tidur',
                      value: '${item.jamTidur} jam',
                    ),
                    const Divider(),
                    _DetailRow(
                      icon: Icons.notes_outlined,
                      label: 'Catatan',
                      value: (item.catatan == null || item.catatan!.isEmpty)
                          ? '-'
                          : item.catatan!,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HighlightBox extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;

  const _HighlightBox({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          SizedBox(
            width: 125,
            child: Text(label, style: TextStyle(color: Colors.grey.shade700)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
