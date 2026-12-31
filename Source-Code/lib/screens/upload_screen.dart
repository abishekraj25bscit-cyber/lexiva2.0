import 'package:material_ui/material_ui.dart';

import '../core/app_error.dart';
import '../models/uploaded_file.dart';
import '../services/storage_service.dart';
import '../theme/app_colors.dart';
import '../widgets/error_state_view.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final StorageService _storage = LocalStorageService();

  List<UploadedFile> _files = [];
  String? _selectedName;
  String _selectedType = 'image';
  int _selectedSize = 0;

  bool _isUploading = false;
  double _uploadProgress = 0;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    final files = await _storage.listFiles();
    if (!mounted) return;
    setState(() => _files = files);
  }

  void _selectSampleFile({
    required String name,
    required String type,
    required int sizeBytes,
  }) {
    setState(() {
      _selectedName = name;
      _selectedType = type;
      _selectedSize = sizeBytes;
      _errorMessage = null;
      _uploadProgress = 0;
    });
  }

  Future<void> _uploadSelected() async {
    final name = _selectedName;
    if (name == null) return;

    setState(() {
      _isUploading = true;
      _uploadProgress = 0;
      _errorMessage = null;
    });

    try {
      await _storage.uploadFile(
        name: name,
        type: _selectedType,
        sizeBytes: _selectedSize,
        onProgress: (progress) {
          if (!mounted) return;
          setState(() => _uploadProgress = progress);
        },
      );
      if (!mounted) return;
      setState(() {
        _isUploading = false;
        _selectedName = null;
        _selectedSize = 0;
      });
      await _loadFiles();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Uploaded "$name" successfully.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      final appError = AppError.from(e);
      setState(() {
        _isUploading = false;
        _errorMessage = appError.message;
      });
      showErrorSnackBar(
        context,
        appError,
        onRetry: appError.canRetry ? _uploadSelected : null,
      );
    }
  }

  Future<void> _deleteFile(UploadedFile file) async {
    await _storage.deleteFile(file.id);
    await _loadFiles();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Uploads')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            // File picker actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isUploading
                        ? null
                        : () => _selectSampleFile(
                              name: 'lexiva_cover.png',
                              type: 'image',
                              sizeBytes: 1420 * 1024,
                            ),
                    icon: const Icon(Icons.image_outlined),
                    label: const Text('Pick Image'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isUploading
                        ? null
                        : () => _selectSampleFile(
                              name: 'project_brief.pdf',
                              type: 'document',
                              sizeBytes: 640 * 1024,
                            ),
                    icon: const Icon(Icons.description_outlined),
                    label: const Text('Pick Document'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Selected file preview & upload progress
            if (_selectedName != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: (_selectedType == 'image'
                                      ? AppColors.primary
                                      : AppColors.secondary)
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              _selectedType == 'image'
                                  ? Icons.image_rounded
                                  : Icons.picture_as_pdf_rounded,
                              color: _selectedType == 'image'
                                  ? AppColors.primary
                                  : AppColors.secondary,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedName!,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${_selectedType.toUpperCase()} • ${(_selectedSize / 1024).toStringAsFixed(0)} KB',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (_isUploading) ...[
                        const SizedBox(height: 16),
                        LinearProgressIndicator(value: _uploadProgress),
                        const SizedBox(height: 6),
                        Text(
                          'Uploading ${(100 * _uploadProgress).round()}%',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ],
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _errorMessage!,
                          style: TextStyle(color: colors.error),
                        ),
                      ],
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: _isUploading ? null : _uploadSelected,
                        icon: const Icon(Icons.cloud_upload_outlined),
                        label: Text(
                          _isUploading ? 'Uploading...' : 'Upload File',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Uploaded files list
            Text(
              'Uploaded Files',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            if (_files.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Column(
                  children: [
                    Icon(
                      Icons.cloud_done_outlined,
                      size: 44,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No files uploaded yet.',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              )
            else
              ..._files.map(
                (file) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: (file.isImage
                                  ? AppColors.primary
                                  : AppColors.secondary)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          file.isImage
                              ? Icons.image_rounded
                              : Icons.description_rounded,
                          color: file.isImage
                              ? AppColors.primary
                              : AppColors.secondary,
                        ),
                      ),
                      title: Text(
                        file.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        file.formattedSize,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      trailing: IconButton(
                        tooltip: 'Delete file',
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: colors.error,
                        ),
                        onPressed: () => _deleteFile(file),
                      ),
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
