import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/note_provider.dart';

const _moods = ['Tenang', 'Lelah', 'Senang', 'Overthinking', 'Lega'];

class WriteNoteScreen extends ConsumerStatefulWidget {
  const WriteNoteScreen({super.key});

  @override
  ConsumerState<WriteNoteScreen> createState() => _WriteNoteScreenState();
}

class _WriteNoteScreenState extends ConsumerState<WriteNoteScreen> {
  final _controller = TextEditingController();
  String? _mood;
  bool _isSending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final content = _controller.text.trim();
    if (content.isEmpty || _mood == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tulis pesan dan pilih mood terlebih dahulu.')),
      );
      return;
    }

    setState(() => _isSending = true);
    try {
      await ref.read(noteServiceProvider).addNote(content: content, mood: _mood!);
      ref.invalidate(notesProvider);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Pesan belum terkirim: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tulis pesan'),
        leading: IconButton(
          tooltip: 'Kembali',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
          children: [
            Text(
              'Apa yang sedang kamu rasakan?',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: const Color(0xFF20352A),
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ceritakan dengan jujur. Pesanmu dibagikan tanpa nama.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF69736A),
                    height: 1.5,
                  ),
            ),
            const SizedBox(height: 26),
            Text('Pesan', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 10),
            TextField(
              controller: _controller,
              minLines: 6,
              maxLines: 10,
              maxLength: 1000,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Mulai menulis di sini…',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 22),
            Text('Pilih mood', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: _moods.map((mood) {
                final isSelected = _mood == mood;
                return ChoiceChip(
                  label: Text(
                    mood,
                    style: TextStyle(
                      color: isSelected ? Colors.white : const Color(0xFF2C3E35),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (selected) => setState(() {
                    _mood = selected ? mood : null;
                  }),
                  backgroundColor: Colors.white,
                  selectedColor: const Color(0xFF2E6B47),
                  checkmarkColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFD5DDD6)),
                );
              }).toList(),
            ),
            const SizedBox(height: 30),
            FilledButton.icon(
              onPressed: _isSending ? null : _send,
              icon: _isSending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_rounded),
              label: Text(_isSending ? 'Mengirim…' : 'Kirim secara anonim'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
