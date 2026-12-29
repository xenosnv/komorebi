import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/note_model.dart';
import '../providers/note_provider.dart';
import '../widgets/komorebi_pet.dart';
import 'write_note_screen.dart';

const _moods = ['Semua', 'Tenang', 'Lelah', 'Senang', 'Overthinking', 'Lega'];
const _reactionTypes = ['hangat', 'relate', 'semangat'];

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static final Map<String, Future<void>> _reactionWrites = {};
  static final Set<String> _inFlightActions = {};
  static final Map<String, DateTime> _lastSupportTapAt = {};

  Future<void> _openWriter(BuildContext context, WidgetRef ref) async {
    final created = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const WriteNoteScreen()));
    if (created == true) ref.invalidate(notesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeMood = ref.watch(activeMoodProvider);
    final notes = ref.watch(
      notesProvider(activeMood == 'Semua' ? null : activeMood),
    );
    final allNotes = ref.watch(notesProvider(null));
    final localReactions = ref.watch(localReactionCountsProvider);
    final localEncouragements = ref.watch(localEncouragementsProvider);
    final preferences = ref.watch(reactionPreferencesProvider).asData?.value;
    final selectionOverrides = ref.watch(reactionSelectionOverridesProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleSpacing: 22,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Komorebi',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: const Color(0xFF20352A),
              ),
            ),
            Text(
              'Ruang kecil untuk saling menguatkan',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: const Color(0xFF748075),
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        toolbarHeight: kToolbarHeight,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _HomeBackdrop(),
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.only(
                top: MediaQuery.paddingOf(context).top + kToolbarHeight + 8,
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 2),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 84,
                          height: 142,
                          child: KomorebiPet(),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Material(
                            color: const Color(0xFFEAF1E8),
                            borderRadius: BorderRadius.circular(20),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () => _openWriter(context, ref),
                              child: Container(
                                constraints: const BoxConstraints(
                                  minHeight: 112,
                                ),
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  15,
                                  14,
                                  14,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFFDCE7DA),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.wb_twilight_rounded,
                                          size: 16,
                                          color: Color(0xFF52765C),
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            'PEMANTIK HARIAN',
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall
                                                ?.copyWith(
                                                  color: const Color(
                                                    0xFF52765C,
                                                  ),
                                                  letterSpacing: 0.8,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 9),
                                    Text(
                                      'Hal kecil apa yang bikin kamu sedikit lega hari ini?',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            color: const Color(0xFF2C3E35),
                                            height: 1.3,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    const SizedBox(height: 7),
                                    Text(
                                      'Ketuk untuk berbagi  ·  anonim',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: const Color(0xFF68786A),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 58,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 8,
                      ),
                      child: Row(
                        children: List.generate(_moods.length, (index) {
                          final mood = _moods[index];
                          final isSelected = activeMood == mood;
                          return Padding(
                            padding: EdgeInsets.only(
                              right: index == _moods.length - 1 ? 0 : 8,
                            ),
                            child: FilterChip(
                              label: Text(
                                mood,
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF2C3E35),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              selected: isSelected,
                              onSelected: (_) =>
                                  ref.read(activeMoodProvider.notifier).state =
                                      mood,
                              backgroundColor: Colors.white,
                              selectedColor: const Color(0xFF2E6B47),
                              checkmarkColor: Colors.white,
                              side: const BorderSide(color: Color(0xFFD5DDD6)),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 16, 6),
                    child: SizedBox(
                      height: 44,
                      child: Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: allNotes.when(
                                data: (items) => _MoodPulse(notes: items),
                                loading: () => const SizedBox.shrink(),
                                error: (_, _) => const SizedBox.shrink(),
                              ),
                            ),
                          ),
                          allNotes.when(
                            data: (items) => items.isEmpty
                                ? const SizedBox.shrink()
                                : TextButton.icon(
                                    onPressed: () =>
                                        _showRandomNote(context, items),
                                    icon: const Icon(
                                      Icons.shuffle_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('Baca acak'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: const Color(0xFF52765C),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      minimumSize: const Size(0, 40),
                                      textStyle: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                            loading: () => const SizedBox.shrink(),
                            error: (_, _) => const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        ref.invalidate(notesProvider);
                        await ref.read(
                          notesProvider(
                            activeMood == 'Semua' ? null : activeMood,
                          ).future,
                        );
                      },
                      child: notes.when(
                        loading: () => ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [
                            SizedBox(height: 180),
                            Center(child: CircularProgressIndicator()),
                          ],
                        ),
                        error: (error, _) => ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(28),
                          children: [
                            const SizedBox(height: 120),
                            const Icon(
                              Icons.cloud_off_rounded,
                              size: 42,
                              color: Color(0xFF829184),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Catatan belum bisa dimuat.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$error',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Color(0xFF69736A)),
                            ),
                            const SizedBox(height: 18),
                            Center(
                              child: OutlinedButton(
                                onPressed: () => ref.invalidate(notesProvider),
                                child: const Text('Coba Lagi'),
                              ),
                            ),
                          ],
                        ),
                        data: (items) => items.isEmpty
                            ? _EmptyNotes(
                                onWrite: () => _openWriter(context, ref),
                              )
                            : ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(
                                  18,
                                  12,
                                  18,
                                  100,
                                ),
                                itemCount: items.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final note = items[index];
                                  final selectedReactions = _reactionTypes
                                      .where((reaction) {
                                        final key = reactionPreferenceKey(
                                          note.id,
                                          reaction,
                                        );
                                        return selectionOverrides[key] ??
                                            preferences?.getBool(key) ??
                                            false;
                                      })
                                      .toSet();
                                  final pendingReactions =
                                      localReactions[note.id] ?? const {};
                                  final displayedReactions = <String, int>{
                                    ...note.reactions,
                                    for (final entry
                                        in pendingReactions.entries)
                                      entry.key: math
                                          .max(
                                            note.reactions[entry.key] ?? 0,
                                            entry.value,
                                          )
                                          .toInt(),
                                    for (final reaction in selectedReactions)
                                      reaction: math
                                          .max(
                                            note.reactions[reaction] ?? 0,
                                            math.max(
                                              pendingReactions[reaction] ?? 0,
                                              1,
                                            ),
                                          )
                                          .toInt(),
                                  };
                                  final encouragements = <String>[
                                    ...note.encouragements,
                                    ...(localEncouragements[note.id] ??
                                        const <String>[]),
                                  ];
                                  return _NoteCard(
                                    note: note,
                                    reactions: displayedReactions,
                                    selectedReactions: selectedReactions,
                                    reactionsEnabled: preferences != null,
                                    encouragements: encouragements,
                                    onReact: (reaction) => _toggleReaction(
                                      context,
                                      ref,
                                      note,
                                      reaction,
                                    ),
                                    onEncourage: () => _showEncouragementSheet(
                                      context,
                                      ref,
                                      note,
                                    ),
                                    onSupport: () =>
                                        _support(context, ref, note),
                                  );
                                },
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openWriter(context, ref),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.edit_rounded),
        label: const Text('Tulis pesan'),
      ),
    );
  }

  void _showRandomNote(BuildContext context, List<KomorebiNote> notes) {
    if (notes.isEmpty) return;
    final note = notes[math.Random().nextInt(notes.length)];

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFFF9FAF6),
        title: const Text('Satu pesan untukmu'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFE6F0E6),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                note.mood,
                style: const TextStyle(
                  color: Color(0xFF385642),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              note.content,
              style: Theme.of(dialogContext).textTheme.bodyLarge
                  ?.copyWith(color: const Color(0xFF2C382F), height: 1.5),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Simpan di hati'),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleReaction(
    BuildContext context,
    WidgetRef ref,
    KomorebiNote note,
    String reaction,
  ) async {
    final preferenceKey = reactionPreferenceKey(note.id, reaction);
    final actionKey = 'reaction:$preferenceKey';
    if (!_inFlightActions.add(actionKey)) return;

    try {
      final preferences = await ref.read(reactionPreferencesProvider.future);
      if (!context.mounted) return;

      final wasSelected = preferences.getBool(preferenceKey) ?? false;
      final isSelected = !wasSelected;
      final local = ref.read(localReactionCountsProvider);
      final currentForNote = local[note.id] ?? const <String, int>{};
      final nextCounts = <String, int>{
        ...note.reactions,
        for (final entry in currentForNote.entries)
          entry.key: math.max(note.reactions[entry.key] ?? 0, entry.value),
      };
      final currentCount = nextCounts[reaction] ?? 0;
      nextCounts[reaction] = math.max(0, currentCount + (isSelected ? 1 : -1));

      final stored = await preferences.setBool(preferenceKey, isSelected);
      if (!stored || !context.mounted) return;

      final overrides = ref.read(reactionSelectionOverridesProvider);
      ref.read(reactionSelectionOverridesProvider.notifier).state = {
        ...overrides,
        preferenceKey: isSelected,
      };
      ref.read(localReactionCountsProvider.notifier).state = {
        ...local,
        note.id: nextCounts,
      };

      final service = ref.read(noteServiceProvider);
      final previousWrite = _reactionWrites[note.id] ?? Future<void>.value();
      final write = previousWrite.catchError((Object _) {}).then((_) async {
        final synced = await service.saveReactions(
          id: note.id,
          reactions: nextCounts,
        );
        if (synced && context.mounted) ref.invalidate(notesProvider);
      });
      _reactionWrites[note.id] = write;

      try {
        await write;
      } catch (error) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Reaksi tersimpan di perangkat, tetapi belum tersinkron: $error',
            ),
          ),
        );
      } finally {
        if (identical(_reactionWrites[note.id], write)) {
          _reactionWrites.remove(note.id);
        }
      }
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pilihan reaksi belum tersimpan: $error')),
      );
    } finally {
      _inFlightActions.remove(actionKey);
    }
  }

  Future<void> _showEncouragementSheet(
    BuildContext context,
    WidgetRef ref,
    KomorebiNote note,
  ) async {
    const messages = [
      'Kamu nggak sendiri.',
      'Peluk jauh ya.',
      'Semoga besok lebih ringan.',
      'Terima kasih sudah bertahan hari ini.',
    ];

    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFFF9FAF6),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Beri semangat',
                style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                  color: const Color(0xFF2C3E35),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Pilih pesan singkat untuk menemani seseorang.',
                style: TextStyle(color: Color(0xFF68786A)),
              ),
              const SizedBox(height: 8),
              for (final message in messages)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.eco_outlined,
                    color: Color(0xFF52765C),
                  ),
                  title: Text(message),
                  onTap: () => Navigator.of(sheetContext).pop(message),
                ),
            ],
          ),
        ),
      ),
    );

    if (selected != null && context.mounted) {
      await _sendEncouragement(context, ref, note, selected);
    }
  }

  Future<void> _sendEncouragement(
    BuildContext context,
    WidgetRef ref,
    KomorebiNote note,
    String message,
  ) async {
    final pending = ref.read(localEncouragementsProvider);
    final currentForNote = pending[note.id] ?? const <String>[];
    ref.read(localEncouragementsProvider.notifier).state = {
      ...pending,
      note.id: [...currentForNote, message],
    };

    try {
      final synced = await ref
          .read(noteServiceProvider)
          .addEncouragement(
            id: note.id,
            message: message,
            currentEncouragements: [...note.encouragements, ...currentForNote],
          );
      if (!synced || !context.mounted) return;

      final latest = ref.read(localEncouragementsProvider);
      final updatedMessages = [...latest[note.id] ?? const <String>[]];
      final index = updatedMessages.lastIndexOf(message);
      if (index >= 0) updatedMessages.removeAt(index);
      final updated = Map<String, List<String>>.from(latest);
      if (updatedMessages.isEmpty) {
        updated.remove(note.id);
      } else {
        updated[note.id] = updatedMessages;
      }
      ref.read(localEncouragementsProvider.notifier).state = updated;
      ref.invalidate(notesProvider);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pesan tampil sementara; sinkronisasi gagal: $error'),
        ),
      );
    }
  }

  Future<void> _support(
    BuildContext context,
    WidgetRef ref,
    KomorebiNote note,
  ) async {
    final actionKey = 'support:${note.id}';
    final now = DateTime.now();
    final lastTap = _lastSupportTapAt[note.id];
    if (lastTap != null &&
        now.difference(lastTap) < const Duration(milliseconds: 800)) {
      return;
    }
    if (!_inFlightActions.add(actionKey)) return;
    _lastSupportTapAt[note.id] = now;

    try {
      await ref
          .read(noteServiceProvider)
          .incrementSupport(note.id, note.supportCount);
      if (context.mounted) ref.invalidate(notesProvider);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Dukungan belum terkirim: $error')),
        );
      }
    } finally {
      _inFlightActions.remove(actionKey);
    }
  }
}

