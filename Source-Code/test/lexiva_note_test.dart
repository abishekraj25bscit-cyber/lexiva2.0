import 'package:flutter_test/flutter_test.dart';
import 'package:lexiva/models/lexiva_note.dart';
import 'package:lexiva/models/uploaded_file.dart';

void main() {
  group('LexivaNote', () {
    test('serializes and deserializes cleanly', () {
      final now = DateTime(2026, 12, 31, 15, 0);
      final note = LexivaNote(
        id: 'n1',
        title: 'Launch Plan',
        content: 'Ship LEXIVA v1.0.0',
        category: 'Planning',
        createdAt: now,
        updatedAt: now,
        isPinned: true,
      );

      final restored = LexivaNote.fromMap(note.toMap());
      expect(restored.id, note.id);
      expect(restored.title, note.title);
      expect(restored.content, note.content);
      expect(restored.category, note.category);
      expect(restored.isPinned, isTrue);
      expect(restored.createdAt, now);
    });

    test('copyWith updates only specified fields', () {
      final now = DateTime(2026, 12, 31);
      final note = LexivaNote(
        id: 'n2',
        title: 'Old Title',
        content: 'Body',
        category: 'Notes',
        createdAt: now,
        updatedAt: now,
      );
      final updated = note.copyWith(title: 'New Title', isPinned: true);
      expect(updated.title, 'New Title');
      expect(updated.content, 'Body');
      expect(updated.isPinned, isTrue);
    });
  });

  group('UploadedFile', () {
    test('formats byte, KB, and MB sizes properly', () {
      final now = DateTime(2026, 12, 31);
      expect(
        UploadedFile(
          id: '1',
          name: 'a.txt',
          type: 'document',
          sizeBytes: 512,
          uploadedAt: now,
        ).formattedSize,
        '512 B',
      );
      expect(
        UploadedFile(
          id: '2',
          name: 'b.pdf',
          type: 'document',
          sizeBytes: 2048,
          uploadedAt: now,
        ).formattedSize,
        '2.0 KB',
      );
      expect(
        UploadedFile(
          id: '3',
          name: 'c.png',
          type: 'image',
          sizeBytes: 2 * 1024 * 1024,
          uploadedAt: now,
        ).formattedSize,
        '2.0 MB',
      );
    });
  });
}
