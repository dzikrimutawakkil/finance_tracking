import 'dart:convert';
import 'dart:io';
import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/storage_keys.dart';
import '../../../core/services/storage_service.dart';
import '../../../data/repositories/finance_repository.dart';

class SettingsController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxString statusMessage = ''.obs;
  final RxBool isSuccess = false.obs;

  late final StorageService _storage;

  @override
  void onInit() {
    super.onInit();
    _storage = Get.find<StorageService>();
  }

  /// Backup semua data Hive ke file JSON
  Future<void> backupData() async {
    try {
      isLoading.value = true;
      statusMessage.value = 'Membuat backup...';
      isSuccess.value = false;

      final backupData = <String, dynamic>{
        'version': 1,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'data': <String, dynamic>{},
      };

      // Backup categories
      final categoriesMap = <String, dynamic>{};
      for (final key in _storage.categoriesBox.keys) {
        categoriesMap[key.toString()] = _storage.categoriesBox.get(key);
      }
      backupData['data'][StorageKeys.categoriesBox] = categoriesMap;

      // Backup pockets
      final pocketsMap = <String, dynamic>{};
      for (final key in _storage.pocketsBox.keys) {
        pocketsMap[key.toString()] = _storage.pocketsBox.get(key);
      }
      backupData['data'][StorageKeys.pocketsBox] = pocketsMap;

      // Backup transactions
      final transactionsMap = <String, dynamic>{};
      for (final key in _storage.transactionsBox.keys) {
        transactionsMap[key.toString()] = _storage.transactionsBox.get(key);
      }
      backupData['data'][StorageKeys.transactionsBox] = transactionsMap;

      // Backup settings
      final settingsMap = <String, dynamic>{};
      for (final key in _storage.settingsBox.keys) {
        settingsMap[key.toString()] = _storage.settingsBox.get(key);
      }
      backupData['data'][StorageKeys.settingsBox] = settingsMap;

      // Generate JSON string
      final jsonString = const JsonEncoder.withIndent('  ').convert(backupData);
      final fileName = 'finance_backup_${DateTime.now().millisecondsSinceEpoch}.json';

      // Show dialog to choose action
      final action = await showBackupActionDialog();

      if (action == null) {
        statusMessage.value = 'Backup dibatalkan';
        isLoading.value = false;
        return;
      }

      if (action == BackupAction.saveToDownloads) {
        await _saveToDownloads(jsonString, fileName);
      } else if (action == BackupAction.saveAndShare) {
        await _saveToDownloads(jsonString, fileName);
        await _shareFile(fileName);
      }
    } catch (e) {
      statusMessage.value = 'Gagal backup: $e';
      isSuccess.value = false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Show backup action selection dialog with clean UI
  Future<BackupAction?> showBackupActionDialog() async {
    return await Get.dialog<BackupAction>(
      const _CleanBackupDialog(),
      barrierDismissible: false,
    );
  }

  /// Save backup file to Downloads folder
  Future<void> _saveToDownloads(String jsonString, String fileName) async {
    try {
      statusMessage.value = 'Menyimpan ke folder Unduhan...';

      // Request storage permission for Android
      if (Platform.isAndroid) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          if (await Permission.manageExternalStorage.isGranted == false) {
            await Permission.manageExternalStorage.request();
          }
        }
      }

      // Get Downloads directory
      Directory? downloadsDir;
      if (Platform.isAndroid) {
        downloadsDir = Directory('/storage/emulated/0/Download');
        if (!await downloadsDir.exists()) {
          downloadsDir = await getExternalStorageDirectory();
        }
      } else {
        downloadsDir = await getApplicationDocumentsDirectory();
      }

      if (downloadsDir == null || !await downloadsDir.exists()) {
        downloadsDir = await getApplicationDocumentsDirectory();
      }

      final file = File('${downloadsDir.path}/$fileName');
      await file.writeAsString(jsonString);

      statusMessage.value = 'Backup berhasil disimpan ke Unduhan';
      isSuccess.value = true;
    } catch (e) {
      // Fallback to app documents
      try {
        final appDir = await getApplicationDocumentsDirectory();
        final file = File('${appDir.path}/$fileName');
        await file.writeAsString(jsonString);
        statusMessage.value = 'Backup disimpan ke penyimpanan aplikasi';
        isSuccess.value = true;
      } catch (e2) {
        throw Exception('Gagal menyimpan file: $e2');
      }
    }
  }

  /// Share file using share_plus
  Future<void> _shareFile(String fileName) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final file = File('${appDir.path}/$fileName');

      if (!await file.exists()) {
        throw Exception('File tidak ditemukan');
      }

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Backup Dompet Rencana 2027',
        subject: 'Backup Data Keuangan',
      );

      statusMessage.value = 'Backup berhasil dibagikan!';
      isSuccess.value = true;
    } catch (e) {
      throw Exception('Gagal membagikan: $e');
    }
  }

  /// Restore data dari file JSON
  Future<void> restoreData() async {
    try {
      isLoading.value = true;
      statusMessage.value = 'Memilih file backup...';
      isSuccess.value = false;

      // Buka file picker
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        dialogTitle: 'Pilih File Backup',
      );

      if (result == null || result.files.isEmpty) {
        statusMessage.value = 'Tidak ada file yang dipilih';
        isLoading.value = false;
        return;
      }

      final file = File(result.files.single.path!);
      statusMessage.value = 'Membaca file backup...';

      final jsonString = await file.readAsString();
      final Map<String, dynamic> backupData = jsonDecode(jsonString);

      // Validasi struktur backup
      if (backupData['data'] == null) {
        throw const FormatException('Format file backup tidak valid');
      }

      final data = backupData['data'] as Map<String, dynamic>;

      // Konfirmasi sebelum restore
      final confirm = await showConfirmDialog(
        title: 'Konfirmasi Restore',
        message: 'Restore akan mengganti SEMUA data saat ini (kategori, tabungan, transaksi, pengaturan). '
            'Data lama tidak dapat dikembalikan. Lanjutkan?',
        confirmText: 'Restore',
        confirmColor: Colors.orange,
        isDestructive: true,
      );

      if (confirm != true) {
        statusMessage.value = 'Restore dibatalkan';
        isLoading.value = false;
        return;
      }

      statusMessage.value = 'Memulihkan data...';

      // Clear existing data
      await _storage.categoriesBox.clear();
      await _storage.pocketsBox.clear();
      await _storage.transactionsBox.clear();
      await _storage.settingsBox.clear();

      // Restore categories
      final categoriesData = data[StorageKeys.categoriesBox] as Map<String, dynamic>?;
      if (categoriesData != null) {
        for (final entry in categoriesData.entries) {
          await _storage.categoriesBox.put(entry.key, entry.value);
        }
      }

      // Restore pockets
      final pocketsData = data[StorageKeys.pocketsBox] as Map<String, dynamic>?;
      if (pocketsData != null) {
        for (final entry in pocketsData.entries) {
          await _storage.pocketsBox.put(entry.key, entry.value);
        }
      }

      // Restore transactions
      final transactionsData = data[StorageKeys.transactionsBox] as Map<String, dynamic>?;
      if (transactionsData != null) {
        for (final entry in transactionsData.entries) {
          await _storage.transactionsBox.put(entry.key, entry.value);
        }
      }

      // Restore settings
      final settingsData = data[StorageKeys.settingsBox] as Map<String, dynamic>?;
      if (settingsData != null) {
        for (final entry in settingsData.entries) {
          await _storage.settingsBox.put(entry.key, entry.value);
        }
      }

      // Reload repository
      final repository = Get.find<FinanceRepository>();
      await repository.reloadAll();

      statusMessage.value = 'Restore berhasil! Data telah dipulihkan.';
      isSuccess.value = true;
    } catch (e) {
      statusMessage.value = 'Gagal restore: $e';
      isSuccess.value = false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Show a clean confirmation dialog
  Future<bool?> showConfirmDialog({
    required String title,
    required String message,
    required String confirmText,
    Color? confirmColor,
    bool isDestructive = false,
    String cancelText = 'Batal',
  }) async {
    return await Get.dialog<bool>(
      _CleanConfirmDialog(
        title: title,
        message: message,
        confirmText: confirmText,
        confirmColor: confirmColor,
        isDestructive: isDestructive,
        cancelText: cancelText,
      ),
      barrierDismissible: false,
    );
  }

  /// Clear status message setelah delay
  void clearStatus() {
    Future.delayed(const Duration(seconds: 3), () {
      if (statusMessage.value.isNotEmpty) {
        statusMessage.value = '';
      }
    });
  }
}

