import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/page_header.dart';
import '../controllers/settings_controller.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../data/repositories/finance_repository.dart';
import '../../home/controllers/home_controller.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomeController>();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverPageHeader(currentTab: 4),
          SliverToBoxAdapter(
            child: ListView(
              padding: const EdgeInsets.all(16),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                // Privacy & Security Section
                _buildSectionHeader('Privasi & Keamanan'),
                const SizedBox(height: 12),

                Obx(() => _buildSettingsCard(
                      icon: homeController.hideAmounts ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      title: homeController.hideAmounts ? 'Tampilkan Nominal' : 'Sembunyikan Nominal',
                      subtitle: homeController.hideAmounts
                          ? 'Nominal tersembunyi (mode bank). Ketuk untuk menampilkan.'
                          : 'Nominal terlihat. Ketuk untuk menyembunyikan seperti aplikasi bank.',
                      onTap: homeController.toggleHideAmounts,
                      isLoading: false,
                      isDestructive: false,
                    )),

                const SizedBox(height: 24),

                // Backup & Restore Section
                _buildSectionHeader('Backup & Restore Data'),
                const SizedBox(height: 12),

                _buildSettingsCard(
                  icon: Icons.backup_outlined,
                  title: 'Backup Data',
                  subtitle: 'Simpan salinan semua data ke file JSON',
                  onTap: _handleBackup,
                  isLoading: controller.isLoading.value,
                  loadingText: 'Membuat backup...',
                ),

                const SizedBox(height: 12),

                _buildSettingsCard(
                  icon: Icons.restore_outlined,
                  title: 'Restore Data',
                  subtitle: 'Pulihkan data dari file backup JSON',
                  onTap: _handleRestore,
                  isLoading: controller.isLoading.value,
                  loadingText: 'Memulihkan data...',
                  isDestructive: true,
                ),

                const SizedBox(height: 24),

                // Info Section
                _buildSectionHeader('Informasi'),
                const SizedBox(height: 12),

                _buildInfoCard(),

                const SizedBox(height: 24),

                // Danger Zone
                _buildSectionHeader('Zona Bahaya'),
                const SizedBox(height: 12),

                _buildSettingsCard(
                  icon: Icons.delete_forever_outlined,
                  title: 'Reset Semua Data',
                  subtitle: 'Hapus semua data dan kembalikan ke default',
                  onTap: _handleResetAll,
                  isLoading: false,
                  isDestructive: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.grey,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildSettingsCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required bool isLoading,
    String? loadingText,
    bool isDestructive = false,
  }) {
    final color = isDestructive ? Colors.red : null;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isDestructive ? Colors.red.withOpacity(0.3) : Colors.grey.withOpacity(0.2),
        ),
      ),
      child: InkWell(
        onTap: isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (color ?? Theme.of(Get.context!).primaryColor).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color ?? Theme.of(Get.context!).primaryColor, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Icon(
                  Icons.chevron_right,
                  color: Colors.grey[400],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildInfoRow('Versi Aplikasi', '1.0.0+1'),
            const Divider(height: 20),
            _buildInfoRow('Penyimpanan', 'Hive (Offline-First)'),
            const Divider(height: 20),
            _buildInfoRow('Format Backup', 'JSON'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  void _handleBackup() async {
    await controller.backupData();
    _showStatusSnackbar();
  }

  void _handleRestore() async {
    await controller.restoreData();
    _showStatusSnackbar();
  }

  void _handleResetAll() async {
    final confirm = await controller.showConfirmDialog(
      title: 'Reset Semua Data',
      message: 'Ini akan menghapus SEMUA data: kategori, tabungan, transaksi, dan pengaturan. '
          'Data default (kategori bawaan & tabungan contoh) akan dibuat ulang. '
          'Tindakan ini TIDAK DAPAT DIBATALKAN. Lanjutkan?',
      confirmText: 'Reset Semua',
      confirmColor: Colors.red,
      isDestructive: true,
    );

    if (confirm != true) return;

    try {
      // Clear all boxes
      final storage = Get.find<StorageService>();
      await storage.categoriesBox.clear();
      await storage.pocketsBox.clear();
      await storage.transactionsBox.clear();
      await storage.settingsBox.clear();

      // Re-seed default data
      final repository = Get.find<FinanceRepository>();
      await repository.reseedIfNeeded();
      await repository.reloadAll();

      Get.snackbar(
        'Berhasil',
        'Semua data telah direset ke default',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal reset data: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  void _showStatusSnackbar() {
    if (controller.statusMessage.value.isNotEmpty) {
      Get.snackbar(
        controller.isSuccess.value ? 'Berhasil' : 'Gagal',
        controller.statusMessage.value,
        backgroundColor: controller.isSuccess.value ? Colors.green : Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
      );
      controller.clearStatus();
    }
  }
}