import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/uploaded_file.dart';

/// Abstract storage service contract mirroring Firebase Storage.
abstract interface class StorageService {
  Future<List<UploadedFile>> listFiles();

  Future<UploadedFile> uploadFile({
    required String name,
    required String type,
    required int sizeBytes,
    void Function(double progress)? onProgress,
  });

  Future<void> deleteFile(String id);
}

/// Offline-first [StorageService] with simulated upload progress and
/// persistent metadata storage in [SharedPreferences].
class LocalStorageService implements StorageService {
  static const String _storageKey = 'lexiva_uploaded_files_v1';
  static const int maxFileSizeBytes = 20 * 1024 * 1024; // 20 MB

  Future<List<UploadedFile>> _readAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => UploadedFile.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> _writeAll(List<UploadedFile> files) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(files.map((f) => f.toMap()).toList()),
    );
  }

  @override
  Future<List<UploadedFile>> listFiles() async {
    final files = await _readAll();
    files.sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
    return files;
  }

  @override
  Future<UploadedFile> uploadFile({
    required String name,
    required String type,
    required int sizeBytes,
    void Function(double progress)? onProgress,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw const FormatException('File name cannot be empty.');
    }
    if (sizeBytes <= 0 || sizeBytes > maxFileSizeBytes) {
      throw const FormatException('File size must be between 1 B and 20 MB.');
    }

    for (var step = 1; step <= 5; step++) {
      await Future<void>.delayed(const Duration(milliseconds: 180));
      onProgress?.call(step / 5);
    }

    final file = UploadedFile(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: trimmedName,
      type: type,
      sizeBytes: sizeBytes,
      uploadedAt: DateTime.now(),
      url: 'local://uploads/$trimmedName',
    );

    final files = await _readAll();
    files.insert(0, file);
    await _writeAll(files);
    return file;
  }

  @override
  Future<void> deleteFile(String id) async {
    final files = await _readAll();
    files.removeWhere((f) => f.id == id);
    await _writeAll(files);
  }
}
