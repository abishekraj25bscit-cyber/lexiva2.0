import '../models/lexiva_note.dart';

/// Collection path constants matching the recommended Firestore schema:
///   `users/{userId}/notes/{noteId}`
abstract final class DbCollections {
  static const String users = 'users';
  static const String notes = 'notes';
  static const String preferences = 'preferences';
}

/// Abstract repository contract for LEXIVA data operations.
///
/// Swap [LocalNoteRepository] for a Firestore implementation once
/// Firebase project credentials (`google-services.json`) are configured.
abstract interface class NoteRepository {
  Future<List<LexivaNote>> getAll();

  Future<LexivaNote?> getById(String id);

  Future<LexivaNote> create({
    required String title,
    required String content,
    String category = 'General',
    bool isPinned = false,
  });

  Future<LexivaNote> update(LexivaNote note);

  Future<void> delete(String id);

  Future<List<LexivaNote>> search(String query);
}
