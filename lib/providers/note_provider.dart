import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/note_model.dart';
import '../services/note_service.dart';

final noteServiceProvider = Provider<NoteService>(
  (ref) => NoteService(Supabase.instance.client),
);

final activeMoodProvider = StateProvider<String>((ref) => 'Semua');

final reactionPreferencesProvider = FutureProvider<SharedPreferences>(
  (ref) => SharedPreferences.getInstance(),
);

final reactionSelectionOverridesProvider = StateProvider<Map<String, bool>>(
  (ref) => const {},
);

String reactionPreferenceKey(String noteId, String reactionType) =>
    'reacted_${noteId}_$reactionType';

typedef LocalReactionCounts = Map<String, Map<String, int>>;

final localReactionCountsProvider = StateProvider<LocalReactionCounts>(
  (ref) => const {},
);

final localEncouragementsProvider = StateProvider<Map<String, List<String>>>(
  (ref) => const {},
);

final notesProvider = FutureProvider.family<List<KomorebiNote>, String?>((
  ref,
  mood,
) {
  return ref.watch(noteServiceProvider).fetchNotes(mood: mood);
});
