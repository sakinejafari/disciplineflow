import 'dart:io';
import 'dart:convert';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:path_provider/path_provider.dart';
import 'package:archive/archive.dart';
import 'package:path/path.dart' as path;
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;

class BackupService {
  static const String BACKUP_FOLDER = 'DisciplineFlow_Backups';

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['https://www.googleapis.com/auth/drive.file'],
  );

  drive.DriveApi? _driveApi;
  bool _isAuthenticated = false;

  // ==========================================
  // 🔐 Authentication
  // ==========================================

  Future<bool> signIn() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) return false;

      final auth = await account.authentication;
      final accessToken = auth.accessToken;
      if (accessToken == null) return false;

      // Create client with header
      final client = http.Client();

      //  Set header in the client itself
// For googleapis we need to use AuthClient
      _driveApi = drive.DriveApi(client);

      _isAuthenticated = true;
      return true;
    } catch (e) {
      print('Sign in error: $e');
      return false;
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    _isAuthenticated = false;
    _driveApi = null;
  }

  bool get isAuthenticated => _isAuthenticated;

  // ==========================================
  // 📤 Create a backup
  // ==========================================

  Future<String?> createBackup() async {
    if (!_isAuthenticated) {
      throw Exception('Not authenticated');
    }

    try {
      final backupData = await _collectAllData();
      final jsonString = jsonEncode(backupData);

      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
      final fileName = 'backup_${timestamp}.json';
      final tempFile = File('${tempDir.path}/$fileName');
      await tempFile.writeAsString(jsonString);

      final zipFile = await _compressFile(tempFile);
      final fileId = await _uploadToDrive(zipFile);

      await tempFile.delete();
      await zipFile.delete();

      return fileId;
    } catch (e) {
      print('Backup error: $e');
      return null;
    }
  }

  // ==========================================
  // 📥 Collect data from Hive
  // ==========================================

  Future<Map<String, dynamic>> _collectAllData() async {
    final data = <String, dynamic>{};

    final boxNames = [
      'todos',
      'habits',
      'planner_tasks',
      'restrictions',
      'screen_time_entries',
      'progress_entries',
      'appRestrictions',
      'userProfile',
    ];

    for (final name in boxNames) {
      try {
        final box = await Hive.openBox(name);
        data[name] = box.toMap();
        await box.close();
      } catch (e) {
        data[name] = {};
      }
    }

    data['metadata'] = {
      'appName': 'DisciplineFlow',
      'version': '1.0.0',
      'createdAt': DateTime.now().toIso8601String(),
      'platform': Platform.operatingSystem,
    };

    return data;
  }

  // ==========================================
  // 📦Compression
  // ==========================================

  Future<File> _compressFile(File file) async {
    final bytes = await file.readAsBytes();
    final archive = Archive();
    archive.addFile(ArchiveFile(
      path.basename(file.path),
      bytes.length,
      bytes,
    ));

    final zipData = ZipEncoder().encode(archive);
    final zipFile = File('${file.path}.zip');
    await zipFile.writeAsBytes(zipData!);
    return zipFile;
  }

  // ==========================================
  // ☁️ Upload to Google Drive
  // ==========================================

  Future<String> _uploadToDrive(File file) async {
    if (_driveApi == null) throw Exception('Drive API not initialized');

    final folderId = await _getOrCreateBackupFolder();

    final driveFile = drive.File()
      ..name = path.basename(file.path)
      ..parents = [folderId];

    final media = drive.Media(
      file.openRead(),
      file.lengthSync(),
    );

    final result = await _driveApi!.files.create(
      driveFile,
      uploadMedia: media,
    );

    return result.id!;
  }

  // ==========================================
  // 📁Create backup folder in Drive
  // ==========================================

  Future<String> _getOrCreateBackupFolder() async {
    if (_driveApi == null) throw Exception('Drive API not initialized');

    final query =
        "name = '$BACKUP_FOLDER' and mimeType = 'application/vnd.google-apps.folder' and trashed = false";
    final response = await _driveApi!.files.list(q: query, spaces: 'drive');

    if (response.files != null && response.files!.isNotEmpty) {
      return response.files!.first.id!;
    }

    final folder = drive.File()
      ..name = BACKUP_FOLDER
      ..mimeType = 'application/vnd.google-apps.folder';

    final result = await _driveApi!.files.create(folder);
    return result.id!;
  }

  // ==========================================
  // 📋 Get backup list
  // ==========================================

  Future<List<drive.File>> getBackupList() async {
    if (_driveApi == null) throw Exception('Not authenticated');

    final folderId = await _getOrCreateBackupFolder();
    final query = "'$folderId' in parents and trashed = false";
    final response = await _driveApi!.files.list(
      q: query,
      orderBy: 'createdTime desc',
    );

    return response.files ?? [];
  }

  // ==========================================
  // 📥 Restore backup
  // ==========================================

  Future<bool> restoreBackup(String fileId) async {
    if (_driveApi == null) throw Exception('Not authenticated');

    try {
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/restore_temp.zip');

      await _downloadFile(fileId, tempFile);
      final extractedFile = await _extractZip(tempFile);

      final jsonString = await extractedFile.readAsString();
      final backupData = jsonDecode(jsonString) as Map<String, dynamic>;

      await _restoreDataToHive(backupData);

      await tempFile.delete();
      await extractedFile.delete();

      return true;
    } catch (e) {
      print('Restore error: $e');
      return false;
    }
  }

  // ==========================================
  // 📥 Download file
  // ==========================================

  Future<void> _downloadFile(String fileId, File destination) async {
    if (_driveApi == null) throw Exception('Drive API not initialized');

    try {
      final response = await _driveApi!.files.get(
        fileId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      );

      final bytes = await _readStream(response);

      await destination.writeAsBytes(bytes);
    } catch (e) {
      print('Download error: $e');
      throw Exception('Download failed');
    }
  }

  // ==========================================
  // 🔧 Helper: Reading Stream
  // ==========================================

  Future<List<int>> _readStream(dynamic response) async {
    final List<int> bytes = [];

    try {
      final stream = response as Stream<List<int>>;
      await for (final chunk in stream) {
        bytes.addAll(chunk);
      }
    } catch (e) {
      print('Stream read error: $e');
    }

    return bytes;
  }

  // ==========================================
  // 📦 Extract ZIP
  // ==========================================

  Future<File> _extractZip(File zipFile) async {
    final bytes = await zipFile.readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);

    final tempDir = await getTemporaryDirectory();
    final jsonFile = archive.files.firstWhere(
      (f) => f.name.endsWith('.json'),
    );

    final extractedFile = File('${tempDir.path}/${jsonFile.name}');
    await extractedFile.writeAsBytes(jsonFile.content as List<int>);
    return extractedFile;
  }

  // ==========================================
  // 🔄 Restore to Hive
  // ==========================================

  Future<void> _restoreDataToHive(Map<String, dynamic> backupData) async {
    for (final entry in backupData.entries) {
      if (entry.key == 'metadata') continue;

      try {
        final box = await Hive.openBox(entry.key);
        await box.clear();
        await box.putAll(entry.value as Map<String, dynamic>);
        await box.close();
      } catch (e) {
        print('Error restoring ${entry.key}: $e');
      }
    }
  }

  // ==========================================
  // 🗑️ Delete backup
  // ==========================================

  Future<bool> deleteBackup(String fileId) async {
    if (_driveApi == null) throw Exception('Not authenticated');

    try {
      await _driveApi!.files.delete(fileId);
      return true;
    } catch (e) {
      print('Delete error: $e');
      return false;
    }
  }
}
