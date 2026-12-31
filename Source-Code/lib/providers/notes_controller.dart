import 'package:material_ui/material_ui.dart';

import '../core/app_error.dart';
import '../models/lexiva_note.dart';
import '../services/local_note_repository.dart';
import '../services/note_repository.dart';

/// Immutable state snapshot for LEXIVA notes management.
class NotesState {
  const NotesState({
    this.notes = const [],
    this.isLoading = false,
    this.error,
    this.query = '',
  });

  final List<LexivaNote> notes;
  final bool isLoading;
  final AppError? error;
  final String query;

  NotesState copyWith({
    List<LexivaNote>? notes,
    bool? isLoading,
    AppError? error,
    bool clearError = false,
    String? query,
  }) {
    return NotesState(
      notes: notes ?? this.notes,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      query: query ?? this.query,
    );
  }
}

/// Clean Cubit/Controller separating note business logic from UI widgets.
class NotesController extends ValueNotifier<NotesState> {
  NotesController({NoteRepository? repository})
      : _repository = repository ?? LocalNoteRepository(),
        super(const NotesState());

  final NoteRepository _repository;

  Future<void> loadNotes() async {
    value = value.copyWith(isLoading: true, clearError: true);
    try {
      final notes = await _repository.getAll();
      value = value.copyWith(notes: notes, isLoading: false);
    } catch (e) {
      value = value.copyWith(
        isLoading: false,
        error: AppError.from(e),
      );
    }
  }

  Future<void> search(String query) async {
    value = value.copyWith(query: query, isLoading: true, clearError: true);
    try {
      final results = await _repository.search(query);
      value = value.copyWith(notes: results, isLoading: false);
    } catch (e) {
      value = value.copyWith(
        isLoading: false,
        error: AppError.from(e),
      );
    }
  }

  Future<void> createNote({
    required String title,
    required String content,
    String category = 'General',
  }) async {
    try {
      await _repository.create(
        title: title,
        content: content,
        category: category,
      );
      await loadNotes();
    } catch (e) {
      value = value.copyWith(error: AppError.from(e));
    }
  }

  Future<void> deleteNote(String id) async {
    try {
      await _repository.delete(id);
      await loadNotes();
    } catch (e) {
      value = value.copyWith(error: AppError.from(e));
    }
  }
}
