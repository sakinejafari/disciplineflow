import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import '../../core/themes/app_colors.dart';
import '../../services/backup_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final BackupService _backupService = BackupService();
  bool _isLoading = false;
  List<drive.File> _backups = [];

  // ==========================================
  // 📤 Backup
  // ==========================================

  Future<void> _createBackup() async {
    setState(() => _isLoading = true);

    try {
      if (!_backupService.isAuthenticated) {
        final signedIn = await _backupService.signIn();
        if (!signedIn) {
          _showSnackbar('❌ Failed to sign in to Google Drive', AppColors.error);
          setState(() => _isLoading = false);
          return;
        }
      }

      final fileId = await _backupService.createBackup();

      if (fileId != null) {
        _showSnackbar('✅ Backup created successfully!', AppColors.success);
      } else {
        _showSnackbar('❌ Failed to create backup', AppColors.error);
      }
    } catch (e) {
      _showSnackbar('❌ Error: ${e.toString()}', AppColors.error);
    }

    setState(() => _isLoading = false);
  }

  // ==========================================
  // 📋Show backup list
  // ==========================================

  Future<void> _showBackupList() async {
    setState(() => _isLoading = true);

    try {
      if (!_backupService.isAuthenticated) {
        final signedIn = await _backupService.signIn();
        if (!signedIn) {
          _showSnackbar('❌ Failed to sign in to Google Drive', AppColors.error);
          setState(() => _isLoading = false);
          return;
        }
      }

      _backups = await _backupService.getBackupList();

      if (_backups.isEmpty) {
        _showSnackbar('📭 No backups found', AppColors.warning);
      } else {
        _showBackupDialog();
      }
    } catch (e) {
      _showSnackbar('❌ Error: ${e.toString()}', AppColors.error);
    }

    setState(() => _isLoading = false);
  }

  // ==========================================
  // 📥 Restore backup
  // ==========================================

  Future<void> _restoreBackup(String fileId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        title: const Text('⚠️ Restore Backup?'),
        content: const Text(
          'This will replace ALL current data with the backup data.\n\n'
          'Are you sure you want to continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warning,
              foregroundColor: Colors.white,
            ),
            child: const Text('Restore'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      final success = await _backupService.restoreBackup(fileId);

      if (success) {
        _showSnackbar('✅ Backup restored successfully!', AppColors.success);
        if (mounted) Navigator.pop(context);
      } else {
        _showSnackbar('❌ Restore failed', AppColors.error);
      }
    } catch (e) {
      _showSnackbar('❌ Error: ${e.toString()}', AppColors.error);
    }

    setState(() => _isLoading = false);
  }

  // ==========================================
  // 🗑️Delete backup
  // ==========================================

  Future<void> _deleteBackup(String fileId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        title: const Text('🗑️ Delete Backup?'),
        content: const Text('Are you sure you want to delete this backup?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      final success = await _backupService.deleteBackup(fileId);

      if (success) {
        _showSnackbar('✅ Backup deleted', AppColors.success);
        _backups = await _backupService.getBackupList();
        if (_backups.isNotEmpty && mounted) {
          _showBackupDialog();
        }
      } else {
        _showSnackbar('❌ Delete failed', AppColors.error);
      }
    } catch (e) {
      _showSnackbar('❌ Error: ${e.toString()}', AppColors.error);
    }

    setState(() => _isLoading = false);
  }

  // ==========================================
  // 📱Backup list dialog
  // ==========================================

  void _showBackupDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.divider),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '📋 Your Backups',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  Text(
                    '${_backups.length} files',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Expanded(
              child: _backups.isEmpty
                  ? const Center(child: Text('No backups found'))
                  : ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.all(8),
                      itemCount: _backups.length,
                      itemBuilder: (context, index) {
                        final backup = _backups[index];
                        final date =
                            backup.createdTime?.toLocal() ?? DateTime.now();

                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                              color: AppColors.divider.withOpacity(0.5),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.backup,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      backup.name ?? 'Backup',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '📅 ${_formatDate(date)}',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                    if (backup.size != null)
                                      Text(
                                        '📦 ${_formatSize(backup.size!)}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.restore,
                                      color: AppColors.success,
                                    ),
                                    onPressed: () => _restoreBackup(backup.id!),
                                    tooltip: 'Restore',
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: AppColors.error,
                                    ),
                                    onPressed: () => _deleteBackup(backup.id!),
                                    tooltip: 'Delete',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // 🔧 Helper Functions
  // ==========================================

  String _formatDate(DateTime date) {
    return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _formatSize(dynamic size) {
    if (size == null) return '0 B';

    int bytes;
    if (size is String) {
      bytes = int.tryParse(size) ?? 0;
    } else {
      bytes = size as int;
    }

    if (bytes < 1024) return '$bytes B';
    if (bytes < 1048576) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / 1048576).toStringAsFixed(1)} MB';
  }

  void _showSnackbar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==========================================
  // 🏗️ Build
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Backup & Sync'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_backupService.isAuthenticated)
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await _backupService.signOut();
                _showSnackbar(
                    'Signed out from Google Drive', AppColors.textSecondary);
              },
              tooltip: 'Sign out from Google Drive',
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.cloud_upload, color: AppColors.primary),
                      SizedBox(width: 8),
                      Text(
                        'Backup to Google Drive',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _backupService.isAuthenticated
                        ? '✅ Connected to Google Drive'
                        : '🔴 Not connected',
                    style: TextStyle(
                      color: _backupService.isAuthenticated
                          ? AppColors.success
                          : AppColors.error,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Save all your data to Google Drive for safe keeping.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isLoading ? null : _createBackup,
                          icon: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.cloud_upload),
                          label: Text(
                            _isLoading ? 'Creating...' : 'Create Backup',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: _isLoading ? null : _showBackupList,
                        icon: const Icon(Icons.list),
                        label: const Text('View Backups'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: AppColors.textSecondary),
                      SizedBox(width: 8),
                      Text(
                        'About Backup',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Backups include all your data: Todos, Habits, Tasks, and Settings\n'
                    '• Files are encrypted and stored securely in your Google Drive\n'
                    '• You can restore any backup from the list\n'
                    '• Backups are compressed to save space',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
