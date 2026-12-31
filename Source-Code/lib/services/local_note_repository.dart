import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/lexiva_note.dart';
import 'note_repository.dart';

/// Offline-first implementation of [NoteRepository] backed by
/// [SharedPreferences] JSON storage.
class LocalNoteRepository implements NoteRepository {
  static const String _storageKey = 'lexiva_db_notes_v1';

  Future<List<LexivaNote>> _readAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => LexivaNote.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> _writeAll(List<LexivaNote> notes) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(notes.map((n) => n.toMap()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  @override
  Future<List<LexivaNote>> getAll() async {
    final notes = await _readAll();
    notes.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return notes;
  }

  @override
  Future<LexivaNote?> getById(String id) async {
    final notes = await _readAll();
    for (final note in notes) {
      if (note.id == id) return note;
    }
    return null;
  }

  @override
  Future<LexivaNote> create({
    required String title,
    required String content,
    String category = 'General',
    bool isPinned = false,
  }) async {
    final now = DateTime.now();
    final note = LexivaNote(
      id: now.microsecondsSinceEpoch.toString(),
      title: title.trim(),
      content: content.trim(),
      category: category.trim().isEmpty ? 'General' : category.trim(),
      createdAt: now,
      updatedAt: now,
      isPinned: isPinned,
    );

    final notes = await _readAll();
    notes.insert(0, note);
    await _writeAll(notes);
    return note;
  }

  @override
  Future<LexivaNote> update(LexivaNote note) async {
    final notes = await _readAll();
    final index = notes.indexWhere((n) => n.id == note.id);
    if (index == -1) {
      throw StateError('Note with id "${note.id}" not found.');
    }

    final updated = note.copyWith(updatedAt: DateTime.now());
    notes[index] = updated;
    await _writeAll(notes);
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    final notes = await _readAll();
    notes.removeWhere((n) => n.id == id);
    await _writeAll(notes);
  }

  @override
  Future<List<LexivaNote>> search(String query) async {
    final q = query.trim().toLowerCase();
    final notes = await getAll();
    if (q.isEmpty) return notes;

    return notes
        .where(
          (n) =>
              n.title.toLowerCase().contains(q) ||
              n.content.toLowerCase().contains(q) ||
              n.category.toLowerCase().contains(q),
        )
        .toList();
  }
}