enum BackupAction {
  saveToDownloads,
  saveAndShare,
}

/// ============================================================================
/// Clean Custom Dialog Widgets
/// ============================================================================

class _CleanBackupDialog extends StatelessWidget {
  const _CleanBackupDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: colorScheme.surface,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.backup_outlined,
                    color: colorScheme.onPrimaryContainer,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Backup Data',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Pilih cara menyimpan file backup',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Option 1: Save to Downloads
            _BackupActionTile(
              icon: Icons.download_outlined,
              iconColor: colorScheme.primary,
              title: 'Simpan ke Unduhan',
              subtitle: 'File disimpan ke folder Download perangkat',
              onTap: () => Get.back(result: BackupAction.saveToDownloads),
            ),

            const SizedBox(height: 12),

            // Option 2: Save & Share
            _BackupActionTile(
              icon: Icons.save_alt_outlined,
              iconColor: colorScheme.secondary,
              title: 'Simpan & Bagikan',
              subtitle: 'Simpan ke Unduhan lalu bagikan ke aplikasi lain',
              onTap: () => Get.back(result: BackupAction.saveAndShare),
            ),

            const SizedBox(height: 24),

            // Cancel button
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Get.back(result: null),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  foregroundColor: colorScheme.onSurfaceVariant,
                ),
                child: Text(
                  'Batal',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackupActionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _BackupActionTile({
    Key? key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colorScheme.outline.withOpacity(0.3),
              width: 1,
            ),
            color: colorScheme.surfaceVariant.withOpacity(0.3),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: colorScheme.onSurfaceVariant,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CleanConfirmDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmText;
  final Color? confirmColor;
  final bool isDestructive;
  final String cancelText;

  const _CleanConfirmDialog({
    Key? key,
    required this.title,
    required this.message,
    required this.confirmText,
    this.confirmColor,
    this.isDestructive = false,
    this.cancelText = 'Batal',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final effectiveConfirmColor = confirmColor ?? (isDestructive ? Colors.red : colorScheme.primary);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: colorScheme.surface,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Icon header
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: effectiveConfirmColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isDestructive ? Icons.warning_amber_rounded : Icons.help_outline,
                color: effectiveConfirmColor,
                size: 28,
              ),
            ),

            const SizedBox(height: 16),

            // Title
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 12),

            // Message
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 24),

            // Buttons - horizontal layout
            Row(
              children: [
                // Cancel button
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(result: false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(color: colorScheme.outline),
                      foregroundColor: colorScheme.onSurface,
                    ),
                    child: Text(
                      cancelText,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Confirm button
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Get.back(result: true),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: effectiveConfirmColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                    ),
                    child: Text(
                      confirmText,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}