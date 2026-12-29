import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/note_model.dart';

class NoteService {
  NoteService(this._client);

  final SupabaseClient _client;
  static const _table = 'komorebi_notes';

  Future<List<KomorebiNote>> fetchNotes({String? mood}) async {
    var query = _client.from(_table).select();
    if (mood != null && mood != 'Semua') {
      query = query.eq('mood', mood);
    }
    final rows = await query.order('created_at', ascending: false);
    return rows.map(KomorebiNote.fromJson).toList();
  }

  Future<void> addNote({required String content, required String mood}) async {
    await _client.from(_table).insert({
      'content': content.trim(),
      'mood': mood,
    });
  }

  Future<void> incrementSupport(String id, int currentCount) async {
    await _client
        .from(_table)
        .update({'support_count': currentCount + 1})
        .eq('id', id);
  }

  Future<bool> saveReactions({
    required String id,
    required Map<String, int> reactions,
  }) async {
    try {
      await _client.from(_table).update({'reactions': reactions}).eq('id', id);
      return true;
    } on PostgrestException catch (error) {
      if (_isMissingColumn(error, 'reactions')) return false;
      rethrow;
    }
  }

  Future<bool> addEncouragement({
    required String id,
    required String message,
    required List<String> currentEncouragements,
  }) async {
    try {
      await _client
          .from(_table)
          .update({
            'encouragements': [...currentEncouragements, message],
          })
          .eq('id', id);
      return true;
    } on PostgrestException catch (error) {
      if (_isMissingColumn(error, 'encouragements')) return false;
      rethrow;
    }
  }

  bool _isMissingColumn(PostgrestException error, String column) {
    final message = error.message.toLowerCase();
    final hasColumn = message.contains(column);
    return hasColumn &&
        (error.code == '42703' ||
            error.code == 'PGRST204' ||
            message.contains('schema cache'));
  }
}
