import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/kesehatan_controller.dart';

/// VIEW: Halaman utama daftar catatan kesehatan harian.
/// Menampilkan pencarian server-side, filter rentang tanggal, BMI (F1),
/// label tekanan darah (F2), pull-to-refresh, paginasi 10 data, dan state UI.
class KesehatanListView extends GetView<KesehatanController> {
  const KesehatanListView({super.key});

  @override
  Widget build(BuildContext context) {
    final authC = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pencatat Kesehatan'),
        actions: [
          IconButton(
            tooltip: 'Ringkasan Grafik 30 Hari',
            icon: const Icon(Icons.show_chart),
            onPressed: controller.openRingkasan,
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: authC.logout,
          ),
        ],
      ),
      body: Column(
        children: [
          // ========== Search Bar & Filter Rentang Tanggal ==========
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller.searchC,
                    onChanged: (v) => controller.keyword.value = v,
                    decoration: InputDecoration(
                      hintText: 'Cari catatan kesehatan...',
                      prefixIcon: const Icon(Icons.search),
                      border: const OutlineInputBorder(),
                      isDense: true,
                      suffixIcon: Obx(
                        () => controller.keyword.value.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  controller.searchC.clear();
                                  controller.keyword.value = '';
                                },
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Filter Rentang Tanggal',
                  icon: const Icon(Icons.date_range),
                  onPressed: () => controller.pickDateRange(context),
                ),
              ],
            ),
          ),

          // ========== Indikator Filter Tanggal Aktif ==========
          Obx(() {
            if (controller.startDate.value == null ||
                controller.endDate.value == null) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(
                children: [
                  Chip(
                    avatar: const Icon(Icons.calendar_today, size: 16),
                    label: Text(
                      '${controller.formatTanggal(controller.startDate.value!)} - '
                      '${controller.formatTanggal(controller.endDate.value!)}',
                    ),
                    onDeleted: controller.clearFilter,
                  ),
                ],
              ),
            );
          }),

          // ========== Konten Utama (Loading / Error / Empty / List) ==========
          Expanded(
            child: Obx(() {
              // 1. Loading State
              if (controller.isLoading.value) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Memuat catatan kesehatan...'),
                    ],
                  ),
                );
              }

              // 2. Error State dengan tombol Coba Lagi
              if (controller.errorMessage.isNotEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.cloud_off_outlined,
                          size: 64,
                          color: Colors.redAccent,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          controller.errorMessage.value,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 15),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: controller.refreshData,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              // 3. Empty State
              final items = controller.kesehatanList;
              if (items.isEmpty) {
                return RefreshIndicator(
                  onRefresh: controller.refreshData,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.55,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.monitor_heart_outlined,
                                size: 72,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Belum ada catatan kesehatan',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (controller.keyword.value.isNotEmpty ||
                                  controller.startDate.value != null)
                                TextButton(
                                  onPressed: controller.clearFilter,
                                  child: const Text('Reset Pencarian & Filter'),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              // 4. List Data + Pull-to-Refresh + Paginasi
              return RefreshIndicator(
                onRefresh: controller.refreshData,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
                  itemCount: items.length + 1,
                  itemBuilder: (context, index) {
                    if (index == items.length) {
                      return Obx(() {
                        if (controller.isLoadingMore.value) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        if (!controller.hasMore.value) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(
                              child: Text(
                                'Semua catatan telah ditampilkan',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                          );
                        }
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: OutlinedButton(
                              onPressed: controller.loadMore,
                              child: const Text('Muat Lebih Banyak'),
                            ),
                          ),
                        );
                      });
                    }

                    final item = items[index];
                    final warnaBmi = controller.warnaBmi(item.kategoriBmi);
                    final warnaTd = controller.warnaTekananDarah(
                      item.labelTekananDarah,
                    );

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => controller.openDetail(item),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today,
                                    size: 16,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    controller.formatTanggal(item.tanggal),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 20,
                                    ),
                                    tooltip: 'Ubah',
                                    onPressed: () =>
                                        controller.openEditForm(item),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 20,
                                      color: Colors.red,
                                    ),
                                    tooltip: 'Hapus',
                                    onPressed: () =>
                                        controller.confirmDelete(item),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Berat: ${item.beratKg} kg  •  Tinggi: ${item.tinggiCm} cm  •  Tidur: ${item.jamTidur} jam',
                                style: TextStyle(color: Colors.grey.shade700),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  // F1: Badge BMI
                                  _StatusBadge(
                                    label:
                                        'BMI ${item.nilaiBmi.toStringAsFixed(1)} (${item.kategoriBmi})',
                                    color: warnaBmi,
                                  ),
                                  // F2: Badge Tekanan Darah
                                  _StatusBadge(
                                    label:
                                        '${item.sistolik}/${item.diastolik} mmHg (${item.labelTekananDarah})',
                                    color: warnaTd,
                                  ),
                                ],
                              ),
                              if (item.catatan != null &&
                                  item.catatan!.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  item.catatan!,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontStyle: FontStyle.italic,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.openAddForm,
        icon: const Icon(Icons.add),
        label: const Text('Catat'),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