class _HomeBackdrop extends StatelessWidget {
  const _HomeBackdrop();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFD4E4D8),
                  Color(0xFFF6F7F0),
                  Color(0xFFEFE6D8),
                ],
                stops: [0.0, 0.52, 1.0],
              ),
            ),
          ),
          Positioned(
            top: -110,
            right: -125,
            child: Container(
              width: 360,
              height: 360,
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  colors: [Color(0x1AFFF3D6), Color(0x00FFF3D6)],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -160,
            left: -145,
            child: Container(
              width: 390,
              height: 390,
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  colors: [Color(0x1ACFE0D2), Color(0x00CFE0D2)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoodPulse extends StatelessWidget {
  const _MoodPulse({required this.notes});

  final List<KomorebiNote> notes;

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) {
      return const Row(
        children: [
          Icon(Icons.brightness_1_rounded, size: 8, color: Color(0xFF759477)),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Mood Pulse  ·  Ruang siap mendengar',
              softWrap: true,
              maxLines: 2,
              style: TextStyle(
                color: Color(0xFF68786A),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      );
    }

    final now = DateTime.now();
    final today = notes.where((note) {
      final created = note.createdAt.toLocal();
      return created.year == now.year &&
          created.month == now.month &&
          created.day == now.day;
    }).toList();
    final source = today.isEmpty ? notes : today;
    final counts = <String, int>{};
    for (final note in source) {
      counts.update(note.mood, (count) => count + 1, ifAbsent: () => 1);
    }
    final topMood = counts.entries.reduce(
      (current, next) => next.value > current.value ? next : current,
    );
    final message = 'Dominan hari ini: ${topMood.key}';

    return Row(
      children: [
        const Icon(
          Icons.brightness_1_rounded,
          size: 8,
          color: Color(0xFF759477),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Mood Pulse  ·  $message',
            softWrap: true,
            maxLines: 2,
            style: const TextStyle(
              color: Color(0xFF52665A),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.note,
    required this.reactions,
    required this.selectedReactions,
    required this.reactionsEnabled,
    required this.encouragements,
    required this.onReact,
    required this.onEncourage,
    required this.onSupport,
  });

  final KomorebiNote note;
  final Map<String, int> reactions;
  final Set<String> selectedReactions;
  final bool reactionsEnabled;
  final List<String> encouragements;
  final ValueChanged<String> onReact;
  final VoidCallback onEncourage;
  final VoidCallback onSupport;

  @override
  Widget build(BuildContext context) {
    final moodColor = switch (note.mood) {
      'Tenang' => const Color(0xFFE6F0E6),
      'Lelah' => const Color(0xFFF1EDE5),
      'Senang' => const Color(0xFFFFF1D9),
      'Overthinking' => const Color(0xFFEAEAF3),
      'Lega' => const Color(0xFFE3F0EF),
      _ => const Color(0xFFEEF0EA),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 17, 16, 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: moodColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    note.mood,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF385642),
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  _timeAgo(note.createdAt),
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: const Color(0xFF7B847B)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              note.content,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: const Color(0xFF2C382F), height: 1.5),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 6,
              runSpacing: 2,
              children: [
                _ReactionChip(
                  label: 'Hangat',
                  count: reactions['hangat'] ?? 0,
                  icon: Icons.favorite_border_rounded,
                  selected: selectedReactions.contains('hangat'),
                  enabled: reactionsEnabled,
                  onPressed: () => onReact('hangat'),
                ),
                _ReactionChip(
                  label: 'Relate',
                  count: reactions['relate'] ?? 0,
                  icon: Icons.spa_outlined,
                  selected: selectedReactions.contains('relate'),
                  enabled: reactionsEnabled,
                  onPressed: () => onReact('relate'),
                ),
                _ReactionChip(
                  label: 'Semangat',
                  count: reactions['semangat'] ?? 0,
                  icon: Icons.bolt_outlined,
                  selected: selectedReactions.contains('semangat'),
                  enabled: reactionsEnabled,
                  onPressed: () => onReact('semangat'),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onEncourage,
                icon: const Icon(Icons.volunteer_activism_outlined, size: 17),
                label: const Text('Beri semangat'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF52765C),
                  minimumSize: const Size(0, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
              ),
            ),
            if (encouragements.isNotEmpty) ...[
              const SizedBox(height: 2),
              const Text(
                'Pesan hangat',
                style: TextStyle(
                  color: Color(0xFF68786A),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: encouragements
                    .map(
                      (message) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F6F0),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          message,
                          style: const TextStyle(
                            color: Color(0xFF405A47),
                            fontSize: 11,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onSupport,
                icon: const Icon(Icons.favorite_border_rounded, size: 19),
                label: Text('Kirim dukungan  ·  ${note.supportCount}'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF52765C),
                  minimumSize: const Size(48, 44),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReactionChip extends StatelessWidget {
  const _ReactionChip({
    required this.label,
    required this.count,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final int count;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ActionChip(
    avatar: Icon(
      selected ? Icons.check_rounded : icon,
      size: 15,
      color: const Color(0xFF315C45),
    ),
    label: Text('$label  $count'),
    onPressed: enabled ? onPressed : null,
    backgroundColor: selected ? const Color(0xFFE0EFE4) : Colors.white,
    side: BorderSide(
      color: selected ? const Color(0xFF8FB89A) : const Color(0xFFDCE7DA),
    ),
    visualDensity: VisualDensity.compact,
    padding: const EdgeInsets.symmetric(horizontal: 3),
    labelStyle: TextStyle(
      color: const Color(0xFF315C45),
      fontSize: 11,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
    ),
  );
}

class _EmptyNotes extends StatelessWidget {
  const _EmptyNotes({required this.onWrite});

  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.symmetric(horizontal: 30),
    children: [
      const SizedBox(height: 105),
      const Icon(Icons.wb_twilight_rounded, size: 48, color: Color(0xFF829C82)),
      const SizedBox(height: 18),
      Text(
        'Ruang ini masih hening.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: const Color(0xFF304B39),
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 8),
      const Text(
        'Tinggalkan pesan pertama dan jadilah teman bagi seseorang hari ini.',
        textAlign: TextAlign.center,
        style: TextStyle(color: Color(0xFF6B766C), height: 1.5),
      ),
      const SizedBox(height: 18),
      Center(
        child: OutlinedButton(
          onPressed: onWrite,
          child: const Text('Tulis pesan pertama'),
        ),
      ),
    ],
  );
}

String _timeAgo(DateTime dateTime) {
  final difference = DateTime.now().difference(dateTime.toLocal());
  if (difference.inMinutes < 1) return 'Baru saja';
  if (difference.inHours < 1) return '${difference.inMinutes} mnt lalu';
  if (difference.inDays < 1) return '${difference.inHours} jam lalu';
  if (difference.inDays < 7) return '${difference.inDays} hari lalu';
  final date = dateTime.toLocal();
  return '${date.day}/${date.month}/${date.year}';
}
